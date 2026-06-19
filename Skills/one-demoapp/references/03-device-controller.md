# 03 — Device Controller

## Overview

The device controller is the central orchestrator for all BLE communication. It manages a finite state machine that governs which operations are allowed, and a priority-based command queue system that ensures commands are sent in the correct order.

## Abstract Interface: `DeviceController`

**File:** `lib/controllers/device_controller.dart`

```dart
abstract class DeviceController<T> extends StateNotifier<T> {
  BaseBleProduct ble;
  ProductType productType;
  bool isReady;
  KeyCommand? latestCommand;
  Stream<String> loggerStream;

  // Connection
  void connect();
  void disconnect();

  // Massage
  void sendPriorityCommand(CommandToMainboard);
  void startMassage(List<CommandToMainboard>);
  void pauseMassage();
  void resumeMassage();
  void stopMassage();
  void adjustMassageSetting(List<CommandToMainboard>);
  void startDownloadProgram(List<CommandToMainboard>);

  // Chair / Shoulder
  void startChairAdjustment(CommandToMainboard);
  void stopChairAdjustment();
  void startDetectShoulderPosition();
  void stopDetectShoulderPosition();
  void setShoulderPositionOnly(ShoulderPosition);
  void setAndMoveShoulderPosition(ShoulderPosition);
  void clearShoulderPositionDetectedFlag();

  // Features
  void adjustMoodLight(List<CommandToCdc>);
  void adjustScent(List<CommandToMainboard>);
  void adjustMusic(List<CommandToCdc>);
  void adjustReadNfc(List<CommandToCdc>);
  void adjustWriteNfc(List<CommandToCdc>);
  void adjustMotorUsage(List<CommandToMainboard>);

  // OTA
  void startMainboardOtaUpgrade(OtaFirmwareType, List<CommandToMainboard>);
  void cancelMainboardOtaUpgrade(CommandToMainboard);
  void startCdcOtaUpgrade(List<CommandToCdc>);
  void cancelCdcOtaUpgrade(CommandToCdc);

  // Testing
  void startTestMode(List<CommandToMainboard>);
  void stopTestMode(List<CommandToMainboard>);
  void runOneOffCommands(List<OsimCommand>);
}
```

**Provider:** `deviceControllerProvider: StateProvider<DeviceController?>`

## Controller Implementations

| Product   | Controller Class      | File |
|-----------|-----------------------|------|
| uDream2   | `UDream2Controller`   | `lib/controllers/udream2/udream2_controller.dart` |
| uDream2S  | `UDream2Controller`   | Same (shared with uDream2) |
| uDiva5    | `UDiva5Controller`    | `lib/controllers/udiva5/udiva5_controller.dart` |
| uDivineV3 | `UDivineV3Controller` | `lib/controllers/udivinev3/udivinev3_controller.dart` |

## State Machine (UDream2Controller)

**File:** `lib/controllers/udream2/udream2_controller.dart`

### States (18 total)

```
notConnected ─→ connecting ─→ init ─→ idle
                                        │
                    ┌───────────────────┤
                    ▼                   ▼
              startMassage    chairAdjustment
                    │         detectShoulderPosition
                    ▼         moodLightAdjust
        massageSettingAdjustment  scentAdjust
                    │         musicAdjust
               ┌────┤         nfcWrite
               ▼    ▼         motorUsage
        pauseMassage stoppingMassage   mainboardOtaUpgrade
                                       cdcOtaUpgrade
                                       programDownload
                                       testMode
```

### State Enum Values

`notConnected`, `connecting`, `init`, `idle`, `startMassage`, `massageSettingAdjustment`, `pauseMassage`, `stoppingMassage`, `programDownload`, `chairAdjustment`, `detectShoulderPosition`, `moodLightAdjust`, `scentAdjust`, `musicAdjust`, `nfcWrite`, `motorUsage`, `mainboardOtaUpgrade`, `cdcOtaUpgrade`, `testMode`

### Key State Transitions

| From State | Event | To State |
|-----------|-------|----------|
| `notConnected` | connecting | `connecting` |
| `connecting` | connected | `init` |
| `connecting` | connectionFailed | `notConnected` |
| `init` | initDone | `idle` |
| `init` | disconnected | `notConnected` |
| `idle` | startMassage | `startMassage` |
| `idle` | startChairAdjustment | `chairAdjustment` |
| `idle` | startMoodLightAdjustment | `moodLightAdjust` |
| `idle` | startMainboardOtaUpgrade | `mainboardOtaUpgrade` |
| `idle` | cdcOtaUpgradeStart | `cdcOtaUpgrade` |
| `idle` | disconnected | `notConnected` |
| `startMassage` | massageRunning | `massageSettingAdjustment` |
| `startMassage` | timeout | `idle` |
| `massageSettingAdjustment` | stopMassage | `stoppingMassage` |
| `massageSettingAdjustment` | pauseMassage | `pauseMassage` |
| `pauseMassage` | startMassage | `startMassage` |
| `pauseMassage` | timeout | `stoppingMassage` |
| `stoppingMassage` | massageStopped | `idle` |
| Any state | disconnected | `notConnected` |

## Command Queue System

### 16 Priority-Ordered Queues

| Priority | Queue Name | Command Type | Purpose |
|----------|-----------|-------------|---------|
| 1 | `_initCommands` | `OsimCommand` | Initialization sequence |
| 2 | `_priorityCommands` | `CommandToMainboard` | High-priority overrides |
| 3 | `_startMassageCommands` | `CommandToMainboard` | Massage start sequence |
| 4 | `_massageSettingCommands` | `CommandToMainboard` | Massage adjustments |
| 5 | `_shoulderDetectionCommands` | `CommandToMainboard` | Shoulder position detection |
| 6 | `_chairAdjustCommands` | `CommandToMainboard` | Chair movement |
| 7 | `_downloadCommands` | `OsimCommand` | Program downloads |
| 8 | `_moodLightCommands` | `CommandToCdc` | Mood light control |
| 9 | `_scentCommands` | `CommandToMainboard` | Aroma control |
| 10 | `_musicCommands` | `CommandToCdc` | Music/equalizer control |
| 11 | `_nfcWriteCommands` | `CommandToCdc` | NFC operations |
| 12 | `_motorUsageCommands` | `CommandToMainboard` | Motor usage queries |
| 13 | `_testModeCommands` | `CommandToMainboard` | Testing mode |
| 14 | `_mainboardOtaUpgradeCommands` | `CommandToMainboard` | Mainboard firmware OTA |
| 15 | `_cdcOtaUpgradeCommands` | `CommandToCdc` | CDC firmware OTA |
| 16 | `_oneOffCommands` | `OsimCommand` | One-time commands |

### Execution Loop

The controller runs `_executeLoop()` at **10Hz** (100ms interval):
1. Iterates through queues in priority order (1→16)
2. Dequeues and sends the first command from the highest priority non-empty queue
3. Waits for ACK before processing the next command
4. State machine transitions based on queue being processed

### Command Types

```dart
// Mainboard commands (massage, chair, aroma, motor, mainboard OTA)
class CommandToMainboard {
  List<int> bytes;  // Built via OsimMainboardProtocol
}

// CDC commands (mood light, music, NFC, CDC OTA)
class CommandToCdc {
  List<int> bytes;  // Built via OsimCdcProtocol
}
```

## BLE Write Flow

1. Command dequeued from priority queue
2. `command.bytes` → `writeHexCommand()` on appropriate BLE characteristic
3. Wait for ACK on `replyStream` (500ms timeout)
4. If no ACK → retry or throw `BleNoResponseException`
5. Process reply data

### Large Data Transfers

- Data split into **500-byte chunks**
- **50ms delay** between chunks
- Used for OTA firmware data, download program data
- File download service has dedicated characteristic

## RX Processing

### BleRxProcessor

Separates incoming BLE data into two streams:

1. **Replies** — Direct responses to commands (matched by command ID)
2. **Auto Status Reports** — Unsolicited status updates from device

### RX Processors in UDream2Controller

- `_appToMbServiceRxProcessor` — Monitors mainboard service notify characteristic, routes motor status, massage settings, shoulder detection data
- `_fileDownloadServiceRxProcessor` — Handles file download data (OTA chunks, program data)
- `_cdcServiceRxProcessor` — Processes CDC service data (mood light status, NFC responses, music status)

## CDC Retry Mechanism

CDC commands have a retry mechanism for reliability:
- If CDC command fails, it is retried automatically
- Retry count is configurable
- Used primarily for mood light and music commands

## Timeouts

| Operation | Timeout | Behavior |
|-----------|---------|----------|
| BLE write ACK | 500ms | Retry or throw `BleNoResponseException` |
| Connect | 15s | Transition to `notConnected` |
| Init | 45s | Transition to `notConnected` |
| Massage start | 15s | Transition back to `idle` |

## Exception Types

- `BleNotOnException` — Bluetooth is not enabled
- `BleNoResponseException` — No ACK received within timeout
- `BleWriteException` — Write to BLE characteristic failed

## Status Subscribers

The device controller manages status subscriber notifiers that update on incoming auto status reports:

- `motorStatusDataNotifierProvider` — Motor positions, limits, directions, flags
- `massageSettingDataNotifierProvider` — Current massage program settings
- `shoulderPositionNotifier` — Shoulder detection status
- `testModeNotifier` — Test mode status

### MotorStatusData Key Properties

```dart
int massageProgramId;
bool isPaused;
Duration massagePassTime;
bool isShoulderDetected;
bool isShoulderInSearchingStatus;
bool isTestModeOn, isAirbagTestModeOn;
// Backrest, footrest, roof direction/limit flags
// Position reached flags (ZeroGravity, Comfort, Upright)
```

## Key File Paths

| Purpose | Path |
|---------|------|
| Device controller interface | `lib/controllers/device_controller.dart` |
| UDream2 controller | `lib/controllers/udream2/udream2_controller.dart` |
| UDiva5 controller | `lib/controllers/udiva5/udiva5_controller.dart` |
| UDivineV3 controller | `lib/controllers/udivinev3/udivinev3_controller.dart` |
| Pairing state | `lib/controllers/pairing_state.dart` |
| state_machine package | `../../shared/state_machine/` |
| osim_commands package | `../../shared/osim_commands/` |
