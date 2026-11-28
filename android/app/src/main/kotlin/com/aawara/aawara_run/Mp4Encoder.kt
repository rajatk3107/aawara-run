package com.aawara.aawara_run

import android.media.Image
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer

/**
 * Encodes RGBA frames to an H.264 MP4. Frames are converted to YUV 4:2:0
 * through the codec's input Image (works for planar and semi-planar
 * layouts), and timestamps come from the frame index so the video plays at
 * [fps] no matter how fast frames arrive.
 */
class Mp4Encoder(
    path: String,
    private val width: Int,
    private val height: Int,
    private val fps: Int,
    bitrate: Int,
) {
    private val codec: MediaCodec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
    private val muxer = MediaMuxer(path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    private val info = MediaCodec.BufferInfo()
    private var track = -1
    private var muxing = false
    private var frames = 0L
    private var released = false

    init {
        val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height).apply {
            setInteger(
                MediaFormat.KEY_COLOR_FORMAT,
                MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible,
            )
            setInteger(MediaFormat.KEY_BIT_RATE, bitrate)
            setInteger(MediaFormat.KEY_FRAME_RATE, fps)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1)
        }
        codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        codec.start()
    }

    private fun pts(frame: Long) = frame * 1_000_000L / fps

    fun addFrame(rgba: ByteArray) {
        val index = inputIndex()
        val image = codec.getInputImage(index) ?: throw IllegalStateException("no input image")
        writeYuv(rgba, image)
        codec.queueInputBuffer(index, 0, width * height * 3 / 2, pts(frames), 0)
        frames++
        drain(false)
    }

    fun finish() {
        val index = inputIndex()
        codec.queueInputBuffer(index, 0, 0, pts(frames), MediaCodec.BUFFER_FLAG_END_OF_STREAM)
        drain(true)
        release()
    }

    fun release() {
        if (released) return
        released = true
        try { codec.stop() } catch (_: Exception) {}
        codec.release()
        try { if (muxing) muxer.stop() } catch (_: Exception) {}
        muxer.release()
    }

    /** Waits for a free input buffer, draining output meanwhile. */
    private fun inputIndex(): Int {
        while (true) {
            val index = codec.dequeueInputBuffer(10_000)
            if (index >= 0) return index
            drain(false)
        }
    }

    private fun drain(endOfStream: Boolean) {
        var idle = 0
        while (true) {
            val out = codec.dequeueOutputBuffer(info, 10_000)
            when {
                out == MediaCodec.INFO_TRY_AGAIN_LATER -> {
                    if (!endOfStream || ++idle > 500) return
                }
                out == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                    track = muxer.addTrack(codec.outputFormat)
                    muxer.start()
                    muxing = true
                }
                out >= 0 -> {
                    val buffer = codec.getOutputBuffer(out)
                    if (info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0) info.size = 0
                    if (buffer != null && info.size > 0 && muxing) {
                        buffer.position(info.offset)
                        buffer.limit(info.offset + info.size)
                        muxer.writeSampleData(track, buffer, info)
                    }
                    codec.releaseOutputBuffer(out, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) return
                }
            }
        }
    }

    /** BT.601 limited-range RGBA → YUV 4:2:0 into the codec's planes. */
    private fun writeYuv(rgba: ByteArray, image: Image) {
        val yPlane = image.planes[0]
        val uPlane = image.planes[1]
        val vPlane = image.planes[2]
        val yBuf = yPlane.buffer
        val uBuf = uPlane.buffer
        val vBuf = vPlane.buffer
        val yRow = yPlane.rowStride
        val yPix = yPlane.pixelStride
        val uRow = uPlane.rowStride
        val uPix = uPlane.pixelStride
        val vRow = vPlane.rowStride
        val vPix = vPlane.pixelStride
        var p = 0
        for (j in 0 until height) {
            val yOff = j * yRow
            val even = j and 1 == 0
            val cRow = j shr 1
            for (i in 0 until width) {
                val r = rgba[p].toInt() and 0xff
                val g = rgba[p + 1].toInt() and 0xff
                val b = rgba[p + 2].toInt() and 0xff
                yBuf.put(yOff + i * yPix, (((66 * r + 129 * g + 25 * b + 128) shr 8) + 16).toByte())
                if (even && i and 1 == 0) {
                    val c = i shr 1
                    uBuf.put(cRow * uRow + c * uPix, (((-38 * r - 74 * g + 112 * b + 128) shr 8) + 128).toByte())
                    vBuf.put(cRow * vRow + c * vPix, (((112 * r - 94 * g - 18 * b + 128) shr 8) + 128).toByte())
                }
                p += 4
            }
        }
    }
}
