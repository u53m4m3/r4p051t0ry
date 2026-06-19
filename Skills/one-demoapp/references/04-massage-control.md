# 04 — Massage Control

## Overview

Massage control is the core feature of the demo app. It supports auto programs, manual body-part-level control, tension massage, customized sequences, download programs, and special programs. All massage commands go through the mainboard protocol.

## MassageController

**File:** `lib/controllers/massage_controller/massage_controller.dart`

**Provider:** `@riverpod class MassageController`

### State: `MassageControllerState`

```dart
class MassageControllerState {
  int programId;                    // Current running program ID
  bool isMassagePause;
  int passTime;                     // Minutes elapsed
  MassageDurationSetting motorMassageDuration;

  // Program lists (populated from ProductConfig)
  List<OsimMassageProgram> autoPrograms;
  List<OsimMassageProgram> manualPrograms;
  List<OsimMassageProgram> tensionPrograms;
  List<OsimMassageProgram> downloadPrograms;
  List<OsimMassageProgram> downloadAutoPrograms;
  List<OsimMassageProgram> specialPrograms;
  List<OsimMassageProgram> miniPrograms;
  List<OsimMassageProgram> fillerPrograms;
  List<OsimMassageProgram> cooldownPrograms;
}
```

### Key Methods

```dart
startAutoMassage({required OsimMassageProgram program, MassageDurationSetting? duration})
startCustomizedMassage(List<OsimMassageProgram> programs)
startManualMassage()
pauseMassage()
resumeMassage()
stopMassage()
adjustShoulderPosition(ShoulderPosition position)
```

### State Getters

```dart
bool isMassageRunning;
bool isManualMassageRunning;
bool isAutoMassageRunning;
bool isTensionMassageRunning;
bool isDownloadAutoMassageRunning;
bool isDownloadMassageRunning;
bool isSpecialMassageRunning;
bool isCustomizedMassageRunning;
bool isManualMassagePaused;
bool isAutoMassagePaused;
bool isTensionMassagePaused;
int remainingTime;  // In minutes
```

## Massage Types

### Auto Massage
Pre-defined programs from product config. User selects a program and optional duration.

**Flow:** `AutoMassageSettingPage` → `AutoMassageViewModel` → `MassageController.startAutoMassage()` → device controller `startMassage` queue

### Manual Massage
Per-body-part granular control. User adjusts individual settings for each body area.

**Flow:** `ManualMassageSettingPage` → per-section ViewModels → adjustment controllers → device controller `adjustMassageSetting` queue

### Tension Massage
Specialized tension-relief programs.

### Customized Massage
User sequences multiple programs to run in order.

**Flow:** `MassageController.startCustomizedMassage(List<OsimMassageProgram>)`

### Download Massage
Programs downloaded to the device (see reference 07).

### Special Massage
Product-specific special programs.

## Manual Massage Body Part Settings

### Back

| Setting | Enum | Values |
|---------|------|--------|
| Knead/Tap/Swing Type | `KneadTapSwingType` | Various knead and tap combinations |
| Knead/Tap/Swing Speed | `KneadTapSwingSpeed` | Speed levels |
| Knead Direction | `KneadDirection` | Directional settings |
| Rolling Mode | `RollingMode` | Rolling patterns |
| Knead Width | `KneadWidth` | Width settings |
| Shoulder 3D Strength | `Motor3DStrength` | Intensity levels |
| Lumbar 3D Strength | `Motor3DStrength` | Intensity levels |
| Back Warm Air | `BackWarmAir` | On/off levels |

### Butt / Thigh

| Setting | Enum | Values |
|---------|------|--------|
| 3D Level | `ButtThighs3DLevel` | Intensity levels |
| Seat Knead Speed | `SeatKneadSpeed` | Speed levels |
| Seat Rolling | `SeatRolling` | On/off |
| Seat Rolling Intensity | `SeatRollingIntensity` | Intensity levels |
| Airbag Level | `AirbagLevel` | Airbag pressure levels |
| Kneading Spot | `KneadingSpot` | Position settings |

### Calf

| Setting | Enum | Values |
|---------|------|--------|
| Massage Speed | `ManualCalfMassageSpeed` | Speed levels |
| Airbag Level | `AirbagLevel` | Airbag pressure levels |

### Foot

| Setting | Enum | Values |
|---------|------|--------|
| Massage Speed | `ManualFootMassageSpeed` | Speed levels |
| Vibration Speed | `ManualFootVibrationSpeed` | Speed levels |
| Warm Air | `WarmAir` | On/off levels |

### Head / Shoulder (V-Grip)

| Setting | Enum | Values |
|---------|------|--------|
| Pinching Setting | `PinchingSetting` | Pinch modes |
| Pinching Speed | `PinchingSpeed` | Speed levels |
| Pinching Hold Time | `PinchingHoldTime` | Duration levels |
| 3D Strength | `Motor3DStrength` | Intensity levels |
| Airbag Level | `AirbagLevel` | Airbag pressure levels |

### Arms / Palms

| Setting | Enum | Values |
|---------|------|--------|
| Airbag Level | `AirbagLevel` | Airbag pressure levels |

## Auto Massage Adjustments (During Auto Program)

While an auto program is running, limited adjustments are available:

- Shoulder intensity (`Motor3DStrength`)
- Lumbar intensity (`Motor3DStrength`)
- Backrest warm air (`AutoBackWarmAir`)
- Butt 3D level (`ButtThighs3DLevel`)
- Calf massage speed
- Foot massage speed
- Foot vibration setting (`AutoFootVibrationSetting`)
- Foot warm air (`AutoFootWarmAir`)
- All airbags level (`AirbagLevel`)
- Shoulder airbag (`AutoShoulderAirbag`)
- Lumbar position (`LumbarPosition`)

## Massage Program Models

Defined in `osim_core` shared package:

| Model | Purpose |
|-------|---------|
| `OsimAutoMassageProgram` | Auto massage program with ID, name, icon |
| `OsimManualMassageProgram` | Manual massage body part program |
| `OsimTensionMassageProgram` | Tension relief program |
| `OsimDownloadMassageProgram` | Downloaded program (6 subtypes below) |

### Download Program Subtypes

- **Auto** — Standard auto programs downloadable to device
- **Specialty** — Specialized programs
- **Sleep** — Sleep-focused programs
- **Mini** — Short duration programs
- **Filler** — Gap-filling programs in sequences
- **Cooldown** — Post-massage cooldown programs

## MassageConfig

**File:** `lib/configs/product_config/features/massage_config.dart`

```dart
class MassageConfig extends FeatureConfig {
  List<OsimMassageProgram> programs;
  List<MassageDurationSetting> massageDuration;  // Default: [x15min, x30min]
  bool get isSupported;  // true if programs not empty
}
```

## Massage Duration Settings

From `osim_commands` package:

```dart
enum MassageDurationSetting {
  x0min, x5min, x10min, x15min, x20min, x25min, x30min, x45min, x60min
}
```

Each has a `.duration` property returning `Duration`.

## Preset Massage Settings

- 3 presets per product (`preset1`, `preset2`, `preset3`) + default
- Each preset stores a complete set of massage settings for all body parts
- Preset configs defined per-product (e.g., `udream2_app_config.dart`)
- User can save/load presets

## Command Flow

```
ViewModel → AdjustmentController → _adjustMassage()
  → builds List<CommandToMainboard> via OsimMainboardProtocol
  → deviceController.adjustMassageSetting(commands)
  → commands queued in _massageSettingCommands queue
  → execution loop sends bytes over BLE
```

## MassageSettingData

Status data received from device during massage:

```dart
class MassageSettingData {
  // Current settings for all body parts
  // Populated from auto status reports
  // Used to sync UI with device state
}
```

## MotorStatusData (Massage-Related)

```dart
int massageProgramId;
bool isPaused;
Duration massagePassTime;
```

## Key File Paths

| Purpose | Path |
|---------|------|
| Massage controller | `lib/controllers/massage_controller/massage_controller.dart` |
| Auto massage page | `lib/features/auto_massage/` |
| Manual massage page | `lib/features/manual_massage/` |
| Massage config | `lib/configs/product_config/features/massage_config.dart` |
| Download programs config | `lib/configs/product_config/features/download_programs_config.dart` |
| Customized massage config | `lib/configs/product_config/features/customized_massage_config.dart` |
| Special massage config | `lib/configs/product_config/features/special_massage_config.dart` |
| Preset settings | `lib/configs/product_config/features/preset_massage_setting_config.dart` |
| UDream2 programs | `lib/configs/products/udream2_programs.dart` |
| osim_core (enums) | `../../shared/osim_core/` |
| osim_commands (protocol) | `../../shared/osim_commands/` |
