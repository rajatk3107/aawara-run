package com.aawara.aawara_run

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.UUID

/**
 * A minimal Bluetooth LE heart-rate client (service 0x180D, measurement
 * 0x2A37): scan, connect, subscribe, reconnect after drop-outs. Readings go
 * to Dart as raw bytes; Dart parses them.
 */
@SuppressLint("MissingPermission")
class HeartRateClient(private val activity: Activity) : EventChannel.StreamHandler {
    companion object {
        val HR_SERVICE: UUID = UUID.fromString("0000180d-0000-1000-8000-00805f9b34fb")
        val HR_MEASUREMENT: UUID = UUID.fromString("00002a37-0000-1000-8000-00805f9b34fb")
        val CCC: UUID = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")
        const val PERMISSION_REQUEST = 7201
    }

    private val main = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var gatt: BluetoothGatt? = null
    private var wantedId: String? = null
    private var scanning = false

    // Devices seen in scans: they carry the address type (WHOOP uses a
    // random address, which a bare getRemoteDevice(address) can't reach).
    private val seen = HashMap<String, BluetoothDevice>()
    private var finding = false
    private var connected = false
    private var failures = 0
    private val retry = Runnable { connect() }
    private val findTimeout = Runnable { onFindTimeout() }
    private var pendingPermission: MethodChannel.Result? = null

    private val adapter: BluetoothAdapter?
        get() = (activity.getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager?)?.adapter

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    private fun emit(event: Map<String, Any?>) {
        main.post { sink?.success(event) }
    }

    private fun needed(): Array<String> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            arrayOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

    private fun granted() = needed().all {
        ContextCompat.checkSelfPermission(activity, it) == PackageManager.PERMISSION_GRANTED
    }

    fun onMethod(method: String, args: Map<*, *>?, result: MethodChannel.Result) {
        when (method) {
            "permission" -> if (granted()) {
                result.success(true)
            } else {
                pendingPermission = result
                ActivityCompat.requestPermissions(activity, needed(), PERMISSION_REQUEST)
            }
            "scan" -> {
                startScan()
                result.success(null)
            }
            "stopScan" -> {
                stopScan()
                result.success(null)
            }
            "connect" -> {
                wantedId = args?.get("id") as String?
                connect()
                result.success(null)
            }
            "disconnect" -> {
                wantedId = null
                main.removeCallbacks(retry)
                stopFind()
                try {
                    gatt?.disconnect()
                    gatt?.close()
                } catch (_: Exception) {
                }
                gatt = null
                connected = false
                failures = 0
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** True when [requestCode] was ours. */
    fun onPermissionResult(requestCode: Int): Boolean {
        if (requestCode != PERMISSION_REQUEST) return false
        pendingPermission?.success(granted())
        pendingPermission = null
        return true
    }

    private val scanCallback = object : ScanCallback() {
        override fun onScanResult(callbackType: Int, result: ScanResult) {
            seen[result.device.address] = result.device
            emit(
                mapOf(
                    "type" to "device",
                    "id" to result.device.address,
                    "name" to (result.scanRecord?.deviceName ?: result.device.name),
                    "rssi" to result.rssi,
                )
            )
        }
    }

    private fun startScan() {
        if (!granted() || scanning) return
        val scanner = adapter?.bluetoothLeScanner ?: return
        val filter = ScanFilter.Builder().setServiceUuid(ParcelUuid(HR_SERVICE)).build()
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
            .build()
        scanner.startScan(listOf(filter), settings, scanCallback)
        scanning = true
        main.postDelayed({ stopScan() }, 20_000)
    }

    private fun stopScan() {
        if (!scanning) return
        scanning = false
        try {
            adapter?.bluetoothLeScanner?.stopScan(scanCallback)
        } catch (_: Exception) {
        }
    }

    /** Finds the wanted sensor with a short scan, then connects to it. */
    private fun connect() {
        if (wantedId == null || !granted() || connected) return
        main.removeCallbacks(retry)
        startFind()
    }

    private val findCallback = object : ScanCallback() {
        override fun onScanResult(callbackType: Int, result: ScanResult) {
            seen[result.device.address] = result.device
            if (result.device.address == wantedId && !connected) {
                main.post {
                    stopFind()
                    connectTo(result.device, auto = false)
                }
            }
        }
    }

    private fun startFind() {
        if (finding) return
        val scanner = adapter?.bluetoothLeScanner ?: return
        val filter = ScanFilter.Builder().setServiceUuid(ParcelUuid(HR_SERVICE)).build()
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY)
            .build()
        try {
            scanner.startScan(listOf(filter), settings, findCallback)
            finding = true
        } catch (_: Exception) {
            return
        }
        main.removeCallbacks(findTimeout)
        main.postDelayed(findTimeout, 15_000)
    }

    private fun stopFind() {
        main.removeCallbacks(findTimeout)
        if (!finding) return
        finding = false
        try {
            adapter?.bluetoothLeScanner?.stopScan(findCallback)
        } catch (_: Exception) {
        }
    }

    /**
     * Not advertising right now (or already linked to another app on this
     * phone, like WHOOP's own): let Android connect whenever it can, and
     * look again later.
     */
    private fun onFindTimeout() {
        stopFind()
        val id = wantedId ?: return
        if (connected) return
        val device = seen[id] ?: try {
            adapter?.getRemoteDevice(id)
        } catch (_: Exception) {
            null
        } ?: return
        connectTo(device, auto = true)
        scheduleRetry()
    }

    private fun connectTo(device: BluetoothDevice, auto: Boolean) {
        try {
            gatt?.close()
        } catch (_: Exception) {
        }
        gatt = device.connectGatt(activity, auto, callback, BluetoothDevice.TRANSPORT_LE)
    }

    /** Backs off (1 s … 30 s) so failed attempts never trip Android's scan
     *  throttle (5 scans in 30 s). */
    private fun scheduleRetry() {
        if (wantedId == null) return
        val delays = longArrayOf(1, 2, 4, 8, 15, 30)
        val wait = delays[minOf(failures, delays.size - 1)] * 1000
        failures++
        main.removeCallbacks(retry)
        main.postDelayed(retry, wait)
    }

    private val callback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(g: BluetoothGatt, status: Int, newState: Int) {
            main.post {
                if (newState == BluetoothProfile.STATE_CONNECTED) {
                    connected = true
                    failures = 0
                    main.removeCallbacks(retry)
                    stopFind()
                    g.discoverServices()
                } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                    connected = false
                    emit(mapOf("type" to "disconnected"))
                    try {
                        g.close()
                    } catch (_: Exception) {
                    }
                    if (gatt === g) gatt = null
                    scheduleRetry()
                }
            }
        }

        override fun onServicesDiscovered(g: BluetoothGatt, status: Int) {
            val ch = g.getService(HR_SERVICE)?.getCharacteristic(HR_MEASUREMENT) ?: return
            g.setCharacteristicNotification(ch, true)
            val d = ch.getDescriptor(CCC) ?: return
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                g.writeDescriptor(d, BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE)
            } else {
                @Suppress("DEPRECATION")
                d.value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                @Suppress("DEPRECATION")
                g.writeDescriptor(d)
            }
        }

        override fun onCharacteristicChanged(
            g: BluetoothGatt,
            c: BluetoothGattCharacteristic,
            value: ByteArray,
        ) {
            send(value)
        }

        @Deprecated("Called before Android 13")
        override fun onCharacteristicChanged(g: BluetoothGatt, c: BluetoothGattCharacteristic) {
            @Suppress("DEPRECATION")
            send(c.value ?: return)
        }
    }

    private fun send(bytes: ByteArray) {
        emit(mapOf("type" to "hr", "bytes" to bytes.map { it.toInt() and 0xff }))
    }
}
