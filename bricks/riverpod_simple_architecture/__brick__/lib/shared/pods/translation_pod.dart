import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:{{project_name.snakeCase()}}/i18n/strings.g.dart';

/// The active locale is app-wide and persists across route changes.
final translationsPod = NotifierProvider<TranslationsController, Translations>(
  TranslationsController.new,
  name: 'translationsProvider',
);

class TranslationsController extends Notifier<Translations> {
  @override
  Translations build() => throw StateError('Missing startup translations');

  void setTranslations(Translations value) => state = value;
}
