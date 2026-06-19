# 02 — BLE Connection

## Overview

BLE communication uses `flutter_blue_plus` wrapped by the `ble_services` shared package. The connection flow goes: scan → discover → connect → init → idle.

## BLE Package Structure

**Shared package:** `../../shared/ble_services/`

Key abstractions:
- `BleProductService` — Defines a BLE service with type, UUID, and characteristics
- `BleProductCharacteristic` — UUID + properties (read, write, notify)
- `BleProductCharProperties` enum — `read`, `write`, `notify`
- `BleProductServiceType` enum — Identifies service purpose
- `IBleService` — Interface for BLE operations (scan, connect, write, subscribe)

## Scanning

**Entry point:** `HomePage` → `HomeViewModel.startScan()`

### Scan Flow

1. User opens app → `HomePage` displays
2. `HomeViewModel` calls `BleService3.scanList()`
3. Scan filters by `searchNames` from product config (e.g., `['uDream.AI']` for uDream2)
4. Scan timeout: 30 seconds
5. Discovered devices appear in list as `BleDevice` objects

### Scan States

- **Active scan** — Actively scanning for BLE devices
- **Background scan** — Passive listening after initial scan
- **Sleep scan** — Low-power scan state

### Device Discovery

Devices are matched by name against `ProductConfig.searchNames`:
- uDream2 / uDream2S: `['uDream.AI']`
- uDiva5: `['uDiva.5']`
- uDivineV3: `['uDivine.V3']`

## Connection Flow

1. User taps discovered device in list
2. `HomeViewModel` stops BLE scan
3. `ProductProvider` determines `ProductType` from device name
4. Creates `BleProduct` instance with device reference
5. Navigates to `PairingPage`
6. `PairingViewModel` initiates connection

### PairingViewModel

**File:** `lib/features/pairing/pairing_viewmodel.dart`

```dart
// On init:
deviceController.connect()

// Listens to pairingStateNotifierProvider:
PairingState.idle     → Sets device controller, navigates to dashboard
PairingState.notConnected → Pops navigation (connection failed)
```

## Connection State Machine

**File:** `lib/controllers/pairing_state.dart`

```
notConnected → connecting (15s timeout) → connected → init (45s timeout) → idle
```

### PairingState Enum

```dart
enum PairingState { notConnected, connecting, init, idle }
```

- `notConnected` — No BLE connection
- `connecting` — Connection in progress (15s timeout)
- `init` — Connected, running initialization commands (45s timeout)
- `idle` — Ready for user commands

### Initialization Commands (during `init` state)

1. `allKeyOff` — Reset all active operations
2. `getFirmwareVersions` — Query all firmware versions
3. `getDownloadProgramsStatus` — Check downloaded program slots
4. `moodLightControl` — Initialize mood light state
5. `getMainboardStatus` — Get current motor/chair status

## BLE Service & Characteristic UUIDs

### uDream2 / uDream2S Services

**File:** `lib/configs/products/udream2_services.dart`

#### App2Mainboard Service
- **Service UUID:** `0000cdc1-0000-1000-8000-00805f9b34fb`
- **Write Characteristic:** `0000ac10-0000-1000-8000-00805f9b34fb`
- **Notify Characteristic:** `0000ca11-0000-1000-8000-00805f9b34fb`
- **Purpose:** Mainboard commands (massage, chair, aroma, motor usage)

#### DeviceInfo Service
- **Service UUID:** `0000180a-0000-1000-8000-00805f9b34fb`
- **Write Characteristic:** `00002a25-0000-1000-8000-00805f9b34fb`
- **Read Characteristic:** `00002a26-0000-1000-8000-00805f9b34fb`
- **Purpose:** Read device firmware version info

#### CDC Service
- **Service UUID:** `0000cdc2-0000-1000-8000-00805f9b34fb`
- **Write Characteristic:** `0000ac20-0000-1000-8000-00805f9b34fb`
- **Notify Characteristic:** `0000ca21-0000-1000-8000-00805f9b34fb`
- **Purpose:** CDC commands (mood light, music, NFC, CDC OTA)

#### File Download Service
- **Service UUID:** `0000cdc4-0000-1000-8000-00805f9b34fb`
- **Write Characteristic:** `0000ac40-0000-1000-8000-00805f9b34fb`
- **Notify Characteristic:** `0000ca41-0000-1000-8000-00805f9b34fb`
- **Purpose:** Large file transfers (OTA data, download programs)

## BLE Product Model

**File:** `lib/models/ble_product.dart`

```dart
class BleProduct extends BaseBleProduct {
  VoidCallback? onDisconnected;
  Version cdcVersion;  // Reads from deviceInfo service

  Future<bool> connect({int mtu = 512});  // MTU negotiation (512 bytes Android)
  Future<void> disconnect();
  Version readVersion();  // Parses "XX.XX.XX" format from raw bytes
}
```

### MTU Negotiation

- Default requested MTU: 512 bytes
- Primarily affects Android (iOS negotiates automatically)
- Larger MTU allows bigger BLE packets per write

## Disconnection Handling

- `BleProduct.onDisconnected` callback triggers when BLE connection drops
- Device controller transitions to `notConnected` state
- `PairingState.notConnected` triggers navigation back to home
- All command queues are cleared on disconnect

## Key File Paths

| Purpose | Path |
|---------|------|
| Home page (scan UI) | `lib/features/home/` |
| Pairing viewmodel | `lib/features/pairing/pairing_viewmodel.dart` |
| Pairing state | `lib/controllers/pairing_state.dart` |
| BLE product model | `lib/models/ble_product.dart` |
| UDream2 BLE services | `lib/configs/products/udream2_services.dart` |
| ble_services package | `../../shared/ble_services/` |
| Product config (searchNames) | `lib/configs/product_config.dart` |
