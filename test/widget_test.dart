import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roast_n_rizz/config/app_config.dart';
import 'package:roast_n_rizz/l10n/app_localizations.dart';
import 'package:roast_n_rizz/main.dart';
import 'package:roast_n_rizz/pages/resultPage/result_page_widget.dart';

void main() {
  test('Loads the worker URL from environment config', () async {
    await dotenv.load(fileName: '.env', isOptional: true);

    expect(AppConfig.workerUrl, isNotEmpty);
    expect(AppConfig.workerUrl, contains('http'));
  });

  testWidgets('Home page renders the mode and photo controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RoastNRizzApp());
    // Home page uses a looping shimmer animation on the logo, so pump fixed frames.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('RoastNRizz'), findsOneWidget);
    expect(find.text('Make your mark.'), findsOneWidget);
    expect(find.text('Rizz'), findsOneWidget);
    expect(find.text('Roast'), findsOneWidget);
    expect(find.text('Choose a photo'), findsOneWidget);
    expect(find.text('Roast me down'), findsOneWidget);
    expect(find.text('Auto (From Persona)'), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) => widget is OutlinedButton),
      findsOneWidget,
    );
  });

  testWidgets('Switching between Roast and Rizz updates action CTA', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RoastNRizzApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Roast me down'), findsOneWidget);

    await tester.tap(find.text('Rizz'));
    await tester.pump();

    expect(find.text('Rizz me up'), findsOneWidget);
  });

  testWidgets('Privacy Policy button opens and closes dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RoastNRizzApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.ensureVisible(find.text('Privacy Policy'));
    await tester.tap(find.text('Privacy Policy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text(AppConfig.privacyPolicyUrl), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Result page renders mode, persona, and response text', (
    WidgetTester tester,
  ) async {
    // Minimal 1x1 transparent PNG so Image.memory decodes cleanly in widget tests.
    final transparentPng = Uint8List.fromList(const <int>[
      0x89,
      0x50,
      0x4E,
      0x47,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      0x00,
      0x00,
      0x00,
      0x0D,
      0x49,
      0x48,
      0x44,
      0x52,
      0x00,
      0x00,
      0x00,
      0x01,
      0x00,
      0x00,
      0x00,
      0x01,
      0x08,
      0x06,
      0x00,
      0x00,
      0x00,
      0x1F,
      0x15,
      0xC4,
      0x89,
      0x00,
      0x00,
      0x00,
      0x0A,
      0x49,
      0x44,
      0x41,
      0x54,
      0x78,
      0x9C,
      0x63,
      0x00,
      0x01,
      0x00,
      0x00,
      0x05,
      0x00,
      0x01,
      0x0D,
      0x0A,
      0x2D,
      0xB4,
      0x00,
      0x00,
      0x00,
      0x00,
      0x49,
      0x45,
      0x4E,
      0x44,
      0xAE,
      0x42,
      0x60,
      0x82,
    ]);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ResultPageWidget(
          imageBytes: transparentPng,
          responseText: 'Bold outfit choice for someone ignoring mirrors.',
          persona: 'Gordon Ramsay',
          isRizz: false,
          modeName: 'Roast',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('RoastNRizz'), findsOneWidget);
    expect(find.text('Roast: Gordon Ramsay'), findsOneWidget);
    expect(
      find.text('Bold outfit choice for someone ignoring mirrors.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.text('Bold outfit choice for someone ignoring mirrors.'),
          )
          .maxLines,
      isNull,
    );
    expect(find.byTooltip('Close result'), findsOneWidget);
    expect(find.byTooltip('Share result'), findsOneWidget);
  });
}
