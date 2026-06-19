---
name: one-demoapp
description: |
  Triggers when working within /Users/home/Documents/Dev/flutter_dev/oneapp/projects/one_demoapp
  or when the user mentions: one_demoapp, demo app, BLE demo, massage chair demo, demoapp,
  uDream2 demo, uDiva5 demo, uDivineV3 demo, OSIM demo, BLE command protocol,
  device controller state machine, or any work on the demo/testing app for OSIM products.
---

# One DemoApp — Flutter BLE Massage Chair Control App

## Project Overview

One DemoApp is a multi-product BLE testing and control app for OSIM massage chairs. It provides a comprehensive interface for BLE scanning, device pairing, massage control, chair adjustment, mood lighting, music, aroma, OTA firmware upgrades, download programs, NFC flashing, and production line testing.

**Project Root:** `/Users/home/Documents/Dev/flutter_dev/oneapp/projects/one_demoapp`

## Supported Products

| Product     | Model No | Search Name      | Config File                |
|-------------|----------|------------------|----------------------------|
| uDream2     | 8259     | `uDream.AI`      | `udream2_app_config.dart`  |
| uDream2S    | 8258     | `uDream.AI`      | `udream2s_app_config.dart` |
| uDiva5      | 8232     | `uDiva.5`        | `udiva5_app_config.dart`   |
| uDivineV3   | 8242     | `uDivine.V3`     | `udivinev3_app_config.dart`|

Product SN format: `{modelNo}{version}-XX-XXXXXX` (e.g., `8259X-01-000001`)

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Riverpod (`@riverpod` annotation, code generation)
- **Routing:** go_router with named routes
- **BLE:** flutter_blue_plus (wrapped by `ble_services` shared package)
- **State Machine:** Custom `FiniteStateMachine` from `state_machine` shared package
- **Shared Packages** (from `../../shared/`):
  - `osim_commands` — BLE command protocol definitions (to/from mainboard & CDC)
  - `osim_core` — Core models, enums, massage/mood light program definitions
  - `osim_utils` — Utility helpers
  - `ble_services` — BLE service/characteristic abstractions
  - `state_machine` — Finite state machine implementation
  - `osim_bluetooth` — Bluetooth extensions
  - `osim_tools` — Development tools

## High-Level Architecture

```
UI (Pages/Widgets) → ViewModel (Riverpod Notifiers)
  → Adjustment Controllers → Protocol Builders (OsimMainboardProtocol / OsimCdcProtocol)
  → Device Controller (State Machine + Command Queues)
  → BLE Service (ble_services library) → BLE Characteristic Write → Physical Device
```

### Data Flow

1. **User Action** → Page widget triggers ViewModel method
2. **ViewModel** → Calls adjustment controller (e.g., MassageController, MoodLightController)
3. **Adjustment Controller** → Builds protocol commands via `OsimMainboardProtocol` or `OsimCdcProtocol`
4. **Device Controller** → Queues commands by priority, processes via state machine
5. **BLE Write** → Sends bytes to characteristic, awaits ACK on reply stream
6. **Device Response** → RX processor separates replies from auto status reports
7. **Status Updates** → Subscribers (motor, massage, shoulder) update UI state

### Dual Protocol System

- **Mainboard Protocol** (`OsimMainboardProtocol`): Massage control, chair adjustment, aroma, motor usage, mainboard OTA
- **CDC Protocol** (`OsimCdcProtocol`): Mood light, music, NFC, CDC OTA, file downloads

## Key Architectural Patterns

### Product-Agnostic Design
All features are driven by `ProductConfig`. Each product defines which features are enabled, their parameters, and available programs. The UI renders dynamically based on config.

### FeatureConfig System
```dart
abstract class FeatureConfig {
  FeatureType type;
  bool enabled;
  bool reorderable;
  bool showInDevelopmentMode;
  bool showInProductionLineMode;
}
```
31 feature types controlled per-product. Features can be reordered on the dashboard.

### Command Queue Priority System
Device controller manages 16 priority-ordered command queues:
1. `init` → 2. `priority` → 3. `startMassage` → 4. `massageSetting` → 5. `shoulderDetection` → 6. `chairAdjust` → 7. `download` → 8. `moodLight` → 9. `scent` → 10. `music` → 11. `nfc` → 12. `motorUsage` → 13. `testMode` → 14. `mainboardOta` → 15. `cdcOta` → 16. `oneOff`

### State Machine
UDream2Controller uses a finite state machine with 18 states governing which operations are allowed at any time. The execution loop runs at 10Hz, processing the highest priority non-empty queue.

## State Management

- **Riverpod** with `@riverpod` code generation annotations
- `ProviderScope` wraps the app in `main.dart`
- `AppObserver` monitors provider lifecycle
- Key providers:
  - `deviceControllerProvider` — Current device controller instance
  - `pairingStateNotifierProvider` — BLE connection state
  - `motorStatusDataNotifierProvider` — Real-time motor/chair status
  - `massageSettingDataNotifierProvider` — Current massage settings

## Routing

go_router with named routes defined in `app_navigator.dart`:

| Route Name              | Page                      |
|-------------------------|---------------------------|
| `home`                  | HomePage (BLE scan)       |
| `pairing`               | PairingPage               |
| `dashboard`             | DashboardPage             |
| `autoMassageSetting`    | AutoMassageSettingPage    |
| `manualMassageSetting`  | ManualMassageSettingPage  |
| `customMoodLight`       | CustomizeMoodLightPage    |
| `nfcSelection`          | NfcSelectionPage          |
| `scanProductQrCode`     | ScanProductQRCodePage     |
| `inputProductSN`        | InputProductSNPage        |
| `flashNfc`              | FlashNfcPage              |
| `checkNfc`              | CheckNfcPage              |
| `ota`                   | OtaPage                   |
| `reorderPanel`          | PanelReorderPage          |
| `mainboardStatus`       | MainboardStatusPage       |

## App Modes

- **Development Mode** — Full feature access, staging server (`staging.services.osim-cloud.com`)
- **Production Line Mode** — Limited to production-relevant features, prod server (`prod.services.osim-cloud.com.cn`)

Controlled by `AppModeController`. Features declare `showInDevelopmentMode` and `showInProductionLineMode` flags.

## Reference Files

| File | Topic | When to Read |
|------|-------|-------------|
| [01-app-architecture.md](references/01-app-architecture.md) | Entry point, routing, config system, widgets | Setting up new features, understanding app structure |
| [02-ble-connection.md](references/02-ble-connection.md) | BLE scanning, pairing, connection flow, UUIDs | BLE issues, connection debugging, adding new services |
| [03-device-controller.md](references/03-device-controller.md) | State machine, command queues, BLE write flow | Adding new device operations, debugging command issues |
| [04-massage-control.md](references/04-massage-control.md) | Auto/manual massage, body part settings, programs | Massage feature work, adding programs or settings |
| [05-chair-adjustment.md](references/05-chair-adjustment.md) | Roof, backrest, footrest, positions, shoulder | Chair movement features, position detection |
| [06-mood-light-music-aroma.md](references/06-mood-light-music-aroma.md) | Mood light programs, music EQ, aroma slots | Ambient feature work, CDC protocol features |
| [07-ota-download-programs.md](references/07-ota-download-programs.md) | Firmware OTA, download massage programs | OTA upgrades, program management |
| [08-nfc-production-testing.md](references/08-nfc-production-testing.md) | NFC flash/check, production line, testing mode | NFC features, production/testing workflows |

## Key File Paths

| Purpose | Path |
|---------|------|
| Entry point | `lib/main.dart` |
| App widget | `lib/app.dart` |
| Router | `lib/routing/app_navigator.dart` |
| Product configs | `lib/configs/products/` |
| Product type enum | `lib/configs/product_type.dart` |
| Master product config | `lib/configs/product_config.dart` |
| Feature config base | `lib/configs/product_config/models/feature_config.dart` |
| Device controller interface | `lib/controllers/device_controller.dart` |
| UDream2 controller | `lib/controllers/udream2/udream2_controller.dart` |
| Massage controller | `lib/controllers/massage_controller/massage_controller.dart` |
| Chair adjustment controller | `lib/controllers/adjustment_controllers/chair_adjustment_controller.dart` |
| Mood light controller | `lib/controllers/mood_light/mood_light_controller.dart` |
| Music controller | `lib/controllers/music/music_controller.dart` |
| Aroma controller | `lib/controllers/aroma/aroma_controller.dart` |
| OTA controller | `lib/controllers/ota/ota_controller.dart` |
| NFC write controller | `lib/controllers/nfc/nfc_write_controller.dart` |
| Pairing viewmodel | `lib/features/pairing/pairing_viewmodel.dart` |
| Pairing state | `lib/controllers/pairing_state.dart` |
| BLE product model | `lib/models/ble_product.dart` |
| NFC tag info | `lib/models/nfc_tag_info.dart` |
| Shared packages | `../../shared/` |
| osim_commands | `../../shared/osim_commands/` |
| osim_core | `../../shared/osim_core/` |
| ble_services | `../../shared/ble_services/` |
| state_machine | `../../shared/state_machine/` |

## Conventions

- All controllers use `@riverpod` annotation for code generation
- ViewModels extend Riverpod notifiers and are scoped to their feature page
- Product-specific behavior is configured, not coded — add new products via config files
- BLE commands go through the device controller queue system, never sent directly
- Mainboard commands use `CommandToMainboard`, CDC commands use `CommandToCdc`
- Large BLE writes are chunked (500 bytes default, 50ms delay between chunks)
- Connection timeouts: connect 15s, init 45s, massage start 15s, ACK 500ms
