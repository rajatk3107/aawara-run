import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/distances.dart';
import '../widgets/common.dart';

/// Add a new shoe or edit / retire / delete an existing one.
class ShoeEditScreen extends ConsumerStatefulWidget {
  const ShoeEditScreen({super.key, this.shoe});

  /// Null when adding a new shoe.
  final GearRow? shoe;

  @override
  ConsumerState<ShoeEditScreen> createState() => _ShoeEditScreenState();
}

class _ShoeEditScreenState extends ConsumerState<ShoeEditScreen> {
  late final _name = TextEditingController(text: widget.shoe?.name ?? '');
  late final _brand = TextEditingController(text: widget.shoe?.brand ?? '');
  late final _model = TextEditingController(text: widget.shoe?.model ?? '');
  final _starting = TextEditingController();
  final _alert = TextEditingController();
  late bool _isDefault = widget.shoe?.isDefault ?? false;
  bool _confirmDelete = false;
  String? _nameError;
  String? _numberError;
  bool _initialisedUnits = false;

  @override
  void dispose() {
    for (final c in [_name, _brand, _model, _starting, _alert]) {
      c.dispose();
    }
    super.dispose();
  }

  double _unitMeters(bool useMiles) => useMiles ? Distances.mile : 1000.0;

  void _initUnits(bool useMiles) {
    if (_initialisedUnits) return;
    _initialisedUnits = true;
    final u = _unitMeters(useMiles);
    final s = widget.shoe;
    _starting.text = s == null || s.startingMeters == 0
        ? ''
        : (s.startingMeters / u).round().toString();
    _alert.text = ((s?.alertMeters ?? 700000) / u).round().toString();
  }

  Future<void> _save(bool useMiles) async {
    final u = _unitMeters(useMiles);
    final name = _name.text.trim();
    final starting = _starting.text.trim().isEmpty
        ? 0.0
        : double.tryParse(_starting.text.trim());
    final alert = double.tryParse(_alert.text.trim());
    setState(() {
      _nameError = name.isEmpty ? 'Enter a name' : null;
      _numberError = (starting == null || starting < 0 ||
              alert == null || alert <= 0)
          ? 'Distances must be positive numbers'
          : null;
    });
    if (_nameError != null || _numberError != null) return;

    final repo = ref.read(gearRepositoryProvider);
    String? clean(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final existing = widget.shoe;
    if (existing == null) {
      await repo.addShoe(
        name: name,
        brand: clean(_brand),
        model: clean(_model),
        startingMeters: starting! * u,
        alertMeters: alert! * u,
        makeDefault: _isDefault,
      );
    } else {
      await repo.update(existing.copyWith(
        name: name,
        brand: Value(clean(_brand)),
        model: Value(clean(_model)),
        startingMeters: starting! * u,
        alertMeters: alert! * u,
        isDefault: _isDefault,
      ));
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _toggleRetired() async {
    final s = widget.shoe!;
    final repo = ref.read(gearRepositoryProvider);
    if (s.retiredAt == null) {
      await repo.retire(s.id);
    } else {
      await repo.unretire(s.id);
    }
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _delete() async {
    await ref.read(gearRepositoryProvider).delete(widget.shoe!.id);
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    _initUnits(useMiles);
    final unit = useMiles ? 'mi' : 'km';
    final existing = widget.shoe;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(existing == null ? 'Add shoe' : 'Edit shoe'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          TextField(
            key: const Key('shoe-name-field'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Name',
              hintText: 'e.g. Blue racers',
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _brand,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Brand (optional)'),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _model,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Model (optional)'),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _starting,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Distance already on the shoe ($unit)',
              helperText: 'Leave empty for a new pair.',
            ),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _alert,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Remind me to replace at ($unit)',
              helperText: 'Most running shoes last 500–800 km.',
              errorText: _numberError,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            activeThumbColor: AppColors.lime,
            title: const Text('Default for new runs'),
            value: _isDefault,
            onChanged: (v) => setState(() => _isDefault = v),
          ),
          const SizedBox(height: AppSpace.xl),
          LimeButton(label: 'Save', onPressed: () => _save(useMiles)),
          if (existing != null) ...[
            const SizedBox(height: AppSpace.md),
            GhostButton(
              label: existing.retiredAt == null ? 'Retire shoe' : 'Unretire shoe',
              icon: Icons.inventory_2_outlined,
              onPressed: _toggleRetired,
            ),
            const SizedBox(height: AppSpace.md),
            if (!_confirmDelete)
              GhostButton(
                label: 'Delete shoe',
                icon: Icons.delete_outline_rounded,
                color: AppColors.danger,
                onPressed: () => setState(() => _confirmDelete = true),
              )
            else
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delete this shoe?', style: AppText.bodyStrong),
                    const SizedBox(height: 4),
                    Text(
                      'Your runs are kept. They just won\'t be linked to a shoe.',
                      style: AppText.caption,
                    ),
                    const SizedBox(height: AppSpace.md),
                    Row(children: [
                      Expanded(
                        child: GhostButton(
                          label: 'Cancel',
                          height: 44,
                          onPressed: () =>
                              setState(() => _confirmDelete = false),
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: GhostButton(
                          label: 'Delete',
                          height: 44,
                          color: AppColors.danger,
                          onPressed: _delete,
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
