# 08 — NFC & Production Testing

## Overview

The demo app includes NFC tag management and production line testing features. NFC is used for flashing product info to chairs. Production testing provides direct motor/sensor testing for quality assurance on the assembly line.

---

## NFC

### NfcWriteController

**File:** `lib/controllers/nfc/nfc_write_controller.dart`

**Provider:** `@riverpod class NfcWriteController`

### State: `NfcWriteState`

```dart
class NfcWriteState {
  NfcTagInfo existingNfcTag;        // Current tag data on device
  NfcTagInfo overwriteNfcTag;       // New tag data to write
  NfcWriteStatus nfcWriteStatus;    // Write operation status
  bool isCommandDrivenSupported;    // Device handles NFC assembly
}
```

### NFC Operations

| Operation | Route | Description |
|-----------|-------|-------------|
| Flash NFC | `flashNfc` → FlashNfcPage | Write SN, btName, URL to NFC tag |
| Check NFC | `checkNfc` → CheckNfcPage | Verify NFC tag data |
| Scan QR Code | `scanProductQrCode` → ScanProductQRCodePage | Scan QR for product info |
| Input SN | `inputProductSN` → InputProductSNPage | Manual serial number entry |

### NFC Tag Data Format

**File:** `lib/models/nfc_tag_info.dart`

```dart
class NfcTagInfo {
  String baseUrl;
  String productSn;
  String btName;
  AppMode appMode;

  // Factories
  NfcTagInfo.fromPayload(List<int> payload)  // Parse from raw NFC bytes
  NfcTagInfo.fromString(String urlString)    // Parse from URL string

  // URI format
  Uri get nfcTagUri;
  // → https://{baseUrl}/...?productSN={productSn}&btName={btName}
}
```

### NFC Initialization

Two modes depending on device capability:
- **Command-driven** (`isCommandDrivenSupported: true`): Read complete NFC data via `OsimCdcProtocol.readNfcData` — mainboard directly handles NFC tag assembly (e.g., uDream2)
- **App-assembled** (`isCommandDrivenSupported: false`): Read product SN via `OsimCdcProtocol.getProductSN` — app assembles NFC tag data (e.g., uDivineV3)

### NFC Commands

All NFC commands use the **CDC protocol**:

```dart
deviceController.adjustWriteNfc(List<CommandToCdc>)
deviceController.adjustReadNfc(List<CommandToCdc>)
```

Commands queued in `_nfcWriteCommands` queue.

### FlashNfcViewModel

**File:** `lib/features/nfc/flash_nfc/flash_nfc_viewmodel.dart`

**Provider:** `@riverpod class FlashNfcViewModel`

State: `FlashNfcState` with comparison getters:
- `isProductNameEqual` — Existing vs new product name match
- `isProductSnEqual` — Existing vs new SN match
- `isBtNameEqual` — Existing vs new BT name match
- `isBaseUrlEqual` — Existing vs new base URL match

### NfcConfig

**File:** `lib/configs/product_config/features/nfc_config.dart`

```dart
class NfcConfig extends FeatureConfig {
  bool isCommandDrivenSupported;  // true: device handles NFC, false: app assembles
}
```

---

## Production Line Testing

### App Modes

**Controlled by:** `AppModeController`

| Mode | Server | Feature Set |
|------|--------|-------------|
| Development | `staging.services.osim-cloud.com` | Full feature access |
| Production Line | `prod.services.osim-cloud.com.cn` | Limited to testing features |

Features declare visibility via `showInDevelopmentMode` and `showInProductionLineMode` flags in `FeatureConfig`.

### Testing Mode

**Feature:** `FeatureType.testingMode`

Activates direct motor testing on the device:

```dart
deviceController.startTestMode(List<CommandToMainboard>)
deviceController.stopTestMode(List<CommandToMainboard>)
```

Commands queued in `_testModeCommands` queue.

### Production Testing Widgets

Dedicated testing widgets per body area:

| Widget | Tests |
|--------|-------|
| Back Testing | Back motor movements, roller operations |
| Seat Testing | Seat kneading motors, rollers |
| Legs Testing | Calf and foot motor operations |
| Airbags Testing | Individual airbag inflation/deflation |
| Warm Air Testing | Heating element operations |

### Airbag Testing

**Feature:** `FeatureType.airbagTesting`

Separate airbag-specific testing mode for verifying individual airbag channels.

### Program Testing

**Feature:** `FeatureType.programTesting`

Tests massage programs on the production line to verify correct program execution.

---

## Device Info Display

**Feature:** `FeatureType.deviceInfo`

Displays firmware versions and device status:
- **Firmware versions:** Roof, CDC, mainboard, left/right control panel, footrest, mood light, audio
- **Positions:** Roof position, chair position, chair angle
- **Status:** Various motor and sensor readings

## Mainboard Status Monitoring

**Route:** `mainboardStatus` → `MainboardStatusPage`

Real-time monitoring of mainboard status data including:
- Motor positions and directions
- Limit switch states
- Temperature readings
- Error flags

## Motor Usage Tracking

**Feature:** `FeatureType.motorUsage`

Tracks cumulative motor usage for maintenance scheduling:

```dart
deviceController.adjustMotorUsage(List<CommandToMainboard>)
```

Full motor list defined per product. Commands queued in `_motorUsageCommands` queue.

## ERP Integration

**Feature:** `FeatureType.erp`

Enterprise Resource Planning integration for production line data:
- Production tracking
- Quality metrics
- Device registration

## Dashboard Feature Ordering

**Route:** `reorderPanel` → `PanelReorderPage`

Users can reorder dashboard feature panels. Reorderable features determined by:

```dart
ProductConfig.reorderableFeatures({required bool isProductionLineMode})
```

Only features with `reorderable: true` in their config can be reordered.

---

## Key File Paths

| Purpose | Path |
|---------|------|
| NFC write controller | `lib/controllers/nfc/nfc_write_controller.dart` |
| NFC tag info model | `lib/models/nfc_tag_info.dart` |
| NFC config | `lib/configs/product_config/features/nfc_config.dart` |
| Flash NFC viewmodel | `lib/features/nfc/flash_nfc/flash_nfc_viewmodel.dart` |
| NFC selection page | `lib/features/nfc/nfc_selection/` |
| Flash NFC page | `lib/features/nfc/flash_nfc/` |
| Check NFC page | `lib/features/nfc/check_nfc/` |
| Scan QR page | `lib/features/nfc/scan_product_qr_code/` |
| Input SN page | `lib/features/nfc/input_product_sn/` |
| Testing mode config | `lib/configs/product_config/features/testing_mode_config.dart` |
| Airbag testing config | `lib/configs/product_config/features/airbag_testing_config.dart` |
| Motor usage config | `lib/configs/product_config/features/motor_usage_config.dart` |
| ERP config | `lib/configs/product_config/features/erp_config.dart` |
| Production testing UI | `lib/features/testing/` |
| Mainboard status page | `lib/features/mainboard_status/` |
| Device info UI | `lib/features/device_info/` |
