# 06 — Mood Light, Music & Aroma

## Overview

These ambient features enhance the massage experience. Mood light and music use the **CDC protocol**, while aroma uses the **mainboard protocol**.

---

## Mood Light

### MoodLightController

**File:** `lib/controllers/mood_light/mood_light_controller.dart`

**Provider:** `@Riverpod(keepAlive: true) class MoodLightController`

### State: `MoodLightInfoState`

```dart
class MoodLightInfoState {
  bool hasRoof;
  int roofPosition;
  bool isRoofOn;
  bool isSideOn;
  double brightness;
  MoodLightState moodLightState;
  int currentProgramID;
  bool isPaused;
  MoodLightProgramDuration duration;
}
```

### Methods

```dart
setMoodLightPower(MoodLightPower power)        // roof/side/both/off
setMoodLightOverallBrightness(int brightness)  // 0-100
setMoodLightState(MoodLightState state)        // play/pause/resume
setRunningMoodLightProgramID(int programId, bool isTestPattern)
selectMoodLightDuration(MoodLightProgramDuration duration)
```

### Mood Light Programs

Programs are defined in `MoodLightConfig` per product. Categories:

| Category | Programs | Description |
|----------|----------|-------------|
| Signature | `SignatureLight` variants | Default ambient programs |
| Body Tension | `TensionLight` variants | Synced with tension massage |
| One Touch | `OneTouchLight` variants | Quick-select programs |
| Sleep Well | `SleepWellLight` variants | Calming sleep-focused programs |
| Special | `SpecialLight` variants | Special occasion programs |
| LED Test Patterns | `LedTestPattern` variants | For testing (dev mode only) |

### MoodLightConfig

**File:** `lib/configs/product_config/features/mood_light_config.dart`

```dart
class MoodLightConfig extends FeatureConfig {
  List<MoodLightProgramConfig> programConfigs;

  bool isDurationSettingSupported(int programId);
  List<MoodLightProgram> get selectablePrograms;  // Excludes test patterns
  MoodLightProgramConfig? get testLedProgramsConfig;
}
```

```dart
class MoodLightProgramConfig {
  String name;
  List<MoodLightProgram> programs;
  bool isDurationSettingSupported;   // default: true
  bool isVisibleInUserApp;          // default: false
  bool isTestPatternProgram;        // default: false
}
```

### MoodLightPower Enum

```dart
enum MoodLightPower { off, roof, side, both }
```

### MoodLightProgramDuration Enum

Duration settings per program (varies by program).

### Custom Mood Light

**Route:** `customMoodLight` → `CustomizeMoodLightPage`

For uDream2: Color picker interface allowing custom color selection for mood light LEDs.

### Mood Light ViewModel

**File:** `lib/features/mood_light/mood_light_viewmodel.dart`

```dart
@riverpod class MoodLightViewModel {
  MoodLightRunningState state;
  bool hasRoof;
  bool isDurationSettingSupported;
}
```

### Command Flow

```
MoodLightViewModel → MoodLightController
  → builds List<CommandToCdc> via OsimCdcProtocol
  → deviceController.adjustMoodLight(commands)
  → commands queued in _moodLightCommands queue
```

---

## Music

### MusicController

**File:** `lib/controllers/music/music_controller.dart`

**Provider:** `@riverpod class MusicController`

### Methods

```dart
adjustMusicEqualizerMode(MusicEqualizerMode mode)
adjustMusicEqualizerBand(MusicEqualizerBand band, MusicEqualizerGainSetting gain)
```

### MusicConfig

**File:** `lib/configs/product_config/features/music_config.dart`

```dart
class MusicConfig extends FeatureConfig {
  List<MusicProgram> programs;
  List<MusicEqualizerMode> equalizerModes;
  List<MusicEqualizerGainSetting> equalizerBassBands;
  List<MusicEqualizerGainSetting> equalizerTrebleBands;
}
```

### Music Enums (from `osim_core`)

- `MusicEqualizerMode` — Preset EQ modes (e.g., flat, bass boost, vocal, etc.)
- `MusicEqualizerBand` — Frequency bands for custom EQ
- `MusicEqualizerGainSetting` — Gain levels for each band

### Command Flow

```
MusicController → builds List<CommandToCdc> via OsimCdcProtocol
  → deviceController.adjustMusic(commands)
  → commands queued in _musicCommands queue
```

---

## A2DP Speaker

Bluetooth audio speaker pairing for the massage chair:

- **Pair to Speaker:** Initiates A2DP pairing with chair's speaker
- **Disconnect A2DP:** Disconnects audio connection

Features controlled via:
- `FeatureType.pairToSpeaker` — Enable/disable in config
- `FeatureType.disconnectA2dp` — Enable/disable disconnect option

---

## Aroma

### AromaController

**File:** `lib/controllers/aroma/aroma_controller.dart`

**Provider:** `@riverpod class AromaController`

### State: `AromaSettingStatus`

```dart
class AromaSettingStatus {
  ScentSetting scentSlot1Setting;  // Upper slot (on/off)
  ScentSetting scentSlot2Setting;  // Lower slot (on/off)
}
```

### State Getters

```dart
bool isAromaUpSettingOn;    // Upper scent slot active
bool isAromaDownSettingOn;  // Lower scent slot active
bool isAromaAllSettingOn;   // Both slots active
```

### Methods

```dart
onUpdateAromaStatus({bool? isScentUpSettingOn, bool? isScentDownSettingOn})
updateStatus({bool? isScentUpSettingOn, bool? isScentDownSettingOn})
```

### ScentSetting Enum (from `osim_core`)

```dart
enum ScentSetting { off, on }
```

### AromaConfig

**File:** `lib/configs/product_config/features/aroma_config.dart`

Simple feature toggle — `enabled` and `reorderable` flags.

### Command Flow

```
AromaController → builds List<CommandToMainboard> via OsimMainboardProtocol
  → deviceController.adjustScent(commands)
  → commands queued in _scentCommands queue
```

### Response

`SetScentSettingReply` — Confirmation from mainboard that scent setting was applied.

---

## Key File Paths

| Purpose | Path |
|---------|------|
| Mood light controller | `lib/controllers/mood_light/mood_light_controller.dart` |
| Mood light config | `lib/configs/product_config/features/mood_light_config.dart` |
| Mood light viewmodel | `lib/features/mood_light/mood_light_viewmodel.dart` |
| Custom mood light page | `lib/features/mood_light/customize_mood_light/` |
| Music controller | `lib/controllers/music/music_controller.dart` |
| Music config | `lib/configs/product_config/features/music_config.dart` |
| Aroma controller | `lib/controllers/aroma/aroma_controller.dart` |
| Aroma config | `lib/configs/product_config/features/aroma_config.dart` |
| Mood light UI | `lib/features/mood_light/` |
| Music UI | `lib/features/music/` |
| Aroma UI | `lib/features/aroma/` |
| osim_core (enums) | `../../shared/osim_core/` |
