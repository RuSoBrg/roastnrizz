import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:roast_n_rizz/l10n/app_localizations.dart';

void main() {
  test(
    'every supported locale has localized automatic language and privacy text',
    () {
      const englishLocalizations = AppLocalizations(ui.Locale('en'));
      for (final locale in AppLocalizations.supportedLocales) {
        final localizations = AppLocalizations(locale);

        expect(localizations.autoFromPersona, isNotEmpty, reason: '$locale');
        expect(localizations.privacyPolicyBody, isNotEmpty, reason: '$locale');
        if (locale.languageCode != 'en') {
          expect(
            localizations.privacyPolicyBody,
            isNot(englishLocalizations.privacyPolicyBody),
            reason: '$locale should not fall back to English',
          );
        }
      }
    },
  );
}
