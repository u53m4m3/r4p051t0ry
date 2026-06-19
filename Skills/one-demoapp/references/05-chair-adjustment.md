# 05 — Chair Adjustment

## Overview

Chair adjustment controls physical movement of the massage chair — roof, backrest, footrest, and preset positions. All commands go through the mainboard protocol.

## ChairAdjustmentController

**File:** `lib/controllers/adjustment_controllers/chair_adjustment_controller.dart`

**Provider:** `@riverpod class ChairAdjustmentController`

### State: `ChairAdjustmentControllerState`

Monitored from `motorStatusDataNotifierProvider`:

```dart
class ChairAdjustmentControllerState {
  bool isBackrestReclineUpwardLimit;    // Backrest at upward limit
  bool isBackrestReclineDownwardLimit;  // Backrest at downward limit
  bool isFootLiftOutwardProhibit;       // Footrest at outward limit
  bool isFootLiftInwardProhibit;        // Footrest at inward limit
  bool isUprightPositionReached;        // Both foot and backrest at limits
  bool isComfortPositionReached;
  bool isZeroGravityPositionReached;
  MotorDirection roofDirection;         // Current roof movement direction
}
```

### Derived States

- **Upright position:** `isFootLiftOutwardProhibit AND isBackrestReclineUpwardLimit`
- **Comfort position:** Read from motor status data
- **Zero gravity position:** Read from motor status data

## Chair Movements

### Roof Control

| Action | Method | Behavior |
|--------|--------|----------|
| Extend (one-touch) | `extendRoof()` | Moves roof to fully extended |
| Retract (one-touch) | `retractRoof()` | Moves roof to fully retracted |
| Extend (long press) | `startExtendRoof()` | Continuous extend while pressed |
| Retract (long press) | `startRetractRoof()` | Continuous retract while pressed |
| Stop | `stopRoof()` | Stops roof movement |

### Backrest Control

| Action | Method | Behavior |
|--------|--------|----------|
| Recline | `reclineBackrest()` | Tilts backrest backward |
| Upright | `uprightBackrest()` | Tilts backrest forward |
| Stop | `stopBackrest()` | Stops backrest movement |

### Footrest Control

| Action | Method | Behavior |
|--------|--------|----------|
| Outward (extend) | `extendFootrest()` | Pushes footrest outward |
| Inward (retract) | `retractFootrest()` | Pulls footrest inward |
| Stop | `stopFootrest()` | Stops footrest movement |

### Preset Positions

| Position | Method | Description |
|----------|--------|-------------|
| Zero Gravity | `moveToZeroGravity()` | Reclines to zero gravity angle |
| Comfort | `moveToComfort()` | Moves to comfort position |
| Upright | `moveToUpright()` | Moves to fully upright |
| Reset All | `resetAll()` | Returns all to default positions |

## ChairAdjustmentConfig

**File:** `lib/configs/product_config/features/chair_adjustment_config.dart`

```dart
class ChairAdjustmentConfig extends FeatureConfig {
  bool isRoofSupported;
  bool isBackrestSupported;
  bool isFootrestSupported;
  bool isChairPositionSupported;
}
```

Product support varies:
- **uDream2/2S:** Roof + Backrest + Footrest + Chair Position
- **uDiva5:** Backrest + Footrest (no roof)
- **uDivineV3:** Varies by feature

## Shoulder Detection

### ShoulderAdjustmentConfig

**File:** `lib/configs/product_config/features/shoulder_adjustment_config.dart`

### Flow

1. `startDetectShoulderPosition()` — Triggers device to scan for shoulder position
2. Device moves rollers to locate shoulders
3. `isShoulderDetected` flag set in `MotorStatusData`
4. `stopDetectShoulderPosition()` — Stops detection

### Shoulder Position Setting

| Method | Behavior |
|--------|----------|
| `setShoulderPositionOnly(ShoulderPosition)` | Sets position without moving rollers |
| `setAndMoveShoulderPosition(ShoulderPosition)` | Sets position and moves rollers to it |
| `clearShoulderPositionDetectedFlag()` | Resets detection flag |

### ShoulderPosition Enum

From `osim_core`: All predefined shoulder position values that map to physical roller positions.

### Skip Shoulder Detection Feature

**File:** `lib/configs/product_config/features/skip_shoulder_detection_config.dart`

When enabled, allows skipping the automatic shoulder detection step before massage. Controlled via `FeatureType.skipShoulderDetection` in product config.

## Status Tracking

The controller subscribes to `motorStatusDataNotifierProvider` and updates its state when:
- Motor limit flags change (backrest/footrest reached limits)
- Position reached flags change (zero gravity, comfort, upright)
- Roof direction changes
- Shoulder detection status changes

## Command Flow

```
UI Button Press → ChairAdjustmentController method
  → builds CommandToMainboard via OsimMainboardProtocol
  → deviceController.startChairAdjustment(command)
  → command queued in _chairAdjustCommands queue
  → execution loop sends bytes over BLE
```

On release (long press actions):
```
Button Release → ChairAdjustmentController.stop*()
  → deviceController.stopChairAdjustment()
  → sends stop command
```

## Key File Paths

| Purpose | Path |
|---------|------|
| Chair adjustment controller | `lib/controllers/adjustment_controllers/chair_adjustment_controller.dart` |
| Chair adjustment config | `lib/configs/product_config/features/chair_adjustment_config.dart` |
| Shoulder adjustment config | `lib/configs/product_config/features/shoulder_adjustment_config.dart` |
| Skip shoulder config | `lib/configs/product_config/features/skip_shoulder_detection_config.dart` |
| Shoulder detection viewmodel | `lib/features/shoulder_adjustment/widgets/shoulder_detection_viewmodel.dart` |
| Chair adjustment UI | `lib/features/chair_adjustment/` |
| Shoulder adjustment UI | `lib/features/shoulder_adjustment/` |
