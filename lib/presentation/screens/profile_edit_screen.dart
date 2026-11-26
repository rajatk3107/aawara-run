import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/profile_repository.dart';
import '../widgets/common.dart';
import '../widgets/profile_avatar.dart';

/// Edit name, photo and weight. Weight is only used to estimate calories.
class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _name = TextEditingController();
  final _weight = TextEditingController();
  String? _photoPath;
  bool _loaded = false;
  bool _saving = false;
  String? _nameError;
  String? _weightError;

  static const weightErrorText = 'Enter a weight between 20 and 300 kg';

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _fill(Profile profile) {
    if (_loaded) return;
    _loaded = true;
    _name.text =
        profile.displayName == Profile.defaultName ? '' : profile.displayName;
    _weight.text = profile.weightKg == null
        ? ''
        : profile.weightKg!.toStringAsFixed(
            profile.weightKg! % 1 == 0 ? 0 : 1);
    _photoPath = profile.photoPath;
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (picked == null) return;
    final dir = Directory(
        p.join((await getApplicationDocumentsDirectory()).path, 'profile'));
    await dir.create(recursive: true);
    // A new name each time so the image cache never shows the old photo.
    final dest = p.join(
        dir.path, 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(picked.path).copy(dest);
    if (mounted) setState(() => _photoPath = dest);
  }

  Future<void> _save() async {
    // An empty name keeps the default ("Runner"), so saving only a weight
    // or photo never gets blocked.
    final typed = _name.text.trim();
    final name = typed.isEmpty ? Profile.defaultName : typed;
    final weightText = _weight.text.trim().replaceAll(',', '.');
    final weight = weightText.isEmpty ? null : double.tryParse(weightText);

    setState(() {
      _nameError = null;
      _weightError = weightText.isNotEmpty &&
              (weight == null ||
                  weight < Profile.minWeightKg ||
                  weight > Profile.maxWeightKg)
          ? weightErrorText
          : null;
    });
    if (_nameError != null || _weightError != null) return;

    setState(() => _saving = true);
    final old = ref.read(profileProvider).valueOrNull?.photoPath;
    await ref.read(profileRepositoryProvider).save(
        Profile(displayName: name, photoPath: _photoPath, weightKg: weight));
    // Remove the previous photo file once the new one is saved.
    if (old != null && old != _photoPath) {
      final f = File(old);
      if (f.existsSync()) f.deleteSync();
    }
    ref.invalidate(profileProvider);
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    if (profile != null) _fill(profile);
    final preview = Profile(
      displayName:
          _name.text.trim().isEmpty ? Profile.defaultName : _name.text.trim(),
      photoPath: _photoPath,
    );

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Edit profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          Center(child: ProfileAvatar(profile: preview, size: 96)),
          const SizedBox(height: AppSpace.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _pickPhoto,
                icon: const Icon(Icons.photo_outlined, color: AppColors.lime),
                label: Text(_photoPath == null ? 'Add photo' : 'Change photo',
                    style: const TextStyle(color: AppColors.lime)),
              ),
              if (_photoPath != null)
                TextButton(
                  onPressed: () => setState(() => _photoPath = null),
                  child: const Text('Remove',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            key: const Key('name-field'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Name',
              hintText: 'Shown on your share cards',
              errorText: _nameError,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          TextField(
            key: const Key('weight-field'),
            controller: _weight,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Weight (kg)',
              helperText: 'Optional. Used only to estimate calories.',
              errorText: _weightError,
            ),
          ),
          const SizedBox(height: AppSpace.xxl),
          LimeButton(
            label: 'Save',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
