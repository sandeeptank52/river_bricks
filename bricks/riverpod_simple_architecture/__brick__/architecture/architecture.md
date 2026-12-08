# Building a feature

Place each feature under `lib/features/<name>/`. The generator creates `view/`, `controller/` and an optional `data/` directory. Mirror the feature under `test/features/`. The settings page and theme controller are working examples in every generated app.

| Responsibility | Where it belongs |
| --- | --- |
| Focus, animation, an expanded panel or an unsaved field on one route | The widget |
| Rendering data and reacting to a user action | The feature view |
| State shared across screens or initialized from a repository | A Riverpod provider or feature controller |
| Reading or writing an API, database or device store | The repository in the feature’s data directory |
| Dependencies used by several features | The appropriate shared or core module |

## Choose the smallest provider that owns the state

Use a plain `Provider` for dependency injection or a synchronous derived value. Use a `FutureProvider` or `StreamProvider` for a read-only query. Use `NotifierProvider` for state with synchronous initialization and named actions. Use `AsyncNotifierProvider` when initialization itself is asynchronous and the feature also exposes actions. Riverpod code generation is optional. The starter declares its providers directly in Dart.

For example, a library page can combine a shared search query with a repository lookup:

```dart
final libraryQueryProvider =
    NotifierProvider.autoDispose<LibraryQuery, String>(LibraryQuery.new);

class LibraryQuery extends Notifier<String> {
  @override
  String build() => '';

  void search(String query) => state = query.trim();
}

final libraryResultsProvider = FutureProvider.autoDispose((ref) {
  final query = ref.watch(libraryQueryProvider);
  return ref.watch(libraryRepositoryProvider).search(query);
});
```

Here `libraryRepositoryProvider` is the feature’s own repository provider. In the view, watch `libraryResultsProvider` to render loading, data or error through `AsyncValue`. Call `ref.read(libraryQueryProvider.notifier).search(value)` from the input callback. For backend searches that run while typing, add debounce and cancel an obsolete request in the repository or provider using the shipped cancellation helpers.

## Lifetimes and side effects

- Keep app-wide state such as the active locale or theme alive across routes. Use automatic disposal for a screen query, especially when a parameter can take many values.
- For account-specific providers, watch the generated user session scope so signing out invalidates the previous account’s state.
- Keep retryable provider builds limited to reads. Start purchases, recording uploads and account mutations from explicit user actions. Use the backend’s idempotency contract for writes that can be retried.
- Put navigation and dialogs in the view. Use `ref.listen` when the UI must react to a controller transition.
- Keep data that must survive process death in the relevant repository. The starter includes encrypted Hive storage and secure key storage. Choose the database and sync strategy per app.

## Tests and code generation

Test controllers with an isolated `ProviderContainer.test()` and override the repository. Keep a subscription open while exercising an auto-dispose provider. For locale tests, override the initial state with `translationsPod.overrideWithBuild` so the real notifier continues to handle changes.

The post-generation hook runs `dart run slang` for the selected languages, followed by `dart run build_runner build` for typed routes. Re-run the relevant generator after changing translations or route pages. Run `flutter analyze` and `flutter test` before shipping a generated app.

[Flutter architecture recommendations](https://docs.flutter.dev/app-architecture/recommendations) · [Riverpod migration guidance](https://riverpod.dev/docs/migration/from_state_notifier)
