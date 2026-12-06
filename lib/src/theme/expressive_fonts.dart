/// Collection and utilities for bundled typography families in
/// `expressive_wear_os`.
abstract final class ExpressiveFonts {
  /// Package name used by Flutter to resolve bundled font assets.
  static const String packageName = 'expressive_wear_os';

  /// Google Sans Flex font family.
  static const String googleSansFlex = 'packages/$packageName/GoogleSansFlex';

  /// Merriweather font family.
  static const String merriweather = 'packages/$packageName/Merriweather';

  /// Montserrat font family.
  static const String montserrat = 'packages/$packageName/Montserrat';

  /// Nunito font family.
  static const String nunito = 'packages/$packageName/Nunito';

  /// Open Sans font family.
  static const String openSans = 'packages/$packageName/OpenSans';

  /// Orbitron font family.
  static const String orbitron = 'packages/$packageName/Orbitron';

  /// Playfair Display font family.
  static const String playfairDisplay = 'packages/$packageName/PlayfairDisplay';

  /// Roboto font family.
  static const String roboto = 'packages/$packageName/Roboto';

  /// Source Code Pro font family.
  static const String sourceCodePro = 'packages/$packageName/SourceCodePro';

  /// Default base font family.
  static const String defaultFont = googleSansFlex;

  /// Map of human-readable font names to Flutter font family identifiers.
  static const Map<String, String> availableFonts = <String, String>{
    'Google Sans Flex': googleSansFlex,
    'Merriweather': merriweather,
    'Montserrat': montserrat,
    'Nunito': nunito,
    'Open Sans': openSans,
    'Orbitron': orbitron,
    'Playfair Display': playfairDisplay,
    'Roboto': roboto,
    'Source Code Pro': sourceCodePro,
  };
}
