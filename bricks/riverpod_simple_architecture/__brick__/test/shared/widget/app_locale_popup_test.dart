import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:{{project_name.snakeCase()}}/core/local_storage/app_storage_pod.dart';
import 'package:{{project_name.snakeCase()}}/i18n/strings.g.dart';
import 'package:{{project_name.snakeCase()}}/shared/pods/internet_checker_pod.dart';
import 'package:{{project_name.snakeCase()}}/shared/pods/persisted_state_contract.dart';
import 'package:{{project_name.snakeCase()}}/shared/widget/app_locale_popup.dart';
import 'package:{{project_name.snakeCase()}}/shared/pods/translation_pod.dart';
import 'package:spot/spot.dart';

import '../../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('App Locale Popup Test', () {
    late Box appBox;
    setUp(() async {
      appBox = await Hive.openBox('appLocaleBox', bytes: Uint8List(0));
    });
    tearDown(() {
      appBox.clear();
    });

    ProviderContainer buildContainer() => ProviderContainer(
          overrides: [
            enableInternetCheckerPod.overrideWith((ref) => false),
            appBoxProvider.overrideWithValue(appBox),
            translationsPod.overrideWithBuild((ref, notifier) => AppLocale.en.buildSync()),
          ],
        );

    testWidgets(
        'renders Applocalepopup within default English should be selected ',
        (tester) async {
      final container = buildContainer();

      await tester.pumpApp(
        child: const Scaffold(
          body: AppLocalePopUp(),
        ),
        container: container,
      );
      expect(find.byType(AppLocalePopUp), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.text("English"));
        await tester.pump();
      });

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(
        find.widgetWithText(
          SelectedLocaleItem,
          'English',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    });

    testWidgets(
        'selecting another locale updates translations and persists the choice',
        (tester) async {
      if (AppLocale.values.length < 2) {
        // Single-language app: nothing to switch to.
        return;
      }
      tester.view.physicalSize = const Size(1125, 1800);
      addTearDown(tester.view.resetPhysicalSize);
      final container = buildContainer();
      final other = AppLocale.values
          .firstWhere((locale) => locale != AppLocale.en);

      await tester.pumpApp(
        child: const Scaffold(
          body: AppLocalePopUp(),
        ),
        container: container,
      );
      await tester.pumpAndSettle();
      spot<AppLocalePopUp>().existsAtLeastOnce();
      await act.tap(spotIcon(Icons.arrow_drop_down));
      await tester.pumpAndSettle();

      final otherItem = find.byKey(ValueKey('unselected ${other.languageCode}'));
      expect(otherItem, findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(otherItem, warnIfMissed: false);
        await tester.pumpAndSettle();
      });

      expect(
        container.read(translationsPod).$meta.locale.languageCode,
        other.languageCode,
      );
      expect(
        container
            .read(persistedStateStoreProvider)
            .read(PersistedStateKeys.language),
        other.languageCode,
      );
    });
  });
}
