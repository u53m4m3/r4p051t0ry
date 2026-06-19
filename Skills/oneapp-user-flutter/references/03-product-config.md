# Feature Design Based on ProductConfig

## Concept

`ProductConfig` is an immutable class injected via Provider. Features check it at runtime to decide which UI elements to show. No hardcoding of product-specific logic in feature pages.

**File:** `lib/one_subapp/config/product_config.dart`

```dart
@immutable
final class ProductConfig {
  const ProductConfig({
    this.type = ProductType.unknown,
    this.firmwareTypes = const [],
    this.hasRoof = false,
    this.massage = const MassageFeatureGroup.notSupported(),
    this.massageSettings = const MassageSettingGroup.notSupported(),
    this.moodLight = const MoodLightFeatureGroup.notSupported(),
    this.ambient = const AmbientFeatureGroup.notSupported(),
    this.tutorial = const TutorialFeatureGroup.notSupported(),
    this.diagnostic = const DiagnosticFeatureGroup.notSupported(),
    this.uiAssetConfig = const UiAssetConfig.notSupported(),
    this.supportConfig = const SupportConfig.notSupported(),
    // ... more feature groups
  });
}
```

---

## Checking Feature Support

### In ViewModels

```dart
class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel({required ProductConfig config}) : _config = config;
  final ProductConfig _config;

  bool get isManualMassageSupported => _config.massage.manual.isSupported;
  bool get isMoodLightSupported => _config.moodLight.builtIn.enabled;
  bool get isAiRecommenderEnabled => _config.isAiProgramRecommenderEnabled;
  bool get isChairAdjustmentSupport => _config.isChairAdjustmentSupport;
}
```

### In Widgets

```dart
// Via Provider (in widget build)
final config = context.read<ProductConfig>();
if (config.massage.manual.isSupported) { ... }

// Via extension (preferred shorthand)
if (context.productConfig.massage.auto.isSupported) { ... }
```

---

## Key Feature Groups

| Group | Accessor | Purpose |
|-------|----------|---------|
| `MassageFeatureGroup` | `config.massage` | Auto, manual, download, customized, tension, specialty, fullBody |
| `MassageSettingGroup` | `config.massageSettings` | Individual settings (shoulder airbag, lumbar, etc.) |
| `MoodLightFeatureGroup` | `config.moodLight` | Built-in / external mood light variants |
| `AmbientFeatureGroup` | `config.ambient` | Music, aroma/scent |
| `TutorialFeatureGroup` | `config.tutorial` | Which tutorials to show |
| `DiagnosticFeatureGroup` | `config.diagnostic` | Diagnostic screens available |
| `DashboardUIFeatureGroup` | `config.dashboard` | UI tiles on dashboard |
| `UiAssetConfig` | `config.uiAssetConfig` | Per-product asset paths (chair images, speaker banner, etc.) |
| `ChairAdjustmentConfig` | `config.chairAdjustment` | Chair position controls (roof, tilt, etc.) |
| `SupportConfig` | `config.supportConfig` | Support/help features |

Each group has a `const .notSupported()` constructor as the safe default.

### Feature Group Internals (Example: MassageFeatureGroup)

**File:** `lib/one_subapp/config/massage_feature_group.dart`

```dart
@immutable
final class MassageFeatureGroup {
  final MassageConfig auto;
  final MassageConfig manual;
  final MassageConfig tension;
  final MassageConfig download;
  final MassageConfig customized;
  final MassageConfig specialty;
  final MassageConfig fullBody;
  // ...
}
```

Each `MassageConfig` has `isSupported` and product-specific data.

---

## Product Variants via copyWith()

Products share a base config and use `copyWith()` for variants:

```dart
final _uDream2CommonConfig = ProductConfig(
  massage: MassageFeatureGroup(
    auto: MassageConfig.supported(...),
    manual: MassageConfig.supported(...),
    // ...
  ),
  // ... shared settings
);

final uDream2Config = _uDream2CommonConfig.copyWith(
  type: ProductType.uDream2,
  hasRoof: true,
  chairAdjustment: ChairAdjustmentConfig.fullySupported(),
);

final uDream2sConfig = _uDream2CommonConfig.copyWith(
  type: ProductType.uDream2s,
  hasRoof: false,
  chairAdjustment: ChairAdjustmentConfig.chairOnly(),
);
```

**Registry:** `lib/one_subapp/config/sub_app_configs.dart`

---

## Creating a New Feature Config

When a feature needs to be configurable per product:

```dart
@immutable
class MyFeatureConfig {
  const MyFeatureConfig({this.isSupported = false, this.maxItems = 10});
  const MyFeatureConfig.notSupported() : this();
  const MyFeatureConfig.supported({int maxItems = 10})
      : this(isSupported: true, maxItems: maxItems);

  final bool isSupported;
  final int maxItems;

  MyFeatureConfig copyWith({bool? isSupported, int? maxItems}) => MyFeatureConfig(
    isSupported: isSupported ?? this.isSupported,
    maxItems: maxItems ?? this.maxItems,
  );
}
```

Then add it to `ProductConfig`:
1. Add field with `const MyFeatureConfig.notSupported()` default
2. Add to `copyWith()`
3. Wire into product configs in `sub_app_configs.dart`

---

## Concrete Example: Feature Gating in Dashboard

**File:** `lib/one_subapp/features/dashboard/bottom_shortcuts/dashboard_bottom_shortcut_viewmodel.dart`

```dart
class DashboardBottomShortcutViewModel extends ViewModel {
  bool get isManualMassageSupported => _config.massage.manual.isSupported;
  bool get isAutoMassageSupported => _config.massage.fullBody.isSupported;
  bool get isMoodLightConfigSupported => _config.moodLight.builtIn.enabled;
  bool get isMusicConfigSupported => _config.ambient.music.enabled;
}

// In the UI layer:
if (viewModel.isManualMassageSupported) {
  ManualMassageButton(onTap: () => startManualMassage());
}
```

---

## Conventions

- Never hardcode feature availability in UI — always query `ProductConfig`
- Pass `ProductConfig` via constructor injection into ViewModels
- Use `const MyFeatureConfig.notSupported()` as the safe default
- Use `copyWith()` for product variants that share a base config
- Feature gating checks belong in ViewModels, not directly in widget build methods
