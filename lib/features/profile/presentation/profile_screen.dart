import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/config/app_config.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../auth/presentation/session_actions.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../domain/profile.dart';
import 'profile_avatar.dart';
import 'profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final unread = ref.watch(unreadNotificationsProvider);
    final isGuest = ref.watch(guestModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: profile.view(
        loadingMessage: 'Loading profile…',
        onRetry: () => ref.invalidate(profileProvider),
        data: (p) {
          final photo = ref.watch(profilePhotoProvider(p.email)).valueOrNull;
          return ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.lg),
            children: [
              Reveal(
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.82, end: 1),
                    duration: AppMotion.slow,
                    curve: AppMotion.spring,
                    builder: (context, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: ProfileAvatar(
                      profile: p,
                      photo: photo,
                      radius: 42,
                      onTap: () => _changePhoto(context, ref, p, photo != null),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Reveal(
                delay: const Duration(milliseconds: 50),
                child: Column(children: [
                  Text(p.fullName,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    isGuest ? 'Browsing without an account' : p.email,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.palette.muted),
                  ),
                  if (isGuest) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Center(child: _DemoChip(label: 'Guest session'))
                  ] else if (AppConfig.useMock) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Center(child: _DemoChip())
                  ],
                ]),
              ),
              const SizedBox(height: AppSpacing.lg),
              Reveal(
                delay: const Duration(milliseconds: 100),
                child: AppCard(
                  child: Column(children: [
                    _InfoRow(Icons.phone_outlined,
                        p.phone.isEmpty ? 'No phone number yet' : p.phone),
                    const SizedBox(height: 10),
                    _InfoRow(Icons.location_on_outlined, p.addressLine),
                  ]),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Reveal(
                delay: const Duration(milliseconds: 150),
                child: AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    _MenuTile(Icons.edit_outlined, 'Edit profile',
                        () => _openEdit(context, p)),
                    const Divider(),
                    _MenuTile(Icons.receipt_long_outlined, 'Order history',
                        () => context.go('/orders')),
                    const Divider(),
                    _MenuTile(Icons.notifications_none_rounded, 'Notifications',
                        () => context.push('/notifications'),
                        badge: unread),
                    const Divider(),
                    _MenuTile(Icons.settings_outlined, 'Settings',
                        () => context.push('/settings')),
                  ]),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Reveal(
                delay: const Duration(milliseconds: 200),
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final signingIn = isGuest;
                    final ok = await confirmDialog(
                      context,
                      title: signingIn ? 'Sign in?' : 'Log out?',
                      message: signingIn
                          ? 'Sign in to order from stores and keep your order '
                              'history.'
                          : 'You will need to log in again to place orders.',
                      confirmLabel: signingIn ? 'Sign in' : 'Log out',
                      destructive: !signingIn,
                    );
                    if (ok) {
                      HapticFeedback.lightImpact();
                      if (signingIn) {
                        await exitGuestForLogin(ref);
                      } else {
                        await performLogout(ref);
                      }
                    }
                  },
                  icon: Icon(
                      isGuest ? Icons.login_rounded : Icons.logout_rounded,
                      color: isGuest ? null : AppColors.danger),
                  label: Text(
                    isGuest ? 'Sign in' : 'Log out',
                    style: isGuest
                        ? null
                        : const TextStyle(color: AppColors.danger),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _changePhoto(
      BuildContext context, WidgetRef ref, UserProfile p, bool hasPhoto) async {
    final action = await showProfilePhotoActions(context, hasPhoto: hasPhoto);
    if (action == null || !context.mounted) return;
    await applyProfilePhotoAction(context, ref, p, action);
  }

  void _openEdit(BuildContext context, UserProfile p) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditProfileSheet(profile: p),
    );
  }
}

class _DemoChip extends StatelessWidget {
  const _DemoChip({this.label = 'Demo account'});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
            color: AppColors.info.withAlpha(28),
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 20, color: context.palette.muted),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ]);
}

class _MenuTile extends StatelessWidget {
  const _MenuTile(this.icon, this.label, this.onTap, {this.badge = 0});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badge;
  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (badge > 0) ...[
            Badge(label: Text('$badge')),
            const SizedBox(width: 8),
          ],
          const Icon(Icons.chevron_right_rounded),
        ]),
        onTap: onTap,
      );
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet({required this.profile});
  final UserProfile profile;
  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _street = TextEditingController(text: widget.profile.street);
  late final _building = TextEditingController(text: widget.profile.building);
  late final _city = TextEditingController(text: widget.profile.city);
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _street, _building, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateProfile(widget.profile.copyWith(
            fullName: _name.text.trim(),
            phone: _phone.text.trim(),
            street: _street.text.trim(),
            building: _building.text.trim(),
            city: _city.text.trim(),
          ));
      ref.invalidate(profileProvider);
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Profile updated.')));
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePhoto(bool hasPhoto) async {
    final action = await showProfilePhotoActions(context, hasPhoto: hasPhoto);
    if (action == null || !mounted) return;
    await applyProfilePhotoAction(context, ref, widget.profile, action);
  }

  @override
  Widget build(BuildContext context) {
    final photo =
        ref.watch(profilePhotoProvider(widget.profile.email)).valueOrNull;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md,
          AppSpacing.md + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _form,
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit profile',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Center(
                child: ProfileAvatar(
                  profile: widget.profile,
                  photo: photo,
                  radius: 36,
                  onTap: () => _changePhoto(photo != null),
                ),
              ),
              Center(
                child: TextButton.icon(
                  onPressed: () => _changePhoto(photo != null),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: Text(photo == null ? 'Add photo' : 'Change photo'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                key: const Key('ep-name'),
                controller: _name,
                decoration: InputDecoration(labelText: context.tr('Full name')),
                validator: Validators.fullName,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              TextFormField(
                key: const Key('ep-phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration:
                    InputDecoration(labelText: context.tr('Phone number')),
                validator: Validators.phone,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              TextFormField(
                controller: _street,
                decoration:
                    InputDecoration(labelText: context.tr('Street address')),
                validator: (v) => Validators.required(v, 'Street address'),
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: TextFormField(
                    controller: _building,
                    decoration: InputDecoration(
                        labelText: context.tr('Building / apt')),
                    validator: (v) => Validators.required(v, 'Building / apt'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: TextFormField(
                    controller: _city,
                    decoration: InputDecoration(labelText: context.tr('City')),
                    validator: (v) => Validators.required(v, 'City'),
                  ),
                ),
              ]),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  transitionBuilder: fadeScaleTransition,
                  child: _saving
                      ? const SizedBox(
                          key: ValueKey('saving'),
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save changes', key: ValueKey('save-label')),
                ),
              ),
            ]),
      ),
    );
  }
}
