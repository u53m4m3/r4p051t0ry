# BLE Profile

## Overview

`BleProfile` is the abstract base class that device-specific BLE communication profiles extend. At 545 lines, it's the most complex component in the package — handling the full connection lifecycle, GATT operations with retry logic, state diff streaming, and subscription management. Consuming apps create a subclass per device type (e.g., `UDream2Profile`, `UDiva5Profile`) that defines the expected services/characteristics and implements device-specific operations.

## Key Files

| File | Purpose |
|------|---------|
| `lib/domain/models/ble_profile/base/ble_profile.dart` | Abstract base class (545 lines) |
| `lib/domain/models/ble_profile/ble_profile_service.dart` | Service/characteristic definitions (46 lines) |

## IBleProduct Interface

```dart
abstract interface class IBleProduct {}
```

Empty marker interface. Device product classes implement this to be recognized as BLE products.

## BleProfile Abstract Base Class

### Constructor Parameters

```dart
BleProfile({
  required BleRepository bleRepo,
  required String cdcSn,               // Device serial number
  required List<BleProfileService> profileServices,  // Expected GATT services
  BleRespClassifier? responseClassifier,  // For state diff (defaults to NullBleRespClassifier)
  BleDiffInterpreter? diffInterpreter,    // For human-readable diffs
})
```

### Key Properties

| Property | Type | Purpose |
|----------|------|---------|
| `cdcSn` | `String` | Device serial number |
| `profileServices` | `List<BleProfileService>` | Expected GATT services |
| `cdcVersion` | `Version?` | Parsed firmware version |
| `device` | `BleDeviceModel?` | Current connected device |
| `isConnected` | `bool` | Checks repository cache for connection state |
| `connectionStream` | `Stream<bool>` | Stream of connect/disconnect events |
| `bleDiffStream` | `Stream<String>` | Human-readable byte diff interpretations |

### Connection Lifecycle

#### `connect()`

The main connection entry point. Orchestrates the full flow:

1. **Scan** — Calls `bleRepo.scanAndConnect(searchNames: [cdcSn])`
2. **Discover services** — `_discoverServices()` maps found services/characteristics to profile expectations
3. **Load protocol schema** — Reads `mainboard_response.json` asset, creates `BleDiffInterpreter`
4. **Read firmware version** — `readVersion()` parses version bytes from CDC characteristic
5. **Call `onConnected()`** — Lifecycle hook for subclass initialization

#### `_discoverServices()`

Discovers GATT services and validates against `profileServices`:
- Matches service UUIDs
- Maps characteristics to expected properties
- Logs warnings for missing services/characteristics via BleLogger

#### `disconnect()`

1. Calls `onDisconnecting()` lifecycle hook
2. Cancels all notification subscriptions
3. Calls `bleRepo.disconnect()`
4. Clears internal state

#### `dispose()`

Full teardown — cancels subscriptions, closes streams, calls disconnect if still connected.

### GATT Operations

#### `read(serviceUuid, charUuid)`

Read a characteristic value with retry:
```dart
Future<List<int>> read(String serviceUuid, String charUuid)
```
Wrapped in `_withRetry()` for resilience.

#### `write(serviceUuid, charUuid, data)`

Simple write — no ACK waiting:
```dart
Future<void> write(String serviceUuid, String charUuid, List<int> data)
```

#### `writeWithRetries(serviceUuid, charUuid, data, ...)`

The most sophisticated operation. Writes data and optionally waits for an ACK response with exponential backoff:

```dart
Future<void> writeWithRetries({
  required String serviceUuid,
  required String charUuid,
  required List<int> data,
  bool expectResponse = false,
  int maxRetries = 3,
  Duration timeout = const Duration(seconds: 2),
})
```

**Flow when `expectResponse == true`:**
1. Subscribe to notification stream
2. Write data
3. Wait for response matching `RoundTripRule` (command ID → response ID)
4. If timeout → retry with exponential backoff + jitter
5. Log each attempt/warning/error as `BleWriteEvent`

**Write Lock:** Uses `_writeLock` Completer to ensure only one write operation at a time.

#### `computeBackoffDelay(attempt, baseDelay)`

Exponential backoff with jitter:
```dart
Duration computeBackoffDelay(int attempt, Duration baseDelay)
// Returns: baseDelay * 2^attempt + random jitter (0-500ms)
```

#### `notifications(serviceUuid, charUuid)`

Subscribe to characteristic notifications:
```dart
Stream<List<int>> notifications(String serviceUuid, String charUuid)
```
- Subscribes via BleRepository
- Pipes through `BleResponseDiffer` for state diff detection
- Diff results feed into `BleDiffInterpreter` for human-readable output
- Interpreted strings are added to `bleDiffStream`

#### `requestMtuSize(size)`

Request MTU size. iOS returns current MTU (no request needed), Android sends actual request.

### Lifecycle Hooks

Override these in subclasses for device-specific initialization/cleanup:

```dart
void onConnected() {}          // Called after connect + service discovery
void onDisconnecting() {}      // Called before disconnect
```

### Internal State

| Field | Type | Purpose |
|-------|------|---------|
| `_notificationSubs` | `Map<String, StreamSubscription>` | Active notification subscriptions by char UUID |
| `_writeLock` | `Completer<void>?` | Ensures single concurrent write |
| `_responseClassifier` | `BleRespClassifier` | Response type classifier |
| `_responseDiffer` | `BleResponseDiffer` | Byte diff engine |
| `_diffInterpreter` | `BleDiffInterpreter?` | Schema-based interpreter |

### Retry Wrapper

```dart
Future<T> _withRetry<T>(Future<T> Function() operation, {int maxRetries = 3})
```

Generic retry wrapper used by `read()`. Catches exceptions and retries up to `maxRetries` times with backoff.

## BleProfileService (46 lines)

**File:** `lib/domain/models/ble_profile/ble_profile_service.dart`

Configuration models defining expected GATT services and characteristics.

### BleProfileService

```dart
final class BleProfileService {
  final String uuid;                              // Service UUID
  final List<BleProfileCharacteristic> characteristics;
}
```

### BleProfileCharacteristic

```dart
final class BleProfileCharacteristic {
  final String uuid;                    // Characteristic UUID
  final BleProfileCharProperties properties;  // Expected capability
}
```

### BleProfileCharProperties Enum

```dart
enum BleProfileCharProperties {
  readOnly,
  writeOnly,
  notifyOnly,
  readWrite,
  readNotify,
  writeNotify,
  all,
}
```

## Creating a Device Profile

```dart
// 1. Define expected services
class MyDeviceServices {
  static final mainService = BleProfileService(
    uuid: 'YOUR-SERVICE-UUID',
    characteristics: [
      BleProfileCharacteristic(
        uuid: 'WRITE-CHAR-UUID',
        properties: BleProfileCharProperties.writeOnly,
      ),
      BleProfileCharacteristic(
        uuid: 'NOTIFY-CHAR-UUID',
        properties: BleProfileCharProperties.notifyOnly,
      ),
    ],
  );
}

// 2. Create profile subclass
class MyDeviceProfile extends BleProfile {
  MyDeviceProfile(BleRepository repo, String serialNumber)
      : super(
          bleRepo: repo,
          cdcSn: serialNumber,
          profileServices: [MyDeviceServices.mainService],
          responseClassifier: OneProtocolBleRespClassifier(),
        );

  @override
  void onConnected() {
    // Device-specific initialization after connection
  }

  Future<void> sendCommand(List<int> bytes) async {
    await writeWithRetries(
      serviceUuid: MyDeviceServices.mainService.uuid,
      charUuid: 'WRITE-CHAR-UUID',
      data: bytes,
      expectResponse: true,
      maxRetries: 3,
    );
  }
}
```
