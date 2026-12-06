import 'package:material_ui/material_ui.dart';

/// Collection and utilities for supported languages in `expressive_wear_os`.
abstract final class ExpressiveLanguages {
  /// English (United States).
  static const Locale english = Locale('en', 'US');

  /// Spanish (Spain).
  static const Locale spanish = Locale('es', 'ES');

  /// Italian (Italy).
  static const Locale italian = Locale('it', 'IT');

  /// German (Germany).
  static const Locale german = Locale('de', 'DE');

  /// French (France).
  static const Locale french = Locale('fr', 'FR');

  /// Portuguese (Portugal).
  static const Locale portuguese = Locale('pt', 'PT');

  /// Default package locale (English).
  static const Locale defaultLocale = english;

  /// All locales supported and translated by this package.
  static const List<Locale> supportedLocales = <Locale>[
    english,
    spanish,
    italian,
    german,
    french,
    portuguese,
  ];

  /// Resolves a [Locale] from a language code (e.g. `'en'`, `'es'`, `'es_ES'`).
  ///
  /// Returns [defaultLocale] when [code] is null or unsupported.
  static Locale fromLanguageCode(String? code) {
    if (code == null) return defaultLocale;
    final normalized = code.toLowerCase().replaceAll('-', '_');
    for (final locale in supportedLocales) {
      final lang = locale.languageCode.toLowerCase();
      final full = '${lang}_${locale.countryCode?.toLowerCase()}';
      if (lang == normalized || full == normalized) {
        return locale;
      }
    }
    return defaultLocale;
  }
}

/// Alias for [ExpressiveLanguages].
typedef ExpressiveLocales = ExpressiveLanguages;
