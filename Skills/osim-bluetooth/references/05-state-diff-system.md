# State Diff System

## Overview

The state diff system is an optional pipeline that monitors BLE notification responses, detects byte-level changes between consecutive responses, and interprets those changes into human-readable descriptions using a JSON protocol schema. It's primarily used for debugging and monitoring massage chair status reports — showing which fields changed (massage mode, intensity, position, etc.) in real-time.

**Pipeline:** Classify → Diff → Interpret → Display

```
Raw bytes → BleRespClassifier → BleResponseDiffer → BleDiffInterpreter → UI (BleDiffOverlayText)
               (categorize)        (byte diff)         (human text)
```

## Key Files

| File | Lines | Purpose |
|------|-------|---------|
| `domain/models/state_diff/classifier/ble_resp_classifier.dart` | 21 | Interface + category enum |
| `domain/models/state_diff/classifier/null_ble_resp_classifier.dart` | 17 | No-op classifier |
| `domain/models/state_diff/classifier/one_protocol_ble_resp_classifier.dart` | 33 | OSIM protocol classifier |
| `domain/models/state_diff/engine/ble_response_differ.dart` | 60 | Stateful diff engine |
| `domain/models/state_diff/interpretation/ble_diff_interpreter.dart` | 100 | Schema-based interpreter |
| `domain/models/state_diff/interpretation/ble_protocol_schema.dart` | 164 | Schema data models |
| `domain/models/state_diff/interpretation/ble_bit_utils.dart` | 19 | Bit extraction utility |
| `dto/state_diff/ble_byte_diff.dart` | 17 | Diff result DTO |

## Stage 1: Response Classification

### BleRespClassifier Interface

```dart
abstract interface class BleRespClassifier {
  BleResponseCategory categorize(List<int> data);
  bool shouldDiff(BleResponseCategory category);
  (int, int)? diffRange(BleResponseCategory category);
}
```

### BleResponseCategory Enum

```dart
enum BleResponseCategory {
  mainboardStatusReport,
  unknown,
}
```

### Implementations

**NullBleRespClassifier** — Default. Disables diffing entirely:
- `categorize()` → always `unknown`
- `shouldDiff()` → always `false`
- `diffRange()` → always `null`

**OneProtocolBleRespClassifier** — For OSIM's "One Protocol" devices:
- Requires min 8 bytes
- Header check: `bytes[0] == 0x55 && bytes[1] == 0xAA`
- Status report check: `bytes[6] == 0xD0 && bytes[7] == 0xCA` → `mainboardStatusReport`
- Diff range for status reports: bytes 83–117 (35-byte payload containing chair state)
- All other responses: `unknown` (not diffed)

## Stage 2: Diff Engine

### BleResponseDiffer (60 lines)

Stateful engine that tracks previous response per category and computes byte-level changes.

```dart
final class BleResponseDiffer {
  BleResponseDiffer(BleRespClassifier classifier);

  List<BleByteDiff> process(List<int> data);
}
```

**`process()` flow:**
1. Classify the response via `classifier.categorize()`
2. Check `classifier.shouldDiff()` — return empty if false
3. Get optional `diffRange()` — limit comparison to specific byte range
4. Compare against last stored response for this category
5. Store current response as new "last"
6. Return list of `BleByteDiff` for every byte that changed

**Internal state:** `Map<BleResponseCategory, List<int>> _last` — previous response per category.

First response for any category returns empty (no previous to compare against).

## Stage 3: Interpretation

### BleDiffInterpreter (100 lines)

Converts raw byte diffs into human-readable change descriptions using a protocol schema loaded from JSON.

```dart
final class BleDiffInterpreter {
  BleDiffInterpreter(BleProtocolSchema schema);

  List<String> interpret(int byteIndex, int prev, int curr);
}
```

**`interpret()` flow:**
1. Look up `BleByteSchema` for the given byte index
2. For each field in the byte schema:
   - Extract previous and current bit values using `extractBits()`
   - Skip if unchanged
   - Skip reserved fields
   - Format based on field type:
     - `enumValue` → map int to named string (e.g., `0 → "Off"`, `1 → "Swedish"`)
     - `boolean` → `"Off"` / `"On"`
     - `range` → numeric value with units (e.g., `"3 → 5 (level)"`)
     - `value` → numeric with special value mapping

**Output format:** `"Field Name: oldValue → newValue"` or `"Field Name [context]: oldValue → newValue"`

### BleProtocolSchema (164 lines)

Data models for deserializing the protocol schema JSON.

```dart
BleProtocolSchema
  └── bytes: Map<int, BleByteSchema>    // Byte index → schema

BleByteSchema
  ├── index: int                         // Byte position
  ├── name: String                       // Human name
  └── fields: List<BleFieldSchema>       // Bit-range fields

BleFieldSchema
  ├── bits: BitRange                     // Start/end bit positions
  ├── name: String                       // Field name
  ├── type: BleFieldType                 // How to interpret
  ├── enumValues: Map<int, String>?      // For enumValue type
  ├── min: int?                          // For range type
  ├── max: int?                          // For range type
  ├── unit: String?                      // Display unit (e.g., "°C")
  ├── specialValues: Map<int, String>?   // Special value labels
  ├── examples: Map<int, String>?        // Example mappings
  └── appliesTo: List<String>?           // Context labels

BitRange
  ├── start: int                         // LSB index
  ├── end: int                           // MSB index
  └── width (getter)                     // Calculated bit count
```

### BleFieldType Enum

```dart
enum BleFieldType {
  enumValue,   // Discrete named values
  boolean,     // 0/1 → Off/On
  range,       // Numeric with min/max/unit
  value,       // Numeric with special value mapping
  reserved,    // Ignored in interpretation
}
```

### BleBitUtils (19 lines)

Single utility function:

```dart
int extractBits(int byte, int start, int width)
// Shift right by start, mask with (1 << width) - 1
// Example: extractBits(0xCA, 4, 4) → 0x0C
```

## Protocol Schema JSON

**Asset:** `assets/mainboard_response.json`

Loaded at runtime by `BleProfile.connect()`. Defines the byte-by-byte field layout for mainboard status reports. Example structure:

```json
{
  "bytes": {
    "83": {
      "name": "Massage Mode",
      "fields": [
        {
          "name": "mode",
          "bits": "0-3",
          "type": "enum",
          "enumValues": {"0": "Off", "1": "Swedish", "2": "Shiatsu"}
        },
        {
          "name": "intensity",
          "bits": "4-7",
          "type": "range",
          "min": 0,
          "max": 15,
          "unit": "level"
        }
      ]
    }
  }
}
```

## UI: BleDiffOverlayText (95 lines)

**File:** `lib/ui/ble_diff_overlay_text.dart`

StatefulWidget that displays recent diffs as a floating overlay.

- Subscribes to `Stream<String>` (from `BleProfile.bleDiffStream`)
- Maintains last 5 messages (FIFO)
- Auto-numbered entries
- Styled: black container (70% opacity), white text, top-positioned
- Used inside a `Stack` widget — returns `Positioned`

## Integration with BleProfile

In `BleProfile.notifications()`:
1. Raw notification bytes arrive
2. Fed to `BleResponseDiffer.process()` → `List<BleByteDiff>`
3. Each diff fed to `BleDiffInterpreter.interpret()` → `List<String>`
4. Strings added to `bleDiffStream` (StreamController)
5. `BleDiffOverlayText` subscribes to `bleDiffStream` for display

To enable: pass `OneProtocolBleRespClassifier()` as `responseClassifier` when constructing a BleProfile subclass. Without it, `NullBleRespClassifier` disables the entire pipeline.
