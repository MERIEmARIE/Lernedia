import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';

class AuthValidators {
  static const _minPasswordLength = 8;
  static const _minLoginPasswordLength = 6;
  static const _minNameLength = 2;
  static const _minPhoneDigits = 7;
  static const _maxPhoneDigits = 15;

  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final _hasLower = RegExp(r'[a-z]');
  static final _hasUpper = RegExp(r'[A-Z]');
  static final _hasDigit = RegExp(r'[0-9]');
  static final _hasSpecial = RegExp(r'[^A-Za-z0-9]');
  static final _hasLetter = RegExp(
    r'[A-Za-z\u00C0-\u024F\u0400-\u04FF\u0600-\u06FF]',
  );
  static final _phoneStripped = RegExp(r'^(\+|0)\d{6,14}$');

  // Original methods retained for compatibility with existing unit tests.
  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < _minLoginPasswordLength) {
      return 'Password must be at least $_minLoginPasswordLength characters';
    }
    return null;
  }

  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < _minPasswordLength) {
      return 'Password must be at least $_minPasswordLength characters';
    }
    if (!_hasLower.hasMatch(value)) return 'Must include a lowercase letter';
    if (!_hasUpper.hasMatch(value)) return 'Must include an uppercase letter';
    if (!_hasDigit.hasMatch(value)) return 'Must include a digit';
    if (!_hasSpecial.hasMatch(value)) return 'Must include a special character';
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != originalPassword) return 'Passwords do not match';
    return null;
  }

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required';
    if (v.length < _minNameLength) {
      return 'Name must be at least $_minNameLength characters';
    }
    if (_hasDigit.hasMatch(v)) return 'Name cannot contain numbers';
    if (!_hasLetter.hasMatch(v)) return 'Name must contain letters';
    return null;
  }

  static String? phoneNumber(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Phone number is required';

    // The number must begin with + or 0 before separators are removed.
    if (!v.startsWith('+') && !v.startsWith('0')) {
      return 'Phone must start with + or 0 and contain only digits';
    }

    final cleaned = v.replaceAll(RegExp(r'[\s\-().]'), '');
    if (!_phoneStripped.hasMatch(cleaned)) {
      return 'Phone must start with + or 0 and contain only digits';
    }

    final digits = cleaned.replaceAll('+', '');
    if (RegExp(r'^0+$').hasMatch(digits)) return 'Enter a valid phone number';

    if (digits.length < _minPhoneDigits || digits.length > _maxPhoneDigits) {
      return 'Phone must be $_minPhoneDigits–$_maxPhoneDigits digits';
    }
    return null;
  }

  // Localized methods used by the UI.
  static AppLocalizations _l10n(BuildContext context) =>
      AppLocalizations.of(context)!;

  static String? emailLocalized(BuildContext context, String? value) {
    final error = email(value);
    if (error == null) return null;
    final l = _l10n(context);
    return error == 'Email is required'
        ? l.emailRequired
        : l.validEmailRequired;
  }

  static String? passwordLocalized(BuildContext context, String? value) {
    final error = password(value);
    if (error == null) return null;
    final l = _l10n(context);
    return error == 'Password is required'
        ? l.passwordRequired
        : l.passwordMinLength(_minLoginPasswordLength);
  }

  static String? newPasswordLocalized(BuildContext context, String? value) {
    final error = newPassword(value);
    if (error == null) return null;
    final l = _l10n(context);

    switch (error) {
      case 'Password is required':
        return l.passwordRequired;
      case 'Password must be at least 8 characters':
        return l.passwordMinLength(_minPasswordLength);
      case 'Must include a lowercase letter':
        return l.passwordLowercase;
      case 'Must include an uppercase letter':
        return l.passwordUppercase;
      case 'Must include a digit':
        return l.passwordDigit;
      case 'Must include a special character':
        return l.passwordSpecial;
      default:
        return error;
    }
  }

  static String? confirmPasswordLocalized(
    BuildContext context,
    String? value,
    String originalPassword,
  ) {
    final error = confirmPassword(value, originalPassword);
    if (error == null) return null;
    final l = _l10n(context);
    return error == 'Please confirm your password'
        ? l.confirmPasswordRequired
        : l.passwordsDoNotMatch;
  }

  static String? fullNameLocalized(BuildContext context, String? value) {
    final error = fullName(value);
    if (error == null) return null;
    final l = _l10n(context);

    switch (error) {
      case 'Full name is required':
        return l.fullNameRequired;
      case 'Name must be at least 2 characters':
        return l.nameMinLength(_minNameLength);
      case 'Name cannot contain numbers':
        return l.nameNoNumbers;
      case 'Name must contain letters':
        return l.nameMustContainLetters;
      default:
        return error;
    }
  }

  static String? phoneNumberLocalized(BuildContext context, String? value) {
    final error = phoneNumber(value);
    if (error == null) return null;
    final l = _l10n(context);

    switch (error) {
      case 'Phone number is required':
        return l.phoneRequired;
      case 'Phone must start with + or 0 and contain only digits':
        return l.phoneFormatInvalid;
      case 'Enter a valid phone number':
        return l.phoneInvalid;
      default:
        return l.phoneDigitLength(_minPhoneDigits, _maxPhoneDigits);
    }
  }
}
