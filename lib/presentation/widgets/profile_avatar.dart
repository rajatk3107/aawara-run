import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/profile_repository.dart';

/// Round profile picture. Falls back to initials when there is no photo or
/// the stored file no longer exists (e.g. app data was partly cleared).
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, this.size = 64});

  final Profile profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    final path = profile.photoPath;
    final file = path == null ? null : File(path);
    final hasPhoto = file != null && file.existsSync();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceHigh,
        border: Border.all(color: AppColors.lime, width: 2),
        image: hasPhoto
            ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
            : null,
      ),
      alignment: Alignment.center,
      child: hasPhoto
          ? null
          : Text(
              profile.initials,
              style: TextStyle(
                fontFamily: AppText.display,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.4,
                color: AppColors.lime,
              ),
            ),
    );
  }
}
