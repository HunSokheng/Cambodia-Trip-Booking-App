/// Why a value failed validation. Language-neutral: the presentation layer
/// turns these into localized messages (`ValidationErrorText`).
enum ValidationError {
  nameRequired,
  nameTooShort,
  nameTooLong,
  emailRequired,
  emailInvalid,
  phoneRequired,
  phoneInvalidChars,
  phoneLength,
  tooLong,
}

/// Input validation shared by forms and domain use cases.
/// Each method returns `null` when valid.
abstract final class Validators {
  static const nameMaxLength = 60;
  static const specialRequestsMaxLength = 300;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  // Digits with optional leading +, spaces, dashes or brackets.
  static final _phoneChars = RegExp(r'^\+?[0-9\s\-()]+$');
  // Control characters (except tab/newline) are never valid input.
  static final _control = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');

  static ValidationError? requiredName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return ValidationError.nameRequired;
    if (v.length < 2) return ValidationError.nameTooShort;
    if (v.length > nameMaxLength || _control.hasMatch(v)) {
      return ValidationError.nameTooLong;
    }
    return null;
  }

  static ValidationError? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return ValidationError.emailRequired;
    if (v.length > 254 || !_email.hasMatch(v)) {
      return ValidationError.emailInvalid;
    }
    return null;
  }

  static ValidationError? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return ValidationError.phoneRequired;
    if (!_phoneChars.hasMatch(v)) return ValidationError.phoneInvalidChars;
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8 || digits.length > 15) {
      return ValidationError.phoneLength;
    }
    return null;
  }

  /// Optional free text with a length cap.
  static ValidationError? Function(String?) maxLength(int max) =>
      (value) => (value?.length ?? 0) > max ? ValidationError.tooLong : null;

  /// Trims and strips control characters before storing user text.
  static String sanitize(String value) => value.replaceAll(_control, '').trim();
}
