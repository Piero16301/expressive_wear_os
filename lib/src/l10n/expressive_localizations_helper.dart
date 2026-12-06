import 'package:expressive_wear_os/src/l10n/generated/expressive_localizations.dart';
import 'package:expressive_wear_os/src/theme/expressive_languages.dart';
import 'package:material_ui/material_ui.dart';

/// Resolves [ExpressiveLocalizations] from [context], falling back to a direct
/// lookup for the ambient locale (or [ExpressiveLanguages.defaultLocale]) when
/// `ExpressiveLocalizations.delegate` is not registered on the host app.
ExpressiveLocalizations resolveExpressiveLocalizations(BuildContext context) {
  final existing = ExpressiveLocalizations.of(context);
  if (existing != null) return existing;
  final locale =
      Localizations.maybeLocaleOf(context) ?? ExpressiveLanguages.defaultLocale;
  final isSupported = ExpressiveLanguages.supportedLocales.any(
    (supported) => supported.languageCode == locale.languageCode,
  );
  return lookupExpressiveLocalizations(
    isSupported ? locale : ExpressiveLanguages.defaultLocale,
  );
}
