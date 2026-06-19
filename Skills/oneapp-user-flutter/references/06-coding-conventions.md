# Coding Conventions & Implementation Patterns

## Naming

- Files: `snake_case.dart` (e.g., `user_profile_view.dart`)
- Classes/extensions: `PascalCase` (e.g., `UserProfileViewModel`)
- Variables/methods: `camelCase`
- Constants: `camelCase` for compile-time constants
- Private members: prefix with `_`
- Packages, directories, source files: `lowercase_with_underscores`
- Import prefixes: `lowercase_with_underscores`
- Capitalize acronyms and abbreviations longer than two letters like words (e.g., `HttpRequest`, not `HTTPRequest`)
- DO NOT use prefix letters (no Hungarian notation)
- DO NOT use a leading underscore for identifiers that aren't private
- DO NOT explicitly name libraries

## Code Style Rules

- Single quotes for strings (except when string contains single quotes)
- Always declare return types explicitly
- Use `Future<void>` instead of `void` for async functions
- Use `package:` imports exclusively (never relative imports)
- Alphabetize dependencies in pubspec.yaml
- Use `///` doc comments for public APIs
- Log using `logger` package, never `print()`
- Use `unawaited()` explicitly for fire-and-forget futures
- Never throw inside `finally` blocks
- Prefer named constructors over static methods for object creation
- Format code using `dart format`
- Prefer lines 80 characters or fewer
- Use curly braces for all flow control statements
- Prefer wildcards (`_`) for unused callback parameters
- Use `;` instead of `{}` for empty constructor bodies
- DO NOT use `new` or redundant `const`

## Import Ordering

- Place `dart:` imports before other imports
- Place `package:` imports before relative imports
- Specify exports in a separate section after all imports
- Sort sections alphabetically

## Documentation Rules

- Use `///` doc comments to document members and types (not `/** */`)
- Format comments like sentences
- DO NOT use block comments for documentation
- Start doc comments with a single-sentence summary
- Separate the first sentence of a doc comment into its own paragraph
- Prefer starting function/method comments with third-person verbs for side effects
- Start boolean property comments with "Whether"
- Use square brackets in doc comments to refer to in-scope identifiers (e.g., `[MyClass]`)
- Use prose to explain parameters, return values, and exceptions
- Put doc comments before metadata annotations

## Linter Rules (analysis_options.yaml)

Enforced beyond standard flutter_lints:
- `always_declare_return_types`
- `always_use_package_imports`
- `avoid_void_async`
- `flutter_style_todos`
- `prefer_single_quotes`
- `sort_pub_dependencies`
- `use_colored_box`
- `use_decorated_box`
- `use_enums`
- `noop_primitive_operations`
- Excludes: `*.g.dart`, `*.freezed.dart`, `build/**`

---

## Dart & Flutter Best Practices (Effective Dart)

### Null Handling

- DO NOT explicitly initialize variables to `null`
- DO NOT use an explicit default value of `null`
- DO NOT use `true` or `false` in equality operations (use `if (flag)` not `if (flag == true)`)
- AVOID `late` variables if you need to check whether they are initialized
- CONSIDER type promotion or null-check patterns for using nullable types

### Strings

- Use adjacent strings to concatenate string literals (not `+`)
- Prefer interpolation to compose strings and values
- Avoid curly braces in interpolation when not needed (`$variable` not `${variable}`)

### Collections

- Use collection literals when possible (`[]`, `{}`, `<String, int>{}`)
- DO NOT use `.length` to see if a collection is empty (use `.isEmpty`)
- AVOID using `Iterable.forEach()` with a function literal (use `for-in`)
- DO NOT use `List.from()` unless you intend to change the type of the result
- Use `whereType<T>()` to filter a collection by type
- AVOID using `cast()`

### Functions & Variables

- Use a function declaration to bind a function to a name
- DO NOT create a lambda when a tear-off will do
- Follow a consistent rule for `var` and `final` on local variables
- Avoid storing what you can calculate

### Members

- DO NOT wrap a field in a getter and setter unnecessarily
- Prefer using a `final` field to make a read-only property
- Consider using `=>` for simple members
- DO NOT use `this.` except to redirect to a named constructor or to avoid shadowing
- Initialize fields at their declaration when possible

### Constructors

- Use initializing formals when possible
- DO NOT use `late` when a constructor initializer list will do
- Use `;` instead of `{}` for empty constructor bodies
- CONSIDER making your constructor `const` if the class supports it

### Error Handling

- AVOID catches without `on` clauses
- DO NOT discard errors from catches without `on` clauses
- Throw objects that implement `Error` only for programmatic errors
- DO NOT explicitly catch `Error` or types that implement it
- Use `rethrow` to rethrow a caught exception
- Propagate cancellations properly
- Never throw inside `finally` blocks

### Asynchrony

- Prefer async/await over using raw futures
- DO NOT use `async` when it has no useful effect
- Consider using higher-order methods to transform a stream
- Avoid using `Completer` directly
- Use `Future<void>` as the return type of async members that do not produce values
- AVOID using `FutureOr<T>` as a return type

### Design

- Use terms consistently throughout the codebase
- Avoid abbreviations (unless obvious)
- Put the most descriptive noun last in names
- Prefer an imperative verb phrase for methods with side effects
- AVOID starting a method name with `get`
- Prefer `to...()` for copying object state, `as...()` for different representation
- DO NOT describe the parameters in the function's or method's name
- Avoid positional boolean parameters (use named parameters instead)
- Use inclusive start and exclusive end parameters to accept a range
- Override `hashCode` if you override `==`
- Avoid defining custom equality for mutable classes

### Classes & Mixins

- Avoid defining a one-member abstract class when a simple function will do
- Avoid defining a class that contains only static members
- Use class modifiers to control if your class can be extended or used as interface
- Prefer defining a pure `mixin` or pure `class` to a `mixin class`
- Prefer making fields and top-level variables `final`
- Avoid public `late final` fields without initializers
- Avoid returning nullable `Future`, `Stream`, and collection types
- Avoid returning `this` from methods just to enable a fluent interface

### Flutter Architecture (Strongly Recommended)

- **Separation of concerns:** Separate app into UI layer and data layer, further separate logic into classes by responsibility
- **Repository pattern:** Create Repository classes and Service classes to isolate data access logic
- **MVVM:** Use ViewModels and Views in the UI layer
- **Unidirectional data flow:** Data flows from data layer to UI; interactions flow from UI to data layer
- **Immutable data models:** Use freezed or built_value to generate immutable models
- **Abstract repository classes:** Create abstract repository classes for different environments (development, staging)
- **Dependency injection:** Use `provider` package; prevents globally accessible objects
- **No logic in widgets:** Logic belongs in ViewModels; views remain "dumb"
- **Domain layer (conditional):** Only for apps with exceeding complex logic that crowds ViewModels; in most apps use-cases add unnecessary overhead

---

## Key Implementation Patterns

### When creating a new ViewModel:
```dart
class MyFeatureViewModel extends ChangeNotifier {
  MyFeatureViewModel({required this.repo});
  final MyRepository repo;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    try {
      // ... load data
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

### When creating a new page with ViewModel:
```dart
class MyFeaturePage extends StatelessWidget {
  const MyFeaturePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyFeatureViewModel(
        repo: context.read<MyRepository>(),
      ),
      child: const _MyFeatureView(),
    );
  }
}

class _MyFeatureView extends StatelessWidget {
  const _MyFeatureView();

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<MyFeatureViewModel, bool>(
      (vm) => vm.isLoading,
    );
    // ...
  }
}
```

### When adding a feature config:
```dart
@immutable
class MyFeatureConfig {
  const MyFeatureConfig({
    this.isSupported = false,
    this.maxItems = 10,
  });

  const MyFeatureConfig.notSupported() : this();
  const MyFeatureConfig.supported({int maxItems = 10})
      : this(isSupported: true, maxItems: maxItems);

  final bool isSupported;
  final int maxItems;

  MyFeatureConfig copyWith({bool? isSupported, int? maxItems}) {
    return MyFeatureConfig(
      isSupported: isSupported ?? this.isSupported,
      maxItems: maxItems ?? this.maxItems,
    );
  }
}
```
