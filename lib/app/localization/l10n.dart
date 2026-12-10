import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../core/errors/app_exception.dart';
import '../../core/validators/validators.dart';
import '../../features/destinations/domain/entities/destination.dart';
import '../../l10n/generated/app_localizations.dart';

export '../../l10n/generated/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Locale-aware formatting for the current UI language.
  AppFormats get formats =>
      AppFormats(Localizations.localeOf(this).toLanguageTag(), l10n);
}

/// Dates, prices and enum labels in the current language.
class AppFormats {
  const AppFormats(this.locale, this.l10n);

  final String locale;
  final AppLocalizations l10n;

  /// Prices stay in US dollars (the currency tourists pay in Cambodia).
  String usd(num amount) => NumberFormat.currency(
    locale: 'en_US',
    symbol: r'US$',
    decimalDigits: 0,
  ).format(amount.round());

  /// e.g. `Sat, Dec 12, 2026` / `ស, 12 ធ្នូ 2026`.
  String date(DateTime d) => DateFormat.yMMMEd(locale).format(d);

  /// e.g. `Sat, Dec 12`.
  String dayAndDate(DateTime d) => DateFormat.MMMEd(locale).format(d);

  /// `Daily`, `Weekends`, or short weekday names in week order.
  String weekdays(Set<int> days) {
    if (days.length == 7) return l10n.weekdaysDaily;
    if (days.length == 2 && days.containsAll({6, 7})) {
      return l10n.weekdaysWeekends;
    }
    final names = DateFormat.E(locale);
    // 2024-01-01 was a Monday, so day n of that week has weekday n.
    return (days.toList()..sort())
        .map((d) => names.format(DateTime(2024, 1, d)))
        .join(', ');
  }

  String category(DestinationCategory c) => switch (c) {
    DestinationCategory.temples => l10n.categoryTemples,
    DestinationCategory.beaches => l10n.categoryBeaches,
    DestinationCategory.nature => l10n.categoryNature,
    DestinationCategory.city => l10n.categoryCity,
    DestinationCategory.culture => l10n.categoryCulture,
  };

  String validation(ValidationError e, {int max = 0}) => switch (e) {
    ValidationError.nameRequired => l10n.validationNameRequired,
    ValidationError.nameTooShort => l10n.validationNameTooShort,
    ValidationError.nameTooLong => l10n.validationNameTooLong,
    ValidationError.emailRequired => l10n.validationEmailRequired,
    ValidationError.emailInvalid => l10n.validationEmailInvalid,
    ValidationError.phoneRequired => l10n.validationPhoneRequired,
    ValidationError.phoneInvalidChars => l10n.validationPhoneInvalidChars,
    ValidationError.phoneLength => l10n.validationPhoneLength,
    ValidationError.tooLong => l10n.validationTooLong(max),
  };

  /// User-facing message for any error (never shows raw exception text).
  String error(Object error) => switch (UnexpectedException.from(error)) {
    NetworkException() => l10n.errorNetwork,
    ServerException() => l10n.errorServer,
    UnauthorizedException() => l10n.errorUnauthorized,
    NotFoundException() => l10n.errorNotFound,
    ValidationException() => l10n.errorValidation,
    StorageException() => l10n.errorStorage,
    UnexpectedException() => l10n.errorUnexpected,
  };
}
