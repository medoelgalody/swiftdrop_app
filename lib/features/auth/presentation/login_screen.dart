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
import '../../../core/mock/demo_data.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/validators.dart';
import '../../../core/widgets/app_widgets.dart';
import 'auth_state.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login(String email, String password) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).login(email, password);
      HapticFeedback.lightImpact();
      await markLoggedIn(ref);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await _login(_email.text.trim(), _password.text);
  }

  Future<void> _demoLogin() async {
    _email.text = DemoData.demoEmail;
    _password.text = DemoData.demoPassword;
    await _login(DemoData.demoEmail, DemoData.demoPassword);
  }

  Future<void> _googleLogin() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      HapticFeedback.lightImpact();
      await markLoggedIn(ref);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _guestLogin() async {
    HapticFeedback.selectionClick();
    await ref.read(preferencesStoreProvider).setBool(guestSessionKey, true);
    ref.read(guestModeProvider.notifier).state = true;
    ref.read(sessionProvider.notifier).set(SessionStatus.guest);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      const SizedBox(height: AppSpacing.md),
                      Reveal(
                        child: Row(children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.72, end: 1),
                            duration: const Duration(milliseconds: 650),
                            curve: AppMotion.spring,
                            builder: (context, v, child) =>
                                Transform.scale(scale: v, child: child),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                'assets/branding/swiftdrop_mark.png',
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                semanticLabel: 'SwiftDrop logo',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text('SwiftDrop',
                              style: Theme.of(context).textTheme.headlineSmall),
                        ]),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Reveal(
                        delay: const Duration(milliseconds: 70),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Welcome back',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium),
                              const SizedBox(height: 4),
                              Text('Sign in to order from stores near you.',
                                  style:
                                      TextStyle(color: context.palette.muted)),
                            ]),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (AppConfig.useMock) ...[
                        const Reveal(
                            delay: Duration(milliseconds: 110),
                            child: DemoBanner()),
                        const SizedBox(height: AppSpacing.md)
                      ],
                      TextFormField(
                        key: const Key('email'),
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration:
                            InputDecoration(labelText: context.tr('Email')),
                        validator: Validators.email,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const Key('password'),
                        controller: _password,
                        obscureText: _hide,
                        decoration: InputDecoration(
                          labelText: context.tr('Password'),
                          suffixIcon: IconButton(
                            tooltip: _hide
                                ? context.tr('Show password')
                                : context.tr('Hide password'),
                            icon: AnimatedSwitcher(
                              duration: AppMotion.fast,
                              transitionBuilder: fadeScaleTransition,
                              child: Icon(
                                _hide
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                key: ValueKey(_hide),
                              ),
                            ),
                            onPressed: () => setState(() => _hide = !_hide),
                          ),
                        ),
                        validator: Validators.password,
                      ),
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
                        onPressed: _busy ? null : _submit,
                        child: AnimatedSwitcher(
                          duration: AppMotion.fast,
                          transitionBuilder: fadeScaleTransition,
                          child: _busy
                              ? const SizedBox(
                                  key: ValueKey('busy'),
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : const Text('Log in',
                                  key: ValueKey('login-label')),
                        ),
                      ),
                      if (AppConfig.useMock) ...[
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          key: const Key('demo-login'),
                          onPressed: _busy ? null : _demoLogin,
                          icon: const Icon(Icons.play_circle_outline_rounded),
                          label: const Text('Continue as Demo User'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Demo account: ${DemoData.demoEmail} / ${DemoData.demoPassword}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: context.palette.muted, fontSize: 12),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton.icon(
                        key: const Key('google-login'),
                        onPressed: _busy ? null : _googleLogin,
                        icon: const Icon(Icons.email_outlined),
                        label: const Text('Continue with Gmail'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton.icon(
                        key: const Key('guest-login'),
                        onPressed: _busy ? null : _guestLogin,
                        icon: const Icon(Icons.person_outline_rounded),
                        label: const Text('Continue as guest'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text("Don't have an account?",
                              style: TextStyle(color: context.palette.muted)),
                          TextButton(
                              onPressed: () => context.push('/register'),
                              child: const Text('Sign up')),
                        ],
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
