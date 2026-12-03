import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roast_n_rizz/config/ad_config.dart';
import 'package:roast_n_rizz/config/app_config.dart';
import 'package:roast_n_rizz/controllers/home_controller.dart';

void main() {
  setUp(() {
    dotenv.loadFromString(
      envString: '''
APP_ENV=prod
CLOUDFLARE_WORKER_URL_PROD=https://roast-rizz-api.rusobrg.workers.dev
''',
      isOptional: true,
    );
  });

  group('AdMob SSV and Controller Tests', () {
    test('Uses Google test rewarded ad unit ID outside release mode', () {
      expect(
        AdConfig.rewardedAdUnitId,
        equals('ca-app-pub-3940256099942544/5224354917'),
      );
    });

    test('SSV callback URL matches deployed worker path', () {
      expect(
        '${AppConfig.workerUrl}/ssv',
        equals('https://roast-rizz-api.rusobrg.workers.dev/ssv'),
      );
    });

    test('HomeController initializes language correctly from locale', () {
      final ptBrController = HomeController();
      ptBrController.initDefaultLanguage(const ui.Locale('pt', 'BR'));
      expect(ptBrController.selectedLanguageCode, isNull);
      expect(ptBrController.defaultCelebrity, equals('Faustão'));
      expect(
        ptBrController.languageForPersona('Unknown Person'),
        equals('pt-BR'),
      );

      final ptPtController = HomeController();
      ptPtController.initDefaultLanguage(const ui.Locale('pt', 'PT'));
      expect(ptPtController.selectedLanguageCode, isNull);
      expect(ptPtController.defaultCelebrity, equals('José Mourinho'));
      expect(
        ptPtController.languageForPersona('Unknown Person'),
        equals('pt-PT'),
      );

      final fallbackController = HomeController();
      fallbackController.initDefaultLanguage(const ui.Locale('sv'));
      expect(fallbackController.selectedLanguageCode, isNull);
      expect(fallbackController.defaultCelebrity, equals('Gordon Ramsay'));
      expect(
        fallbackController.languageForPersona('Unknown Person'),
        equals('en'),
      );
    });

    test('HomeController resolves persona language when auto-detected', () {
      final controller = HomeController();

      expect(controller.languageForPersona('José Mourinho'), equals('pt-PT'));
      expect(
        controller.languageForPersona('  josé mourinho  '),
        equals('pt-PT'),
      );
      expect(controller.languageForPersona('Unknown Person'), equals('en'));

      controller.setLanguage('fr');
      expect(controller.languageForPersona('José Mourinho'), equals('fr'));
    });

    test(
      'HomeController rejects submitPhoto with 403 when credits are 0',
      () async {
        final controller = HomeController()..credits = 0;

        final response = await controller.submitPhoto(
          imageBytes: Uint8List.fromList([1, 2, 3]),
          persona: 'Gordon Ramsay',
          languageCode: 'en',
        );

        expect(response.succeeded, isFalse);
        expect(response.statusCode, equals(403));
      },
    );
  });
}
