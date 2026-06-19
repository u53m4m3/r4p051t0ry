---
name: oneapp-user-flutter
description: |
  OSIM OneApp Flutter project assistant. Activated when working within /Users/home/Documents/Dev/flutter_dev/oneapp/projects/oneapp_user
  or when the user mentions: oneapp, one_subapp, OSIM app, massage chair app, subapp, device feature, product config,
  udream, ulove, udiva, ugalaxy, unano, udivinev3, BLE device, massage program, firmware OTA, or any OSIM product work.
  This skill provides deep context about the project architecture, patterns, conventions, and how to correctly
  implement features — especially within the one_subapp module where new product features are built.
---

# OSIM OneApp User - Flutter Project Skill

This skill provides comprehensive project knowledge for the OSIM OneApp Flutter application. It covers architecture, patterns, conventions, and implementation guidance — with emphasis on the `one_subapp` module where new product features are developed.

## Project Overview

**What it is:** A large-scale Flutter health & wellness mobile app for OSIM massage chair products. It connects to physical devices via Bluetooth Low Energy (BLE), controls massage programs, tracks health metrics (PPG, RPPG), manages firmware updates (OTA), and provides a personalized user experience across multiple product types.

**Project root:** `/Users/home/Documents/Dev/flutter_dev/oneapp/projects/oneapp_user`
**Dart SDK:** ^3.8.1 (null safety enabled)
**Flutter version:** 3.32.8+ stable (managed via FVM, `.fvmrc`)
**Package name:** `one_app`
**Material Design:** Material 2 (`useMaterial3: false`)

## Architecture

### Pattern: MVVM + Provider

The app uses **MVVM (Model-View-ViewModel)** with **Provider** for state management and **GetIt** for service-level dependency injection.

**Layer separation in `lib/src/` (preferred for new code):**
- `ui/` — Widgets, screens (presentation only)
- `domain/` — Business logic, use cases, models
- `data/` — Repositories, data sources
- `ble/` — BLE device communication
- `common/` — Shared utilities, dependencies

**Legacy locations still in active use:**
- `lib/ui/` — Legacy UI components
- `lib/viewmodels/` — Legacy ViewModels
- `lib/repository/` — Legacy repositories
- `lib/model/` — Legacy data models

### Two-Tier Dependency Injection

1. **GetIt (services)** — Infrastructure singletons. Registered in `lib/services/services.dart`. Accessed via `services<T>()` helper.
2. **Provider (widget tree)** — UI-layer dependencies. Configured in `lib/src/common/dependencies/global_dependencies.dart` and `session_dependencies.dart`.

### Key Architectural Files

| Purpose | Location |
|---------|----------|
| App entry point | `lib/main.dart` |
| Service locator setup | `lib/services/services.dart` |
| Service initialization | `lib/services/init_services.dart` |
| Global providers | `lib/src/common/dependencies/global_dependencies.dart` |
| Session providers | `lib/src/common/dependencies/session_dependencies.dart` |
| Route configuration | `lib/route/app_route_config.dart` |
| Route constants | `lib/route/app_route.dart` |
| Navigation helpers | `lib/route/app_navigator.dart` |
| Theme definition | `lib/utils/theme/app_style_guide_v3.dart` |
| Color scheme | `lib/utils/theme/osim_color_scheme.dart` |
| Logging setup | `lib/utils/logging/logger.dart` |
| Environment config | `lib/config/environment_config.dart` |
| Backend service facade | `lib/services/backend/backend_service.dart` |
| ViewModel base class | `lib/viewmodels/view_model.dart` |

## Reference Files

Detailed documentation for specific topics. Loaded on demand — read the relevant reference when working on that area.

| # | File | When to load |
|---|------|-------------|
| 01 | `references/01-ui-components.md` | Building UI — OsimSize rules, full component inventory (OsimButton, OsimChips, OsimCard, OsimText, dialogs, bottom sheets, sliders, etc.) |
| 02 | `references/02-icons-and-assets.md` | Need icons (OsimIcons), image assets (OneAppAssetPath, UiAssetConfig), colors (OsimColorScheme) |
| 03 | `references/03-product-config.md` | Feature gating via ProductConfig — checking feature support, adding new feature configs |
| 04 | `references/04-preference.md` | User preferences in one_subapp — OnePreferenceRepository, adding new preference fields |
| 05 | `references/05-locale.md` | Localization — ARB files, key naming, translation tooling |
| 06 | `references/06-coding-conventions.md` | Naming, code style, imports, documentation, linter rules, Effective Dart, implementation patterns (ViewModel/Page/Config templates) |
| 07 | `references/07-testing-and-git.md` | Git commit format, pre-commit checklist, test structure, test utilities, test patterns |
| 08 | `references/08-codegen-and-routing.md` | Freezed/json_serializable codegen, GoRouter structure, route modules |

## Coding Conventions, Testing & Codegen — See References

Detailed conventions are in reference files, loaded only when needed:
- **Writing code:** `references/06-coding-conventions.md` — naming, style, imports, docs, linter, Effective Dart, implementation patterns
- **Building UI:** `references/01-ui-components.md` — OsimSize rules, component inventory, gradient widgets
- **Committing / testing:** `references/07-testing-and-git.md` — git format, pre-commit checklist, test structure, test patterns
- **Codegen / routing:** `references/08-codegen-and-routing.md` — Freezed, json_serializable, GoRouter

### State Management (always loaded — fundamental to every feature)

- Use `ChangeNotifier` + `Provider`
- Never put business logic in UI widgets
- Never pass `BuildContext` directly to ViewModels
- Use `context.select<T, R>()` or `Selector<T, R>` widget to minimize rebuilds
- Prefer `Future<T>` over `Stream<T>` unless continuous updates are required
- Unidirectional data flow: data layer → UI; interactions: UI → data layer
- View logic limited to: show/hide flags, animation, layout by screen size, simple routing

## The one_subapp Module (Primary Development Area)

### Purpose

`one_subapp` is the **unified device feature module** — the architecture for all new OSIM products. It replaces legacy per-product subapps (udream, unano, etc.) with a configuration-driven approach where a single codebase serves multiple product types.

### Directory Structure

```
lib/one_subapp/
├── one_subapp.dart              # Main StatefulWidget shell (MultiProvider)
├── one_task.dart                # Lifecycle manager (extends SubAppTaskV3)
├── subapp_task_v3.dart          # Base class with ProductConfig
├── config/                     # Configuration layer (immutable)
│   ├── product_config.dart     # Main @immutable ProductConfig class
│   ├── sub_app_configs.dart    # Registry of all product configs
│   ├── feature_config.dart     # Abstract FeatureConfig + FeatureType enum
│   ├── sub_app/udream2/        # uDream2-specific configs
│   ├── features/               # Individual feature configs
│   └── [feature_group configs] # Grouped feature configurations
├── controllers/                # Device controllers and hardware abstraction
│   ├── one_device_controller.dart  # Abstract controller for all products
│   ├── one_ota_firmware_controller.dart
│   ├── one_a2dp_controller.dart
│   └── ...
├── features/                   # Feature modules (organized by functionality)
│   ├── dashboard/              # Home screen with sections
│   ├── auto_massage/           # Preset/automatic massage programs
│   ├── manual_massage/         # On-demand massage with body part selection
│   ├── customized/             # User-created custom programs
│   ├── chair_adjustment/       # Chair positioning (roof, position)
│   ├── ambience/               # Music, mood light, aroma
│   ├── music/                  # Music playback & equalizer
│   ├── rppg_measurement/       # Heart rate/health measurement
│   ├── setting/                # Settings, firmware, device info
│   ├── onboarding/             # First-time setup
│   ├── tutorial/               # Educational content
│   ├── download/               # Program downloads
│   ├── auto_reconnect/         # BLE reconnection
│   ├── event_tracking/         # Analytics
│   └── shared/                 # Cross-feature shared components
├── model/                      # Data models and DTOs
├── preference/                 # User preferences (ChangeNotifier, auto-save)
├── repositories/               # Data access layer
├── services/                   # Shared services
├── subapp/                     # Product-variant specific code
│   ├── udream2/                # uDream2-specific constants, widgets
│   └── udream2s/               # uDream2s-specific variant
├── ui/                         # Reusable UI components (appbar, sliders, etc.)
├── utils/                      # Utility extensions and helpers
├── widgets/                    # Shared widgets
└── route/                      # Strongly-typed route arguments
```

### Configuration-Driven Architecture

The core pattern: **one codebase, many products via immutable configuration.**

**ProductConfig** (`config/product_config.dart`):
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

**Product variants use `copyWith()` from a shared base:**
```dart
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

**Accessing config in widgets:** `context.read<ProductConfig>()`

### Feature Module Pattern

Each feature follows this structure:
```
feature_name/
├── [feature_name]_page.dart           # UI entry point (StatelessWidget/StatefulWidget)
├── [feature_name]_viewmodel.dart      # Business logic (extends ChangeNotifier)
├── [feature_details_page.dart]        # Secondary pages
├── views/                             # Sub-views
├── view_models/                       # Multiple ViewModels if complex
└── widgets/                           # Feature-specific components
```

**ViewModel pattern:**
```dart
class ManualBodyPartsSelectionViewModel extends ChangeNotifier {
  ManualBodyPartsSelectionViewModel({
    required OneMassageSettingRepository settingRepo,
    required OneDeviceController controller,
  });

  // State
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Business logic
  void selectBodyPart(BodyPart part) {
    _selectedParts.add(part);
    notifyListeners();
  }
}
```

**Page with ViewModel injection:**
```dart
class ManualBodyPartsSelectionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ManualBodyPartsSelectionViewModel(
        settingRepo: context.read<OneMassageSettingRepository>(),
        controller: context.read<OneTask>().deviceController,
      ),
      child: _ManualBodyPartsSelectionView(),
    );
  }
}
```

### SubApp Lifecycle Flow

```
User taps device → BLE connection established
→ TaskManagerService.startV3() creates OneTask
→ OneTask.onStart(context):
    - Check Bluetooth permissions
    - Initialize controller logger
    - Register bottom control bar
    - Initialize preferences/repositories
    - Return (routeName: "oneSubApp/dashboard", extra: this)
→ GoRouter matches oneSubApp route
→ ShellRoute builder wraps with OneSubApp(config: ProductConfig)
→ OneSubApp builds MultiProvider with all dependencies
→ Dashboard page renders with full context
→ Device interactions (massage, settings, health) happen within subapp
→ On disconnect/exit:
    - Emergency stop if massage running
    - Cleanup A2DP, preferences, controllers
    - Unregister bottom control bar
    - Navigate back to devices page
```

### Provider Dependency Hierarchy

```
Level 1 (OneSubApp shell):
├── OneTask instance
├── ProductConfig
├── ProductInfo
├── OnePreferenceRepository (ChangeNotifier)
├── OneMassageProgramRepository
├── OneMassageSettingRepository
├── OneMediaRepository
├── OneCustomizedProgramRepository
├── OneOtaFirmwareController
├── OneMechanicalErrorController
└── RppgPreparationViewModel

Level 2 (Feature pages):
└── Feature-specific ViewModels (ChangeNotifier)
    e.g., ManualBodyPartsSelectionViewModel, AutoMassageOngoingViewModel
```

### Adding a New Product to one_subapp

1. **Create product config** in `config/sub_app/[product_name]/`:
   - Define a shared common config with all feature groups
   - Create product-specific variants using `copyWith()`
   - Register in `sub_app_configs.dart`

2. **Create product-specific code** in `subapp/[product_name]/`:
   - Constants (device-specific values)
   - Mechanical errors mapping
   - Product-specific widgets if needed

3. **Create device controller** extending `OneDeviceController`:
   - Implement BLE command translation
   - Handle product-specific states
   - Register in the connection flow

4. **Register routes** in `lib/route/modules/products/`:
   - Add route model entries
   - Wire up in `device_routes.dart`

5. **Add massage programs** in shared package `osim_core`:
   - Define program IDs, categories, mappings
   - Add to the program generator

### Adding a New Feature to one_subapp

1. **Create feature directory** under `features/[feature_name]/`:
   - `[feature_name]_page.dart` — UI entry point
   - `[feature_name]_viewmodel.dart` — Business logic (ChangeNotifier)
   - `widgets/` — Feature-specific widgets

2. **Add feature config** (if configurable per product):
   - Create config class in `config/features/`
   - Add to relevant feature group
   - Add to `ProductConfig`

3. **Register route** in the one_subapp route module

4. **Wire ViewModel** into the feature page using `ChangeNotifierProvider`

5. **Add event tracking** using `OneSubAppTracker` or event tracking mixins

### Key Repositories in one_subapp

| Repository | Purpose | File |
|-----------|---------|------|
| `OneMassageProgramRepository` | Program querying, download status | `repositories/one_massage_program_repository.dart` |
| `OneMassageSettingRepository` | Manual/auto settings, defaults, mood light | `repositories/one_massage_setting_repository.dart` |
| `OneCustomizedProgramRepository` | CRUD custom programs, API sync | `repositories/one_customized_program_repository.dart` |
| `OneFirmwareRepository` | Firmware version tracking, OTA | `repositories/one_firmware_repository.dart` |
| `OneMediaRepository` | Media playback, music, A2DP | `repositories/one_media_repository.dart` |
| `OneMoodLightProgramRepository` | Mood light program access | `repositories/one_mood_light_program_repository.dart` |
| `OnePreferenceRepository` | Favorites, AI health, dialog flags | `preference/one_preference_repository.dart` |

### Key Controllers in one_subapp

| Controller | Purpose | File |
|-----------|---------|------|
| `OneDeviceController` | Abstract device control (massage, chair, BLE) | `controllers/one_device_controller.dart` |
| `OneOtaFirmwareController` | Firmware OTA updates | `controllers/one_ota_firmware_controller.dart` |
| `OneA2dpController` | Bluetooth audio (A2DP) | `controllers/one_a2dp_controller.dart` |
| `OneDownloadController` | Program downloads | `controllers/one_download_controller.dart` |
| `OneMediaController` | Media playback | `controllers/one_media_controller.dart` |
| `OneMechanicalErrorController` | Device error detection | `controllers/one_mechanical_error_controller.dart` |

## Shared Packages (Monorepo)

The project is part of a monorepo at `/Users/home/Documents/Dev/flutter_dev/oneapp/`. Shared packages provide reusable functionality across products:

| Package | Location | Purpose | Key Classes |
|---------|----------|---------|-------------|
| `osim_utils` | `shared/osim_utils` | Foundation utilities | `Result<T>` (Ok/Error), hex/string extensions |
| `osim_core` | `shared/osim_core` | Base abstractions | `ViewModel`, `MassageProgramBase`, `MoodlightProgramBase`, `PlatformInfo` |
| `osim_commands` | `shared/osim_commands` | BLE protocol commands | `OsimCommand`, `MainboardCommand`, `CommandIdentifier` |
| `osim_bluetooth` | `shared/osim_bluetooth` | BLE abstraction | `BleProfile`, `BleRepository`, `BleService`, `BleDeviceModel` |
| `osim_analytics` | `plugins/osim_analytics` | Event tracking (ObjectBox) | `OsimAnalytics`, `OsimAnalyticsManager` |

### Command Pattern for Device Communication

All device communication uses typed command classes from `osim_commands`:

```
OsimCommand (abstract base)
├── MainboardCommand — Commands to/from mainboard
│   ├── to_mainboard/ — 16 command categories (massage, firmware, signal, etc.)
│   └── from_mainboard/ — Response parsing
└── CdcCommand — Commands to/from CDC (audio/mood light controller)
    ├── to_cdc/
    └── from_cdc/
```

Commands are identified by `MainboardCommandIdentifier` enum with categories:
- `0xC1` — Bluetooth connection
- `0xC2` — Information (firmware, product name)
- `0xC3` — Massage setting & motor status
- `0xC5` — Key operations (control, pause, resume)
- `0xC6` — Program download
- `0xC7` — Firmware upgrade
- `0xC8` — Scent & mood light
- `0xD0` — Status report
- `0xD2` — Signal control
- `0xD9` — Music

### Result Type (Error Handling)

From `osim_utils`, used in modern code:
```dart
sealed class Result<T> {
  const factory Result.ok(T value) = Ok._;
  const factory Result.error(Exception error) = Error._;
}

// Usage:
switch (result) {
  case Ok(:final value): handleSuccess(value);
  case Error(:final error): handleError(error);
}
```

## Backend & Networking

**Facade:** `BackendService.instance` wraps 15+ API clients (IdentityAPI, UserAPI, DevicesAPI, etc.)
**HTTP layer:** `BackendQuery` with automatic auth headers, region headers, error mapping
**Error handling:** `BackendException` with `BackendExceptionType` enum — handle errors with try-catch, log using `logger` package
**Debouncing:** Use `easy_debounce` for rapid API calls
**Environment URLs:** Configured via `EnvironmentConfig` (staging/production)
**Build flavors:**
```bash
# Staging
flutter run --dart-define=env=staging --dart-define=ONEAPP_NAME="OSIM Staging"
# Production
flutter run --dart-define=env=production --dart-define=ONEAPP_NAME=OSIM
```

## Testing & Localization — See References

- **Testing:** `references/07-testing-and-git.md` — test structure, utilities, mocktail patterns
- **Localization:** `references/05-locale.md` — ARB files, key naming, translation tooling
- Supported locales: English, zh_Hant_HK, zh_Hant, zh, Korean

## Event Tracking / Analytics

**Centralized:** `EventTrackingRepository` wraps `OsimAnalyticsAdapter`
**Product-specific:** Tracker classes per product (e.g., `OneSubAppTracker`)
**Mixins:** `OneSubAppEventMixin`, `RppgEventMixins` for shared tracking logic
**Storage:** ObjectBox with batch uploads (every 20 seconds, 3 retries with exponential backoff)

## Key Implementation Patterns — See References

ViewModel, Page, FeatureConfig, and Test templates are in `references/06-coding-conventions.md` and `references/07-testing-and-git.md`.

## Quick Reference: File Location Guide

| What you need | Where to find it |
|---------------|------------------|
| Add a new product | `lib/one_subapp/config/sub_app/[product]/` |
| Add a new feature | `lib/one_subapp/features/[feature]/` |
| Shared feature components | `lib/one_subapp/features/shared/` |
| Product config definition | `lib/one_subapp/config/product_config.dart` |
| Feature config templates | `lib/one_subapp/config/features/` |
| Feature group configs | `lib/one_subapp/config/massage_feature_group.dart`, etc. |
| Reusable UI components (one_subapp) | `lib/one_subapp/ui/` |
| Design system components (check first) | `lib/ui/components_v3/` — chips, cards, buttons, badges |
| Gradient widgets | `lib/ui/widgets/gradient_view.dart`, `lib/ui/widgets/gradient_button.dart` |
| Color scheme | `lib/utils/theme/osim_color_scheme.dart` — add new colors here, never hardcode hex |
| Device controller interface | `lib/one_subapp/controllers/one_device_controller.dart` |
| Subapp routes | `lib/route/modules/products/one_routes.dart` |
| Route arguments | `lib/one_subapp/route/one_routes_args.dart` |
| Preference persistence | `lib/one_subapp/preference/` |
| Extension utilities | `lib/one_subapp/utils/` |
| BLE command definitions | `shared/osim_commands/lib/src/` |
| Massage program definitions | `shared/osim_core/lib/src/subapp/` |
| Analytics/event tracking | `lib/src/data/repositories/event_tracking/` |
| Test helpers | `test/mock_helper.dart`, `test/ui/widgets/widget_test_helper.dart` |
| Fakes for testing | `testing/fakes/` |
| Integration tests | `integration_test/` |
| Translation files | `lib/l10n/app_*.arb` |
| Build tools | `tools/` (asset gen, translation gen, linting) |
| Downloadable assets | `downloadable_assets/` (product-specific assets) |
| Static resources | `assets/` (images, lottie, audio) |
| Sizing utilities | `lib/utils/osim_size.dart`, `lib/utils/sizes.dart`, `lib/utils/dynamic_sizes.dart` |
| Shared utilities (check first) | `lib/utils/` — check here before creating new utils |
| Icons | `lib/utils/osim_icons.dart` — see `references/02-icons-and-assets.md` |
| Image assets | `OneAppAssetPath`, `OneAppImagePath`, `UiAssetConfig` — see `references/02-icons-and-assets.md` |
| UI components library | `lib/ui/components_v3/` — see `references/01-ui-components.md` |
| ProductConfig feature gating | `lib/one_subapp/config/product_config.dart` — see `references/03-product-config.md` |
| Preference repository | `lib/one_subapp/preference/` — see `references/04-preference.md` |
| Localization | `lib/l10n/app_*.arb` — see `references/05-locale.md` |

---

## Pre-Implementation Checklist for New UI / Features

Before writing any widget code for a new UI or feature, search and list existing ready materials for the user to confirm. Always present existing candidates first — creating something new is the **last option**.

After identifying which components, icons, or assets to use, **read the corresponding reference file for correct usage patterns before writing code.** 

### Step 1 — Icons
Search `lib/utils/osim_icons.dart` for matching icon names. List candidates for the user to pick from.
(Full reference: `references/02-icons-and-assets.md`)

### Step 2 — Shared Components
Check `lib/ui/components_v3/` and `lib/ui/widgets/` for matching components (buttons, chips, cards, dialogs, sliders, etc.). List what applies. Prefer reusing or extending existing components over creating new ones.
(Full reference: `references/01-ui-components.md`)

### Step 3 — Image Assets
Check in order:
1. `context.read<ProductConfig>().uiAssetConfig` — per-product images
2. `OneAppAssetPath` (`lib/utils/oneapp_asset_path.dart`) — shared app images and lottie
3. `OneAppImagePath` (`lib/utils/image_path.dart`) — shared body/device images

List candidates for user to confirm.
(Full reference: `references/02-icons-and-assets.md`)

### Step 4 — Locale Strings
Write UI content as plain inline strings (e.g., `'Start Massage'`). Do **not** wire up `AppLocalizations` during implementation — user handles localization separately.
(Full reference: `references/05-locale.md`)
