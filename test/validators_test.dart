import 'package:flutter_test/flutter_test.dart';
import 'package:swiftdrop_app/core/validators.dart';

void main() {
  test('email validation', () {
    expect(Validators.email(''), isNotNull);
    expect(Validators.email('a@b'), isNotNull);
    expect(Validators.email('a@b.com'), isNull);
  });

  test('password validation', () {
    expect(Validators.password(''), isNotNull);
    expect(Validators.password('short'), isNotNull);
    expect(Validators.password('longenough'), isNull);
  });

  test('confirm password must match', () {
    expect(Validators.confirmPassword('', 'abc12345'), isNotNull);
    expect(Validators.confirmPassword('different', 'abc12345'), isNotNull);
    expect(Validators.confirmPassword('abc12345', 'abc12345'), isNull);
  });

  test('required / fullName', () {
    expect(Validators.required('  ', 'City'), 'City is required');
    expect(Validators.required('Cairo', 'City'), isNull);
    expect(Validators.fullName(''), isNotNull);
    expect(Validators.fullName('A'), isNotNull);
    expect(Validators.fullName('Ali Hassan'), isNull);
  });

  test('phone validation', () {
    expect(Validators.phone(''), isNotNull);
    expect(Validators.phone('abc'), isNotNull);
    expect(Validators.phone('123'), isNotNull);
    expect(Validators.phone('01000000000'), isNull);
    expect(Validators.phone('+20 100 000 0000'), isNull);
  });

  test('otp validation', () {
    expect(Validators.otp(''), isNotNull);
    expect(Validators.otp('12345'), isNotNull);
    expect(Validators.otp('12a456'), isNotNull);
    expect(Validators.otp('123456'), isNull);
  });
}
