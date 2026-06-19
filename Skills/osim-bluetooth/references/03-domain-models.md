# Domain Models

## Overview

The domain layer contains pure business models with no external dependencies. All models that cross layer boundaries live here — from the core BleDeviceModel representing a connected device, to enums classifying signal quality and bluetooth state. DTOs (FBPEntity, BleByteDiff) live in `dto/` but are closely related and documented here.

## BleDeviceModel (80 lines)

**File:** `lib/domain/models/ble_device_model.dart`

The core domain entity representing a BLE device. Freezed-generated for immutability and copyWith support.

### Fields

| Field | Type | Purpose |
|-------|------|---------|
| `id` | `String` | Device MAC address or UUID |
| `name` | `String` | Display name |
| `lastScanTimeStamp` | `DateTime?` | When device was last scanned |
| `isConnected` | `bool` | Connection state |
| `chars` | `Map<BleDeviceCharType, List<BleDeviceCharacteristic>>` | Characteristics grouped by type |
| `rssi` | `int?` | Signal strength (nullable) |
| `roundTripRule` | `RoundTripRule?` | Optional command/response matching config |

### Key Methods

```dart
BleDeviceCharacteristic? findCharByUuid(String uuid, {BleDeviceCharType? type})
```
Looks up a characteristic by normalized UUID. Optionally filters by type (read/write/notify). Searches across all characteristic types if no type specified.

### RoundTripRule

A configuration class for matching BLE command bytes to their expected response:

```dart
class RoundTripRule {
  final CommandIdExtractor commandIdExtractor;  // Function: List<int> → String
  final CommandIdExtractor responseIdExtractor;
}
```

Used by BleProfile.writeWithRetries() to correlate writes with their ACK responses.

## BleDeviceCharacteristic (11 lines)

**File:** `lib/domain/models/ble_device_characteristic.dart`

Simple immutable model for a single GATT characteristic.

```dart
final class BleDeviceCharacteristic {
  final String uuid;
  final BluetoothCharacteristic rawCharacteristic;
}
```

### BleDeviceCharType Enum

```dart
enum BleDeviceCharType { read, write, notify }
```

Used as keys in BleDeviceModel.chars map. A characteristic can appear under multiple types if it supports multiple properties.

## BleWriteEvent (36 lines)

**File:** `lib/domain/models/ble_write_event.dart`

Freezed model tracking BLE write operation telemetry.

### Fields

| Field | Type | Purpose |
|-------|------|---------|
| `deviceID` | `String` | Target device |
| `charUuid` | `String` | Target characteristic UUID |
| `data` | `List<int>` | Bytes being written |
| `expectResponse` | `bool` | Whether ACK is expected |
| `status` | `WriteEventStatus` | Current status |
| `attempt` | `int` | Current retry attempt |
| `maxRetries` | `int` | Maximum retry count |
| `reason` | `String?` | Error/warning details |

### WriteEventStatus Enum

```dart
enum WriteEventStatus { attempt, warning, error }
```

- `attempt` — Write initiated
- `warning` — Retryable issue (timeout, no ACK)
- `error` — Fatal failure (max retries exceeded)

## DeviceBluetoothState (26 lines)

**File:** `lib/domain/models/device_bluetooth_state.dart`

Enum representing the phone's Bluetooth adapter state. Mapped from flutter_blue_plus's `BluetoothAdapterState`.

```dart
enum DeviceBluetoothState {
  unknown,
  unavailable,
  unauthorized,
  turningOn,
  on,
  turningOff,
  off,
}
```

Used by `BleRepository.phoneBluetoothState` stream.

## RssiQuality (46 lines)

**File:** `lib/domain/models/rssi_quality.dart`

Enum classifying RSSI signal strength into human-readable quality levels.

| Quality | dBm Range | Label |
|---------|-----------|-------|
| `excellent` | > -50 | Excellent |
| `good` | -67 to -51 | Good |
| `fair` | -75 to -68 | Fair |
| `weak` | -85 to -76 | Weak |
| `veryWeak` | < -85 | Very Weak |
| `unknown` | null | Unknown |

### Factory Method

```dart
static RssiQuality fromRssi(int? rssi)
```

Converts a raw RSSI integer to the appropriate quality level.

## FBPEntity (DTO — 44 lines)

**File:** `lib/dto/flutter_blue_plus/flutter_blue_plus_entity.dart`

Freezed DTO wrapping raw flutter_blue_plus types. Acts as the anti-corruption layer between the external library and the domain.

### Fields

| Field | Type | Purpose |
|-------|------|---------|
| `id` | `String` | Device remoteId.str |
| `name` | `String` | platformName or advName |
| `rawDevice` | `BluetoothDevice` | Raw FBP device reference |
| `rssi` | `int?` | Signal strength |
| `services` | `List<BluetoothService>` | Discovered services |
| `characteristics` | `Map<Guid, BluetoothCharacteristic>` | Quick UUID lookup |
| `timestamp` | `DateTime` | Last scan time |

### Factory

```dart
factory FBPEntity.fromScanResult(ScanResult result)
```
- Prefers `platformName`, falls back to `advName`, defaults to "Unknown"
- Captures RSSI and timestamp
- Services and characteristics are empty initially (populated after discovery)

## BleByteDiff (DTO — 17 lines)

**File:** `lib/dto/state_diff/ble_byte_diff.dart`

Simple immutable record of a single byte-level change in a BLE response.

```dart
final class BleByteDiff {
  final int index;  // Byte position
  final int prev;   // Previous value
  final int curr;   // Current value
}
```

`toString()` formats as: `"Byte 83: 0x1A -> 0x2B"`

Produced by `BleResponseDiffer`, consumed by `BleDiffInterpreter`.
