import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/widgets/app_widgets.dart';
import '../domain/profile.dart';
import 'profile_providers.dart';

/// Round avatar with an optional camera badge. Falls back to the profile's
/// initials when no photo has been chosen (or the stored image is unreadable).
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    this.photo,
    this.radius = 40,
    this.onTap,
  });

  final UserProfile profile;
  final Uint8List? photo;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;
    final fallback = Center(
      child: Text(
        profile.initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    final circle = Container(
      width: diameter,
      height: diameter,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.brand,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(28),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: photo == null
          ? fallback
          : Image.memory(
              photo!,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );

    if (onTap == null) return circle;

    return Semantics(
      button: true,
      label: context.tr('Change profile photo'),
      child: Tooltip(
        message: context.tr('Change profile photo'),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                circle,
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.brand,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(30),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum ProfilePhotoAction { gallery, camera, remove }

/// Bottom sheet with the available photo actions. Camera is hidden on desktop
/// and web, where the platform picker does not support it.
Future<ProfilePhotoAction?> showProfilePhotoActions(
  BuildContext context, {
  required bool hasPhoto,
}) {
  final allowCamera = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  return showModalBottomSheet<ProfilePhotoAction>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(
            leading: Icon(Icons.account_circle_outlined),
            title: Text('Profile photo'),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () => Navigator.of(ctx).pop(ProfilePhotoAction.gallery),
          ),
          if (allowCamera)
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.of(ctx).pop(ProfilePhotoAction.camera),
            ),
          if (hasPhoto)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.danger),
              title: const Text(
                'Remove photo',
                style: TextStyle(color: AppColors.danger),
              ),
              onTap: () => Navigator.of(ctx).pop(ProfilePhotoAction.remove),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 4, AppSpacing.md, AppSpacing.md),
            child: Text(
              'Your photo is saved on this device.',
              style: TextStyle(color: context.palette.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Runs the chosen action and reports success or failure with a snackbar.
Future<void> applyProfilePhotoAction(
  BuildContext context,
  WidgetRef ref,
  UserProfile profile,
  ProfilePhotoAction action,
) async {
  final controller = ref.read(profilePhotoProvider(profile.email).notifier);
  try {
    final changed = switch (action) {
      ProfilePhotoAction.gallery => await controller.pickFromGallery(),
      ProfilePhotoAction.camera => await controller.takePhoto(),
      ProfilePhotoAction.remove => await controller.remove(),
    };
    if (!context.mounted || !changed) return;

    HapticFeedback.lightImpact();
    showSnack(
      context,
      action == ProfilePhotoAction.remove
          ? 'Profile photo removed.'
          : 'Profile photo updated.',
    );
  } catch (e) {
    if (context.mounted) showSnack(context, errorText(e));
  }
}
