# Service & Repository

## Overview

The data layer of osim_bluetooth consists of three components: **BleService** (thin flutter_blue_plus wrapper), **BleRepository** (single source of truth for all BLE state), and **BleDeviceMapper** (DTO-to-domain converter). Together they provide caching, connection lifecycle management, reactive streams, and retry logic — isolating consuming code from raw BLE complexity.

## BleService (174 lines)

**File:** `lib/services/ble_service.dart`

A final class that directly wraps flutter_blue_plus. Every method returns DTOs (`FBPEntity`) or raw flutter_blue_plus types — never domain models. This is the lowest abstraction layer.

### Key Methods

| Method | Returns | Purpose |
|--------|---------|---------|
| `adapterStateStream` | `Stream<BluetoothAdapterState>` | Phone bluetooth on/off state |
| `adapterStateNow` | `BluetoothAdapterState` | Current adapter state |
| `scanDevices()` | void (results via stream) | Start scan with name/keyword filters |
| `stopScan()` | `Future<void>` | Stop active scan |
| `connect(FBPEntity, mtuSize?)` | `Future<void>` | Connect with optional MTU |
| `disconnect(FBPEntity)` | `Future<void>` | Disconnect device |
| `discoverServices(FBPEntity)` | `Future<List<BluetoothService>>` | GATT service discovery |
| `readCharacteristic(char)` | `Future<List<int>>` | Read with property validation |
| `writeCharacteristic(char, data)` | `Future<void>` | Write or writeWithoutResponse |
| `subscribeToNotifications(char)` | `Future<Stream<List<int>>>` | Subscribe to notifications/indications |
| `observeConnectionState(FBPEntity)` | `Stream<BluetoothConnectionState>` | Connection state changes |
| `requestMtu(FBPEntity, size)` | `Future<int>` | Request MTU (Android only) |
| `readRssi(FBPEntity)` | `Future<int>` | Read signal strength |

### Scan Filtering

`scanDevices()` accepts:
- `searchKeywords` — filter by partial name match
- `searchNames` — filter by exact name match
- Deduplicates results by device ID

## BleRepository (653 lines)

**File:** `lib/repository/ble_repository.dart`

The central hub. All BLE operations flow through here. It caches device state, manages connection lifecycle, handles unexpected disconnections, and exposes reactive streams for UI consumption.

### Internal State (Caches)

```dart
final Map<String, FBPEntity> _scannedFbpDevices;     // Scan result cache
final Map<String, FBPEntity> _fbpDevices;             // Connected raw entities
final Map<String, BleDeviceModel> _bleDevices;        // Connected domain models
final Map<String, Timer> _rssiMonitors;               // RSSI polling timers
final Map<String, StreamSubscription> _unexpectedDisconnectionSubscription;
```

### Reactive Streams

| Stream | Type | Purpose |
|--------|------|---------|
| `phoneBluetoothState` | `Stream<DeviceBluetoothState>` | Phone adapter state (mapped from FBP enum) |
| `scanResults` | `Stream<List<BleDeviceModel>>` | Scanned devices (mapped via BleDeviceMapper) |
| `scanningState` | `Stream<bool>` | Whether scan is active |
| `connectedDevicesStream` | `Stream<Map<String, BleDeviceModel>>` | Connected devices map |

### Connection Lifecycle

**`scanAndConnect()`** — Combined scan + connect:
1. Start scan with filters
2. Wait for target device (by name/keyword)
3. Stop scan
4. Call `_connect()`

**`_connect()`** — Internal connect with retry:
1. Attempt connection (up to 5 retries)
2. On success: discover services, map to domain model, cache
3. Start RSSI monitoring (periodic timer)
4. Subscribe to unexpected disconnection events
5. Log all operations via BleLogger

**`disconnect()`** — Cleanup:
1. Cancel RSSI monitor
2. Cancel disconnect subscription
3. Remove from caches
4. Call BleService.disconnect()

### GATT Operations

All operations look up the device from cache, delegate to BleService, and log via BleLogger:

| Method | Purpose |
|--------|---------|
| `readCharacteristic(deviceId, serviceUuid, charUuid)` | Read by UUIDs |
| `writeCharacteristic(deviceId, serviceUuid, charUuid, data)` | Write with logging |
| `subscribeToNotifications(deviceId, serviceUuid, charUuid)` | Subscribe with stream return |
| `discoverServices(FBPEntity)` | Discover and map characteristics |
| `requestMtu(deviceId, size)` | MTU request (iOS returns current, Android requests) |

### Logging Integration

Repository injects BleLogger and calls it for all operations:
- `logWriteEvent()` — write attempt/success/failure
- `logNotificationReceived()` — incoming notification data
- `logResponseDiff()` — byte-level changes
- `logCustomEvent()` — arbitrary events
- `logDisconnectReason()` — disconnect cause

### Lifecycle

Implements `WidgetsBindingObserver` to handle app foreground/background transitions. Calls `dispose()` to clean up all subscriptions, timers, and streams.

## BleDeviceMapper (53 lines)

**File:** `lib/repository/mappers/ble_device_mapper.dart`

An abstract final class (stateless) that converts between DTOs and domain models.

### Key Methods

```dart
static BleDeviceModel toBleDeviceModel(FBPEntity entity)
```

Converts `FBPEntity` → `BleDeviceModel`:
- Maps device ID, name, timestamp, connection state
- Categorizes characteristics by property into `{read: [...], write: [...], notify: [...]}`
- Filters characteristics by `BluetoothCharacteristicProperties` (isRead, isWrite, isWriteWithoutResponse, isNotify, isIndicate)

```dart
static List<BleDeviceModel> toBleDeviceModelList(List<FBPEntity> entities)
```

Batch conversion helper.

## Data Flow

```
flutter_blue_plus → BleService (raw FBP types)
    → FBPEntity (DTO)
    → BleDeviceMapper
    → BleDeviceModel (domain)
    → BleRepository cache
    → Stream to UI/Profile
```

## Common Patterns

### Accessing connected device state

```dart
// Subscribe to connection changes
repo.connectedDevicesStream.listen((devices) {
  final myDevice = devices['device-id'];
  // React to connection state
});

// Get current snapshot
final connected = repo.connectedDevices;
```

### Scan + connect flow

```dart
await repo.scanAndConnect(
  searchNames: ['uDream.AI'],
  mtuSize: 512,
);
```
