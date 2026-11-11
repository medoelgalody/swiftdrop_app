import 'dart:async';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/config/app_config.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/mock/demo_data.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/app_widgets.dart';
import 'auth_state.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.email});
  final String email;
  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const _cooldown = 30;
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  Timer? _timer;
  int _seconds = _cooldown;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _seconds =
        _cooldown; // no setState needed: callers rebuild (initState / _resend)
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) {
        t.cancel();
      }
      if (mounted)
        setState(() => _seconds = _seconds - 1 < 0 ? 0 : _seconds - 1);
    });
  }

  Future<void> _verify() async {
    final auth = ref.read(authRepositoryProvider);
    final usesLink = auth.usesEmailVerificationLink;
    if (!usesLink && !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await auth.confirmEmail(widget.email, usesLink ? '' : _code.text.trim());
      if (!mounted) return;
      HapticFeedback.lightImpact();
      showSnack(context, 'Email verified. You can log in now.');
      context.go('/login');
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    try {
      final auth = ref.read(authRepositoryProvider);
      await auth.resendOtp(widget.email);
      if (!mounted) return;
      setState(_startTimer);
      showSnack(
          context,
          auth.usesEmailVerificationLink
              ? 'A new verification link was sent.'
              : 'A new code was sent.');
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usesLink =
        ref.watch(authRepositoryProvider).usesEmailVerificationLink;
    return Scaffold(
      appBar: AppBar(title: const Text('Verify your email')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _form,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                          usesLink
                              ? 'We sent a verification link to '
                                  '${widget.email}. Open the link, then come '
                                  'back and tap the button below.'
                              : 'We sent a 6-digit code to ${widget.email}.',
                          style: TextStyle(
                              color: context.palette.muted, fontSize: 15)),
                      if (AppConfig.useMock && !usesLink) ...[
                        const SizedBox(height: AppSpacing.md),
                        const Text('Demo mode: use code ${DemoData.demoOtp}.',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ],
                      if (!usesLink) ...[
                        const SizedBox(height: AppSpacing.lg),
                        TextFormField(
                          key: const Key('otp'),
                          controller: _code,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          style:
                              const TextStyle(fontSize: 22, letterSpacing: 6),
                          decoration: InputDecoration(
                              labelText: context.tr('Verification code'),
                              counterText: ''),
                          validator: Validators.otp,
                        ),
                      ],
                      AnimatedSize(
                        duration: AppMotion.base,
                        curve: AppMotion.curve,
                        alignment: Alignment.topCenter,
                        child: _error == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Text(_error!,
                                    style: const TextStyle(
                                        color: AppColors.danger)),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton(
                        onPressed: _busy ? null : _verify,
                        child: AnimatedSwitcher(
                          duration: AppMotion.fast,
                          transitionBuilder: fadeScaleTransition,
                          child: _busy
                              ? const SizedBox(
                                  key: ValueKey('busy'),
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : Text(
                                  usesLink
                                      ? "I've verified my email"
                                      : 'Verify',
                                  key: const ValueKey('verify-label')),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: _seconds > 0 ? null : _resend,
                        child: AnimatedSwitcher(
                          duration: AppMotion.fast,
                          transitionBuilder: fadeScaleTransition,
                          child: Text(
                            _seconds > 0
                                ? 'Resend code in ${_seconds}s'
                                : 'Resend code',
                            key: ValueKey(_seconds > 0),
                          ),
                        ),
                      ),
                    ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
