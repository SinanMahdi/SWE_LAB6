import 'package:flutter_test/flutter_test.dart';
import 'package:healthfinder/core/validators.dart';

/// Same rules as AuthService on the server, so users see errors early.
void main() {
  group('validatePhone', () {
    test('accepts 11-digit Bangladeshi mobile numbers', () {
      expect(validatePhone('01712345678'), isNull);
      expect(validatePhone(' 01912345678 '), isNull);
    });

    test('rejects empty, short, long and non-mobile numbers', () {
      expect(validatePhone(''), 'Phone number is required.');
      expect(validatePhone('0171234567'), isNotNull); // 10 digits
      expect(validatePhone('017123456789'), isNotNull); // 12 digits
      expect(validatePhone('01212345678'), isNotNull); // 012 is not a mobile prefix
      expect(validatePhone('0171234567a'), isNotNull);
    });
  });

  group('validatePassword', () {
    test('needs 8+ characters with letters and digits', () {
      expect(validatePassword('demo1234'), isNull);
      expect(validatePassword('abc12'), isNotNull);
      expect(validatePassword('abcdefgh'), isNotNull);
      expect(validatePassword('12345678'), isNotNull);
    });
  });

  group('validateName', () {
    test('needs 2 to 80 characters after trimming', () {
      expect(validateName('Sinan'), isNull);
      expect(validateName(' A '), isNotNull);
      expect(validateName('x' * 81), isNotNull);
    });
  });
}
