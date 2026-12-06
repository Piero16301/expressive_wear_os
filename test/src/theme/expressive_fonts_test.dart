import 'package:expressive_wear_os/src/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpressiveFonts', () {
    test('constants have correct package prefix and family names', () {
      expect(ExpressiveFonts.packageName, 'expressive_wear_os');
      expect(
        ExpressiveFonts.googleSansFlex,
        'packages/expressive_wear_os/GoogleSansFlex',
      );
      expect(
        ExpressiveFonts.merriweather,
        'packages/expressive_wear_os/Merriweather',
      );
      expect(
        ExpressiveFonts.montserrat,
        'packages/expressive_wear_os/Montserrat',
      );
      expect(ExpressiveFonts.nunito, 'packages/expressive_wear_os/Nunito');
      expect(ExpressiveFonts.openSans, 'packages/expressive_wear_os/OpenSans');
      expect(ExpressiveFonts.orbitron, 'packages/expressive_wear_os/Orbitron');
      expect(
        ExpressiveFonts.playfairDisplay,
        'packages/expressive_wear_os/PlayfairDisplay',
      );
      expect(ExpressiveFonts.roboto, 'packages/expressive_wear_os/Roboto');
      expect(
        ExpressiveFonts.sourceCodePro,
        'packages/expressive_wear_os/SourceCodePro',
      );
      expect(ExpressiveFonts.defaultFont, ExpressiveFonts.googleSansFlex);
    });

    test('availableFonts contains all 9 fonts with correct families', () {
      const fonts = ExpressiveFonts.availableFonts;
      expect(fonts.length, 9);
      expect(fonts['Google Sans Flex'], ExpressiveFonts.googleSansFlex);
      expect(fonts['Merriweather'], ExpressiveFonts.merriweather);
      expect(fonts['Montserrat'], ExpressiveFonts.montserrat);
      expect(fonts['Nunito'], ExpressiveFonts.nunito);
      expect(fonts['Open Sans'], ExpressiveFonts.openSans);
      expect(fonts['Orbitron'], ExpressiveFonts.orbitron);
      expect(fonts['Playfair Display'], ExpressiveFonts.playfairDisplay);
      expect(fonts['Roboto'], ExpressiveFonts.roboto);
      expect(fonts['Source Code Pro'], ExpressiveFonts.sourceCodePro);
    });
  });
}
