# Testing & Git Conventions

## Git Commit Format

Conventional commits:
```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

**Types:** feat, fix, docs, style, refactor, perf, test, chore, ci, build
**Scopes:** auth, bluetooth, ui, subapp, store, profile, devices, notifications, analytics, l10n, config, services, models, routes, assets, gradle, ios, deps
- Nested scopes allowed: `subapp/ulove3`, `subapp/udiva`, etc.

**Rules:**
1. Use imperative mood ("add" not "added")
2. Capitalize first letter of subject
3. No period at end of subject line
4. Include body for complex changes
5. Reference issues in footer when applicable

**Good examples:**
```
feat(auth): Add biometric authentication support
fix(bluetooth): Resolve connection timeout for Galaxy devices
refactor(services): Extract API client to separate module
perf(store): Optimize product loading with lazy pagination
test(devices): Add unit tests for device pairing flow
feat(subapp/ulove3): Add new workout tracking feature
fix(l10n): Correct Spanish translation for error messages
```

**Bad examples (never do this):**
```
update stuff
fixed bug
WIP
Update file.dart
```

## Pre-Commit Checklist

- [ ] File placed in correct feature directory (`lib/src/` preferred)
- [ ] Using `package:` imports only (no relative imports)
- [ ] Dependencies alphabetized in pubspec.yaml
- [ ] Public APIs documented with `///` doc comments
- [ ] Errors handled and logged appropriately
- [ ] No logic in UI widgets (logic in ViewModels/repositories)
- [ ] No generated files edited manually
- [ ] Controllers/streams disposed properly
- [ ] Used `OsimSize` for spacing/sizing (no magic numbers)
- [ ] Code generation run for Freezed/json_serializable changes

---

## Testing

### Test Structure

Tests mirror the lib structure:
- `test/ui/` — Widget tests
- `test/subapp/` — SubApp tests (viewmodels, repositories)
- `test/one_subapp/` — One SubApp tests
- `test/services/` — Service layer tests
- `test/model/` — Model/entity tests
- `test/src/` — Modern architecture tests
- `integration_test/` — Patrol-based integration tests

### Test Utilities

- **Mock framework:** `mocktail` (recommended by Flutter team)
- **Test helpers:** `test/mock_helper.dart` — `MockCallback`, `pumpDummyPage()`, `getLocalization()`
- **Widget test helpers:** `test/ui/widgets/widget_test_helper.dart` — `prepareAndPumpWidget()`, `richTextWithTextSpan()`
- **Fakes:** `testing/fakes/` — Mock implementations

### Testing Best Practices

- Write unit tests for every service, repository, and ViewModel class
- Write widget tests for views; testing routing and dependency injection are particularly important
- Test architectural components separately and together
- Make fakes for testing — write code with well-defined inputs and outputs that takes advantage of fakes

### Test Pattern

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMyRepository extends Mock implements MyRepository {}

void main() {
  late MockMyRepository mockRepo;
  late MyFeatureViewModel sut;

  setUp(() {
    mockRepo = MockMyRepository();
    sut = MyFeatureViewModel(repo: mockRepo);
  });

  group('loadData', () {
    test('should set isLoading to true then false', () async {
      when(() => mockRepo.getData()).thenAnswer((_) async => []);

      final future = sut.loadData();
      expect(sut.isLoading, isTrue);

      await future;
      expect(sut.isLoading, isFalse);
      verify(() => mockRepo.getData()).called(1);
    });
  });
}
```
