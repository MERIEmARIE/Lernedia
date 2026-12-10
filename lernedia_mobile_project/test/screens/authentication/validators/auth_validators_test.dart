import 'package:flutter_test/flutter_test.dart';
import 'package:lernedia_mobile_project/screens/authentication/validators/auth_validators.dart';

void main() {
  group('AuthValidators.email', () {
    test('rejects empty', () {
      expect(AuthValidators.email(''), 'Email is required');
      expect(AuthValidators.email(null), 'Email is required');
      expect(AuthValidators.email('   '), 'Email is required');
    });

    test('rejects malformed addresses', () {
      for (final bad in ['plain', 'a@b', 'a@b.', '@b.com', 'a b@c.com']) {
        expect(AuthValidators.email(bad), isNotNull, reason: 'input: "$bad"');
      }
    });

    test('accepts valid addresses', () {
      for (final ok in [
        'a@b.co',
        'maya.chen@gmail.com',
        'user+tag@domain.io',
        'MAYA@EXAMPLE.COM',
      ]) {
        expect(AuthValidators.email(ok), isNull, reason: 'input: "$ok"');
      }
    });

    test('trims whitespace before validating', () {
      expect(AuthValidators.email('  a@b.co  '), isNull);
    });
  });

  group('AuthValidators.password', () {
    test('rejects empty / null', () {
      expect(AuthValidators.password(''), isNotNull);
      expect(AuthValidators.password(null), isNotNull);
    });

    test('rejects too short', () {
      expect(AuthValidators.password('12345'), contains('at least 6'));
    });

    test('accepts 6+ chars', () {
      expect(AuthValidators.password('12345678'), isNull);
      expect(AuthValidators.password('correcthorsebatterystaple'), isNull);
    });
  });

  group('AuthValidators.confirmPassword', () {
    test('rejects empty', () {
      expect(AuthValidators.confirmPassword('', 'abc123'), isNotNull);
    });

    test('rejects mismatch', () {
      expect(
        AuthValidators.confirmPassword('abc123', 'abc124'),
        'Passwords do not match',
      );
    });

    test('accepts match', () {
      expect(AuthValidators.confirmPassword('abc123', 'abc123'), isNull);
    });
  });

  group('AuthValidators.fullName', () {
    test('rejects empty', () {
      expect(AuthValidators.fullName(''), isNotNull);
      expect(AuthValidators.fullName(null), isNotNull);
    });

    test('rejects single character', () {
      expect(AuthValidators.fullName('A'), contains('at least 2'));
    });

    test('rejects names containing digits', () {
      expect(AuthValidators.fullName('Maya123'), 'Name cannot contain numbers');
    });

    test('rejects names with no letters', () {
      expect(AuthValidators.fullName('---'), isNotNull);
      expect(AuthValidators.fullName('!!!'), isNotNull);
    });

    test('accepts Latin, accented, Cyrillic, Arabic', () {
      for (final ok in [
        'Maya Chen',
        'Émile Zola',
        'Иван Петров',
        'محمد علي',
        "O'Brien",
        'Maya-Chen',
      ]) {
        expect(AuthValidators.fullName(ok), isNull, reason: 'input: "$ok"');
      }
    });

    test('trims before validating', () {
      expect(AuthValidators.fullName('  Maya Chen  '), isNull);
    });
  });

  group('AuthValidators.phoneNumber (Option B: + or 0)', () {
    test('rejects empty', () {
      expect(AuthValidators.phoneNumber(''), isNotNull);
      expect(AuthValidators.phoneNumber(null), isNotNull);
    });

    test('rejects the ambiguous bare-digit case', () {
      // No + and no leading 0 — this is the case Option B was designed for.
      expect(AuthValidators.phoneNumber('555123456'), isNotNull);
    });

    test('rejects too short / too long', () {
      expect(AuthValidators.phoneNumber('+12345'), isNotNull); // 5 digits
      expect(AuthValidators.phoneNumber('+1234567890123456'), isNotNull); // 16 digits
    });

    test('rejects letters and other junk', () {
      expect(AuthValidators.phoneNumber('+213555abc'), isNotNull);
      expect(AuthValidators.phoneNumber('call-me'), isNotNull);
    });

    test('accepts international format with +', () {
      expect(AuthValidators.phoneNumber('+213555123456'), isNull);
      expect(AuthValidators.phoneNumber('+15551234567'), isNull);
    });

    test('accepts local trunk prefix 0', () {
      expect(AuthValidators.phoneNumber('0555123456'), isNull);
    });

    test('accepts common separators (spaces, dashes, parens)', () {
      expect(AuthValidators.phoneNumber('+213 555 12 34 56'), isNull);
      expect(AuthValidators.phoneNumber('+213-555-12-34-56'), isNull);
      expect(AuthValidators.phoneNumber('(0213) 555-1234'), isNotNull); // starts with ( — invalid
      expect(AuthValidators.phoneNumber('+1 (555) 123-4567'), isNull);
    });
  });
}