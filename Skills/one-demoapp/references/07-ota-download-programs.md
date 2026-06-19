# 07 — OTA & Download Programs

## Overview

The demo app supports firmware OTA upgrades for both mainboard and CDC subsystems, as well as downloading massage programs to the device's storage slots. OTA uses chunked binary data transfer over BLE.

---

## Mainboard OTA

### OtaController

**File:** `lib/controllers/ota/ota_controller.dart`

**Provider:** `@riverpod class OtaController`

### State: `OtaControlState`

```dart
class OtaControlState {
  OtaState otaState;
  int packageNumber;      // Current chunk being sent
  List<int> otaData;      // Full firmware binary data
}
```

### Constants

```dart
static const cdcOtaChunkSizeInBytes = 492;
static const mainboardOtaChunkSizeInBytes = 2048;
static const transferDataMaxSize = 500;
```

### Mainboard OTA Firmware Types

```dart
enum OtaFirmwareType {
  mainboard,
  footrest,
  leftControlPanel,
  rightControlPanel,
}
```

Available types per product defined in `OtaConfig.mainboardOtaTypes`.

### Mainboard OTA Flow

```
1. User selects firmware file (.bin)
2. startMainboardOtaUpgrade(otaData, firmwareType)
3. OtaState: none → startOta
4. Send startFirmwareUpgrade command (type, total size)
5. OtaState: startOta → sendDataPackage
6. Split data into 2048-byte chunks
7. Loop: firmwareDataTransfer(chunkN) → wait ACK → next chunk
8. OtaState: sendDataPackage → verify
9. firmwareDataChecking command
10. OtaState: verify → upgrading
11. firmwareStartUpgrading command
12. Device installs firmware and may restart
```

### OtaState Enum

```
none → startOta → sendDataPackage → verify → upgrading → done
                                                       → error
```

---

## CDC OTA

### CDC OTA Flow

```
1. User selects CDC firmware file
2. startCdcOtaUpgrade(otaData)
3. disableA2dp — Disconnect audio to free BLE bandwidth
4. startOtaControlRoutine — Initialize CDC OTA mode
5. Split data into 492-byte chunks
6. Loop: send chunk → wait ACK → next chunk
7. Verify data integrity
8. updateBootConfig — Finalize new firmware
9. end — Signal OTA complete
10. systemRestart — CDC subsystem restarts
```

### CDC OTA Types

```dart
// From OtaConfig.cdcOtaTypes
btcdc,       // Bluetooth CDC firmware
moodLight,   // Mood light controller firmware
audio,       // Audio processor firmware
```

---

## OtaConfig

**File:** `lib/configs/product_config/features/ota_config.dart`

```dart
class OtaConfig extends FeatureConfig {
  List<OtaType> mainboardOtaTypes;
  List<OtaType> cdcOtaTypes;
}
```

### OtaType Enum

```dart
enum OtaType {
  none,
  mainboard,
  footrest,
  leftControlPanel,
  rightControlPanel,
  btcdc,
  moodLight,
  audio,
}
```

Extension maps `OtaType` to `OtaFirmwareType` for mainboard types.

### UDream2 OTA Types

- **Mainboard:** mainboard, footrest, leftControlPanel, rightControlPanel
- **CDC:** btcdc, moodLight, audio

## OtaViewModel

**File:** `lib/features/ota/ota_viewmodel.dart`

**Provider:** `@riverpod class OtaViewModel`

### State: `OtaViewState`

```dart
class OtaViewState {
  OtaState otaState;
  OtaType otaType;
  String fileName;
  List<int> otaData;
}
```

### Methods

```dart
selectFile(OtaType type)     // Opens file picker, loads binary data
removeFile()                 // Clears selected file
startOtaUpgrade()            // Dispatches to mainboard or CDC OTA
```

### OTA Type Routing

```dart
// Mainboard types → startMainboardOtaUpgrade()
mainboard, footrest, leftControlPanel, rightControlPanel

// CDC type → startCdcOtaUpgrade()
btcdc

// Not yet implemented
moodLight, audio
```

---

## Download Programs

### Overview

Massage programs can be downloaded to specific slots on the device. Each slot holds one program. Programs are .dat files transferred over BLE.

### Download Program Flow

```
1. downloadProgram(slotID, programData)
2. startDownloadProgram command (slot ID, data size)
3. downloadProgramDataTransfer(slotID, .dat data) — chunked transfer
4. end command — Signal transfer complete
5. verify — Device validates program data
```

### Remove Program Flow

```
1. removeProgram(slotID)
2. deleteDownloadedProgram(slotID)
3. getAllStatus — Refresh slot status
```

### DownloadProgramsConfig

**File:** `lib/configs/product_config/features/download_programs_config.dart`

```dart
class DownloadProgramsConfig extends FeatureConfig {
  List<OsimMassageProgram> programs;
  bool get isSupported;  // true if programs not empty
}
```

### Download Program Types

| Type | Description |
|------|-------------|
| Auto | Standard auto massage programs |
| Specialty | Specialized massage programs |
| Sleep | Sleep-focused relaxation programs |
| Mini | Short duration programs |
| Filler | Gap-filling programs in sequences |
| Cooldown | Post-massage cooldown programs |

### Command Flow

```
DownloadViewModel → MassageController
  → builds List<CommandToMainboard/OsimCommand>
  → deviceController.startDownloadProgram(commands)
  → commands queued in _downloadCommands queue
  → data transferred via file download BLE service
```

---

## OTA Controller Methods

```dart
startMainboardOtaUpgrade(List<int> mainboardOtaData, OtaFirmwareType type)
startCdcOtaUpgrade(List<int> cdcOtaData)
clearOtaData()
updateState(OtaState newState)
updateStateWithMainboardPackageNumber(OtaState state)
updateStateWithCdcPackageNumber(OtaState state)
setErrorState()
```

---

## Key File Paths

| Purpose | Path |
|---------|------|
| OTA controller | `lib/controllers/ota/ota_controller.dart` |
| OTA viewmodel | `lib/features/ota/ota_viewmodel.dart` |
| OTA config | `lib/configs/product_config/features/ota_config.dart` |
| OTA page UI | `lib/features/ota/` |
| Download programs config | `lib/configs/product_config/features/download_programs_config.dart` |
| Download programs UI | `lib/features/download_programs/` |
| File download BLE service | UUIDs in product services files |
