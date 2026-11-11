import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/config/app_config.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../auth/presentation/session_actions.dart';
import '../../notifications/presentation/notifications_providers.dart';
import '../domain/app_settings.dart';
import 'profile_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late AppSettings _saved;
  late AppSettings _draft;
  bool _saving = false;

  bool get _dirty => _draft != _saved;

  @override
  void initState() {
    super.initState();
    _saved = ref.read(settingsProvider);
    _draft = _saved;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(settingsProvider.notifier).save(_draft);
      if (!mounted) return;
      setState(() {
        _saved = _draft;
        _saving = false;
      });
      HapticFeedback.lightImpact();
      showSnack(context, 'Settings saved.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorText(e));
    }
  }

  /// Appearance and language apply instantly, so the whole app (including
  /// directionality) updates without a second tap. Any other pending toggle is
  /// saved along with them.
  Future<void> _applyImmediately(AppSettings next) async {
    setState(() {
      _draft = next;
      _saving = true;
    });
    try {
      await ref.read(settingsProvider.notifier).save(next);
      if (!mounted) return;
      setState(() {
        _saved = next;
        _draft = next;
        _saving = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showSnack(context, errorText(e));
    }
  }

  Future<void> _sendTestNotification() async {
    HapticFeedback.selectionClick();
    await ref.read(notificationsProvider.notifier).addTest();
    if (!mounted) return;
    showSnack(context, 'Test notification sent.');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SectionHeader(title: 'Appearance'),
          Reveal(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Night mode'),
                  subtitle: const Text('Dark colours across the app'),
                  value: _draft.darkMode,
                  onChanged: _saving
                      ? null
                      : (v) {
                          HapticFeedback.selectionClick();
                          _applyImmediately(_draft.copyWith(darkMode: v));
                        },
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.translate_rounded, size: 20),
                          const SizedBox(width: AppSpacing.md),
                          const Text('Language',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                        ]),
                        const SizedBox(height: AppSpacing.sm + 4),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SegmentedButton<AppLanguage>(
                            segments: const [
                              ButtonSegment(
                                value: AppLanguage.english,
                                label: Text('English'),
                              ),
                              ButtonSegment(
                                value: AppLanguage.arabic,
                                label: Text('العربية'),
                              ),
                            ],
                            selected: {_draft.language},
                            showSelectedIcon: false,
                            onSelectionChanged: _saving
                                ? null
                                : (selection) {
                                    HapticFeedback.selectionClick();
                                    _applyImmediately(_draft.copyWith(
                                        language: selection.single));
                                  },
                          ),
                        ),
                      ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 4),
          Reveal(
            delay: const Duration(milliseconds: 60),
            child: Row(children: [
              AnimatedSwitcher(
                duration: AppMotion.fast,
                transitionBuilder: fadeScaleTransition,
                child: Icon(
                  _dirty
                      ? Icons.edit_note_rounded
                      : Icons.check_circle_outline_rounded,
                  key: ValueKey(_dirty),
                  size: 18,
                  color: _dirty ? AppColors.warning : AppColors.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _dirty
                      ? 'You have unsaved changes.'
                      : 'Preferences are saved on this device.',
                  style: TextStyle(color: palette.muted, fontSize: 13),
                ),
              ),
            ]),
          ),
          const SectionHeader(title: 'Notifications'),
          Reveal(
            delay: const Duration(milliseconds: 90),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                SwitchListTile(
                  secondary: const Icon(Icons.receipt_long_outlined),
                  title: const Text('Order notifications'),
                  subtitle:
                      const Text('Get status updates for your deliveries.'),
                  value: _draft.orderNotifications,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setState(
                        () => _draft = _draft.copyWith(orderNotifications: v));
                  },
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.local_offer_outlined),
                  title: const Text('Promotional offers'),
                  subtitle:
                      const Text('Deals and recommendations from SwiftDrop.'),
                  value: _draft.promotionalOffers,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setState(
                        () => _draft = _draft.copyWith(promotionalOffers: v));
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.notification_add_outlined),
                  title: const Text('Send test notification'),
                  subtitle: const Text(
                      'Shows a sample alert in the notification center.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _sendTestNotification,
                ),
              ]),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Reveal(
            delay: const Duration(milliseconds: 120),
            child: FilledButton.icon(
              onPressed: _dirty && !_saving ? _save : null,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving…' : 'Save settings'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Reveal(
            delay: const Duration(milliseconds: 160),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                ListTile(
                  leading: const Icon(Icons.dns_outlined),
                  title: const Text('Data source'),
                  subtitle: Text(AppConfig.useMock
                      ? 'Demo mode: local sample data, no network'
                      : 'Live API: ${AppConfig.apiBaseUrl}'),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text('SwiftDrop'),
                  subtitle: Text('Version 0.2.0'),
                ),
              ]),
            ),
          ),
          if (AppConfig.useMock) ...[
            const SizedBox(height: AppSpacing.lg),
            const Reveal(
                delay: Duration(milliseconds: 200), child: DemoBanner()),
            const SizedBox(height: AppSpacing.sm + 4),
            Reveal(
              delay: const Duration(milliseconds: 240),
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await confirmDialog(
                    context,
                    title: 'Reset demo data?',
                    message:
                        'Orders, cart, accounts, profile edits and saved settings return to the starting state, and you will be logged out.',
                    confirmLabel: 'Reset',
                    destructive: true,
                  );
                  if (ok) {
                    HapticFeedback.mediumImpact();
                    await resetDemo(ref);
                  }
                },
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Reset demo data'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
