import 'localization/app_localizations.dart';

class Validators {
  static String _tr(String value) => AppLocalizations.global(value);

  static String? email(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return _tr('Email is required');
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)
        ? null
        : _tr('Enter a valid email');
  }

  /// Mirror the backend Identity password policy once verified.
  static String? password(String? v) {
    if ((v ?? '').isEmpty) return _tr('Password is required');
    return v!.length < 8 ? _tr('At least 8 characters') : null;
  }

  static String? confirmPassword(String? v, String original) {
    if ((v ?? '').isEmpty) return _tr('Please confirm your password');
    return v == original ? null : _tr('Passwords do not match');
  }

  static String? required(String? v, [String label = 'This field']) {
    if (v != null && v.trim().isNotEmpty) return null;
    final translatedLabel = _tr(label);
    return _tr('$translatedLabel is required');
  }

  static String? fullName(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return _tr('Full name is required');
    return s.length < 2 ? _tr('Enter your full name') : null;
  }

  static String? phone(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return _tr('Phone number is required');
    if (!RegExp(r'^[0-9+\s\-()]+$').hasMatch(s)) return _tr('Use digits only');
    final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
    return (digits.length < 8 || digits.length > 15)
        ? _tr('Enter a valid phone number')
        : null;
  }

  static String? otp(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return _tr('Enter the 6-digit code');
    return RegExp(r'^[0-9]{6}$').hasMatch(s)
        ? null
        : _tr('Code must be 6 digits');
  }
}
