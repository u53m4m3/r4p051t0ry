# Logging & Exceptions

## Overview

osim_bluetooth includes a comprehensive logging system (BleLogger at 686 lines is the largest file in the package) and a structured exception hierarchy. Together they provide full observability into BLE operations — every scan, connection, read, write, and notification is logged with timestamps, device context, and structured formatting. The exception system gives callers specific error types to catch and handle appropriately.

## BleLogger (686 lines)

**File:** `lib/logger/ble_logger.dart`

A final class providing structured logging with dual output (console + file), optional encryption, and session metrics tracking.

### Initialization

```dart
Future<void> init({
  String? logFilePath,
  Codec<String, String>? encryptor,
})
```

- Sets up logger with multi-output (console + file)
- Optional file persistence via FileLogOutput
- Optional encryption codec for sensitive log data
- Logs platform info on init (OS, device model, app version)

### Log Format

```
[TIMESTAMP] | [LEVEL] | [DEVICE_ID] | [ACTION] | [DETAILS]
```

### Log Categories

#### Phone Bluetooth State
| Method | Purpose |
|--------|---------|
| `logPhoneBluetoothStateChange(state)` | Adapter state transitions (on/off/unauthorized) |

#### App Lifecycle
| Method | Purpose |
|--------|---------|
| `logAppForeground()` | App resumed to foreground |
| `logAppBackground()` | App went to background |
| `logCustomEvent(event, details)` | Arbitrary custom events |

#### Scanning (5 methods)
| Method | Purpose |
|--------|---------|
| `logScanStart(keywords, names)` | Scan initiated with filters |
| `logScanResult(deviceId, name, rssi)` | Device found during scan |
| `logTargetDeviceFound(deviceId, name)` | Target device matched |
| `logScanStop()` | Scan ended |
| `logScanError(error)` | Scan failed |

#### Caching
| Method | Purpose |
|--------|---------|
| `logCachedDeviceNotFound(deviceId)` | Device missing from internal cache |

#### Connection/Disconnection (7 methods)
| Method | Purpose |
|--------|---------|
| `logConnecting(deviceId, attempt)` | Connection attempt with retry count |
| `logConnected(deviceId, duration)` | Successful connection with elapsed time |
| `logConnectionFailed(deviceId, error)` | Max retries exceeded |
| `logDisconnect(deviceId, expected)` | Disconnect (expected vs unexpected) |
| `logDisconnectReason(deviceId, reason)` | Reason for disconnect |
| `logDisconnectFailed(deviceId, error)` | Disconnect operation error |
| `logConnectedDevices(devices)` | Current connected device list |

#### Service Discovery (4 methods)
| Method | Purpose |
|--------|---------|
| `logServiceDiscoveryStart(deviceId)` | Starting GATT discovery |
| `logServicesDiscovered(deviceId, services)` | Found services with UUIDs |
| `logServiceDiscoveryFailed(deviceId, error)` | Discovery failed |
| `logProfileServiceNotFound(serviceUuid)` | Expected service missing |
| `logProfileCharsNotFound(charUuid)` | Expected characteristic missing |
| `logServiceMappingSuccess()` | All profile characteristics matched |

#### GATT Operations (7 methods)
| Method | Purpose |
|--------|---------|
| `logReadSuccess(deviceId, charUuid, value)` | Read completed with data |
| `logReadError(deviceId, charUuid, error)` | Read failed |
| `logWriteAttempt(deviceId, charUuid, data, attempt)` | Write attempt with retry count |
| `logWriteWarning(deviceId, charUuid, reason)` | Write issue (retryable) |
| `logWriteError(deviceId, charUuid, error)` | Write failed |
| `logNotifySuccess(deviceId, charUuid)` | Notification subscription enabled |
| `logNotifyError(deviceId, charUuid, error)` | Subscription failed |

#### Notification Data
| Method | Purpose |
|--------|---------|
| `logNotificationReceived(deviceId, charUuid, data)` | Incoming notification bytes |
| `logByteDiff(deviceId, diffs)` | Protocol byte-level changes |

#### MTU
| Method | Purpose |
|--------|---------|
| `logMtuChanged(deviceId, mtu)` | MTU updated |
| `logMtuChangeFailed(deviceId, error)` | MTU request failed |

#### Speaker (A2DP)
| Method | Purpose |
|--------|---------|
| `enableA2dpLogging()` | Stream-based speaker monitoring |

#### Session Metrics
| Method | Purpose |
|--------|---------|
| `logSessionConnectionMetrics()` | Attempts/successes/rate per device |
| `logSessionConnectionTimeMetrics()` | Average connection time per device |
| `logRSSI(deviceId, rssi)` | Periodic RSSI value |

### Internal Metric Tracking

```dart
Map<String, String> _deviceNames;           // device ID → name
Map<String, int> _sessionConnectionAttempts; // attempts per device
Map<String, int> _sessionConnectionSuccesses; // successes per device
Map<String, List<Duration>> _sessionConnectionTimes; // durations per device
DateTime? _connectStartTime;                 // current connection attempt start
```

### File Management

| Method | Purpose |
|--------|---------|
| `getLogContent()` | Retrieve file logs (decrypted if encryption enabled) |
| `clearLogFile()` | Wipe log file contents |
| `resetMetrics()` | Clear all metric maps |
| `dispose()` | Close logger and file output |

### Helpers

- `_ts()` — Timestamp formatting with optional date
- `_shortUuid(uuid)` — Abbreviate UUID for readable logs (first 8 chars)
- `_log(level, deviceId, action, details)` — Central log writer with encryption support

## BleLifecycleLogger (67 lines)

**File:** `lib/logger/ble_lifecycle_logger.dart`

A cross-cutting observer that monitors Flutter app lifecycle transitions and logs them via BleLogger.

```dart
final class BleLifecycleLogger implements WidgetsBindingObserver {
  BleLifecycleLogger(BleLogger bleLogger);
}
```

### Behavior

- Registers as `WidgetsBindingObserver` on construction
- `didChangeAppLifecycleState()` detects:
  - **Foreground:** resumed from background states → `bleLogger.logAppForeground()`
  - **Background:** paused/hidden/detached → `bleLogger.logAppBackground()`
- Tracks `_currentAppState` to detect transition direction
- `dispose()` removes observer

## Exception Hierarchy

### Base Exception

**File:** `lib/exceptions/base/ble_exception.dart` (9 lines)

```dart
abstract base class BleException implements Exception {
  final String message;
  String toString() => message;
}
```

All BLE exceptions extend this. Provides a consistent interface for error handling.

### Device Exceptions (32 lines)

**File:** `lib/exceptions/ble_device_exceptions.dart`

Domain-level exceptions thrown by BleRepository and BleProfile:

| Exception | When Thrown |
|-----------|------------|
| `BleDeviceNotFoundException` | Device not found during scan |
| `BleDeviceCacheException` | Device not in internal cache |
| `BleDeviceConnectionException` | Connection or disconnect failed |
| `BleDeviceNotConnectedException` | Operation on disconnected device |
| `BleDeviceMTUException` | MTU request failed |
| `BleDeviceCharacterException` | Characteristic UUID not found or invalid |

### Flutter Blue Plus Exceptions (50 lines)

**File:** `lib/exceptions/flutter_blue_plus_exceptions.dart`

Service-level exceptions wrapping raw flutter_blue_plus errors:

| Exception | When Thrown |
|-----------|------------|
| `FBPPermissionException` | Bluetooth permission denied |
| `FBPScanException` | Scan operation failed |
| `FBPConnectionException` | Low-level connection failed |
| `FBPServiceDiscoveryException` | Service discovery failed |
| `FBPReadException` | Read operation failed |
| `FBPWriteException` | Write operation failed |
| `FBPNotifyException` | Notification subscription failed |
| `FBPMtuException` | MTU request failed |
| `FBPSignalException` | RSSI read failed |
| `FBPCommunicationException` | General data communication failed |

### Error Handling Pattern

```dart
try {
  await profile.writeWithRetries(
    serviceUuid: serviceUuid,
    charUuid: charUuid,
    data: commandBytes,
    expectResponse: true,
  );
} on BleDeviceNotConnectedException {
  // Device disconnected — reconnect or show error
} on BleDeviceCharacterException {
  // Characteristic not found — check profile services
} on FBPWriteException catch (e) {
  // Low-level write failed — log and retry or escalate
  logger.logWriteError(deviceId, charUuid, e);
}
```

BleService throws FBP exceptions → BleRepository catches and may rethrow as device exceptions → consuming code catches domain exceptions.
