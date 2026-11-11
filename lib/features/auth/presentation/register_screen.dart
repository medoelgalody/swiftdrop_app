import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/localized_text.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/validators.dart';
import 'auth_state.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _email.text.trim();
    try {
      await ref.read(authRepositoryProvider).register(
            fullName: _name.text.trim(),
            email: email,
            password: _password.text,
          );
      if (!mounted) return;
      HapticFeedback.lightImpact();
      // Skip email verification: sign the new account in directly.
      await ref.read(authRepositoryProvider).login(email, _password.text);
      if (!mounted) return;
      await markLoggedIn(ref);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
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
                      TextFormField(
                        key: const Key('reg-name'),
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            InputDecoration(labelText: context.tr('Full name')),
                        validator: Validators.fullName,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const Key('reg-email'),
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration:
                            InputDecoration(labelText: context.tr('Email')),
                        validator: Validators.email,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const Key('reg-password'),
                        controller: _password,
                        obscureText: true,
                        decoration: InputDecoration(
                            labelText: context.tr('Password'),
                            helperText: context.tr('At least 8 characters')),
                        validator: Validators.password,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const Key('reg-confirm'),
                        controller: _confirm,
                        obscureText: true,
                        decoration: InputDecoration(
                            labelText: context.tr('Confirm password')),
                        validator: (v) =>
                            Validators.confirmPassword(v, _password.text),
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
                      OutlinedButton.icon(
                        key: const Key('google-register'),
                        onPressed: _busy ? null : _googleLogin,
                        icon: const Icon(Icons.email_outlined),
                        label: const Text('Continue with Gmail'),
                      ),
                      const SizedBox(height: AppSpacing.md),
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
                              : const Text('Create account',
                                  key: ValueKey('create-label')),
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
