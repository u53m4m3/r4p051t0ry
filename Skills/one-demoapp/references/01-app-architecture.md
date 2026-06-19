# 01 — App Architecture

## Entry Point: `main.dart`

**File:** `lib/main.dart`

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProjectInfo.init();
  // Request BLE permissions: bluetooth, bluetoothScan, bluetoothConnect, bluetoothAdvertise
  runApp(ProviderScope(observers: [AppObserver()], child: const App()));
}
```

- Global navigator key: `navigator` (used for programmatic navigation)
- `ProjectInfo.init()` loads project metadata
- BLE permissions requested before app start
- `SharedPreferences` initialized
- Riverpod `ProviderScope` wraps the entire app with `AppObserver` for provider lifecycle monitoring

## App Widget: `app.dart`

**File:** `lib/app.dart`

- Provides `App.restart(BuildContext)` static method to force app restart
- Wraps the app in `KeyedSubtree` with a unique key — changing the key forces a full widget rebuild
- Uses `MaterialApp.router` with GoRouter configuration from `AppNavigator`

## Routing: `app_navigator.dart`

**File:** `lib/routing/app_navigator.dart`

Router: `AppNavigator.router` — GoRouter instance with initial route `'/'` (home).

### Route Definitions

| Route Name              | Path                    | Page                      |
|-------------------------|-------------------------|---------------------------|
| `home`                  | `/`                     | HomePage                  |
| `pairing`               | `/pairing`              | PairingPage               |
| `dashboard`             | `/dashboard`            | DashboardPage             |
| `autoMassageSetting`    | `/autoMassageSetting`   | AutoMassageSettingPage    |
| `manualMassageSetting`  | `/manualMassageSetting` | ManualMassageSettingPage  |
| `customMoodLight`       | `/customMoodLight`      | CustomizeMoodLightPage    |
| `nfcSelection`          | `/nfcSelection`         | NfcSelectionPage          |
| `scanProductQrCode`     | `/scanProductQrCode`    | ScanProductQRCodePage     |
| `inputProductSN`        | `/inputProductSN`       | InputProductSNPage        |
| `flashNfc`              | `/flashNfc`             | FlashNfcPage              |
| `checkNfc`              | `/checkNfc`             | CheckNfcPage              |
| `ota`                   | `/ota`                  | OtaPage                   |
| `reorderPanel`          | `/reorderPanel`         | PanelReorderPage          |
| `mainboardStatus`       | `/mainboardStatus`      | MainboardStatusPage       |

Extension: `GoRouterExtension.popUntilPath()` for popping to a specific route.

## State Management

- **Riverpod** with `@riverpod` code generation
- All controllers/viewmodels use `@riverpod` or `@Riverpod(keepAlive: true)` annotations
- `AppObserver` monitors provider create/update/dispose lifecycle events
- Key global providers:
  - `deviceControllerProvider` — `StateProvider<DeviceController?>` for current connected device
  - `pairingStateNotifierProvider` — BLE connection state
  - `motorStatusDataNotifierProvider` — Real-time motor status from device
  - `massageSettingDataNotifierProvider` — Current massage setting data

## Product Configuration System

### ProductType Enum

**File:** `lib/configs/product_type.dart`

```dart
enum ProductType { none, uDiva5, uDream2, uDivineV3 }
```

Extension maps each type to its `List<BleProductService>` via `get services`.

### ProductConfig (Master Config)

**File:** `lib/configs/product_config.dart`

The master config class for each product. Contains:

```dart
class ProductConfig {
  final ProductType type;
  final String name;
  final ProductSNConfig productSN;
  final String fileDirectoryName;
  final List<String> searchNames;       // BLE scan filter names

  // Feature configs (each extends FeatureConfig)
  final DeviceInfoConfig deviceInfoConfig;
  final MassageConfig autoMassageConfig;
  final MassageConfig manualMassageConfig;
  final MassageConfig tensionMassageConfig;
  final DownloadProgramsConfig downloadProgramsConfig;
  final DownloadProgramsConfig downloadMassageConfig;
  final CustomizedMassageConfig customizedMassageConfig;
  final SpecialMassageConfig specialMassageConfig;
  final ChairAdjustmentConfig chairAdjustmentConfig;
  final ShoulderAdjustmentConfig shoulderAdjustmentConfig;
  final MoodLightConfig moodLightConfig;
  final AromaConfig aromaConfig;
  final MusicConfig musicConfig;
  final NfcConfig nfcConfig;
  final OtaConfig otaConfig;
  final MotorUsageConfig motorUsageConfig;
  // ... testing, preset, ERP configs

  List<FeatureType> reorderableFeatures({required bool isProductionLineMode});
}
```

### FeatureConfig Base Class

**File:** `lib/configs/product_config/models/feature_config.dart`

```dart
abstract class FeatureConfig {
  final FeatureType type;
  final bool enabled;
  final bool reorderable;
  final bool showInDevelopmentMode;
  final bool showInProductionLineMode;
}
```

### FeatureType Enum (31 values)

**File:** `lib/configs/product_config/models/feature_config.dart`

Categories:
- **Massage:** `manualMassage`, `autoMassage`, `tensionMassage`, `downloadMassage`, `downloadPrograms`, `specialMassage`, `customizedMassage`
- **Adjustments:** `chairAdjustment`, `shoulderAdjustment`, `skipShoulderDetection`, `backSetting`, `seatSetting`, `legsSetting`, `airbagsSetting`, `warmAirSetting`
- **Features:** `moodLight`, `aroma`, `music`, `pairToSpeaker`, `motorUsage`, `deviceInfo`, `erp`, `ota`, `nfc`
- **Presets:** `preset1`, `preset2`, `preset3`
- **Testing:** `testingMode`, `airbagTesting`, `programTesting`, `disconnectA2dp`
- **Special:** `none`

Extension: `widget()` returns the dashboard UI widget for each FeatureType.

### Per-Product Configs

| Product   | File                                          |
|-----------|-----------------------------------------------|
| uDream2   | `lib/configs/products/udream2_app_config.dart` |
| uDream2S  | `lib/configs/products/udream2s_app_config.dart`|
| uDiva5    | `lib/configs/products/udiva5_app_config.dart`  |
| uDivineV3 | `lib/configs/products/udivinev3_app_config.dart`|

Each defines a `ProductConfig` instance with product-specific:
- Search names (for BLE scanning)
- Enabled features and their parameters
- Available massage programs
- BLE service UUIDs
- OTA firmware types
- Mood light programs
- Preset massage settings

### Product Provider

Routes to the correct device controller implementation based on `ProductType`:
- `uDream2` / `uDream2S` → `UDream2Controller`
- `uDiva5` → `UDiva5Controller`
- `uDivineV3` → `UDivineV3Controller`

## Models

**Directory:** `lib/models/`

- `BleProduct` — Extends `BaseBleProduct`, wraps BLE device with connect/disconnect, MTU negotiation, version reading
- `NfcTagInfo` — NFC tag data model (baseUrl, productSn, btName, appMode), parses from payload bytes or URL string
- Massage program models (from `osim_core`):
  - `OsimAutoMassageProgram`, `OsimManualMassageProgram`
  - `OsimTensionMassageProgram`, `OsimDownloadMassageProgram`
  - 6 download subtypes: Auto, Specialty, Sleep, Mini, Filler, Cooldown

## Shared Widgets

**Directory:** `lib/widgets/`

Reusable widgets used across features:
- `OsimAppBar` — Standard app bar
- `OsimSwitch` — Toggle switch
- `OsimSlider` — Value slider
- `Section` — Grouped content section
- `DeviceCard` — Device info display card
- Various feature-specific widgets

## Localization

- ARB-based localization (English and Chinese)
- Translation files in `lib/l10n/`

## Key File Paths

| Purpose | Path |
|---------|------|
| Entry point | `lib/main.dart` |
| App widget | `lib/app.dart` |
| Router | `lib/routing/app_navigator.dart` |
| Product type enum | `lib/configs/product_type.dart` |
| Master product config | `lib/configs/product_config.dart` |
| Feature config base | `lib/configs/product_config/models/feature_config.dart` |
| Product SN config | `lib/configs/product_config/models/product_sn_config.dart` |
| Feature type enum | `lib/configs/product_config/models/feature_config.dart` |
| Per-product configs | `lib/configs/products/*.dart` |
| Feature config classes | `lib/configs/product_config/features/*.dart` |
| Models | `lib/models/` |
| Widgets | `lib/widgets/` |
| Localization | `lib/l10n/` |
