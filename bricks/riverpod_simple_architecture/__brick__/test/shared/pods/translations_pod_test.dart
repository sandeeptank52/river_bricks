import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:{{project_name.snakeCase()}}/i18n/strings.g.dart';
import 'package:{{project_name.snakeCase()}}/shared/pods/translation_pod.dart';

void main() {
  test('startup translations can be changed by the active notifier', () async {
    final initial = AppLocale.en.buildSync();
    final next = await AppLocale.values.last.build();
    final container = ProviderContainer.test(overrides: [
      translationsPod.overrideWithBuild((ref, notifier) => initial),
    ]);
    expect(container.read(translationsPod), same(initial));
    container.read(translationsPod.notifier).setTranslations(next);
    expect(container.read(translationsPod), same(next));
  });

  test('translationsPod requires translations at startup', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Riverpod 3 wraps build-time errors in a ProviderException; match on the
    // underlying message rather than the wrapper type.
    expect(
      () => container.read(translationsPod),
      throwsA(
        predicate((e) => e.toString().contains('Missing startup translations')),
      ),
    );
  });
}
