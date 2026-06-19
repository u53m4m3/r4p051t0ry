# OnePreferenceRepository — Shared Preferences for one_subapp

**Location:** `lib/one_subapp/preference/`

## How it Works

- **Model:** `OnePreference` (`one_preference.dart`) — `@JsonSerializable`, all fields persisted via `AppPreference.instance.saveOneSubAppPreference()` (native shared preferences wrapper, not Sembast)
- **Repository:** `OnePreferenceRepository` (extends `ChangeNotifier`) — wraps `OnePreference` with typed getters/setters; calls `_save()` automatically on every change

## Key Preference Fields

| Field | Type | Purpose |
|-------|------|---------|
| `favoritesMassages` | `List<String>` | Hex program IDs marked as favorites |
| `autoMassagePreset` | `OneAutoMassagePreset` | Auto mode settings (intensity, features) |
| `manualMassagePreset` | `OneManualMassagePreset` | Manual mode settings (intensity, features) |
| `moodLightBrightness` | `MoodLightBrightness` | Mood light level preference |
| `useDefaultBrightness` | `bool` | Whether to use default brightness |
| `isScentOn` | `bool` | Scent enabled/disabled |
| `scentOption` | `ScentOption` | Which scent type is active |
| `bassGainSetting` | `MusicEqualizerGainSetting` | Music EQ bass level |
| `trebleGainSetting` | `MusicEqualizerGainSetting` | Music EQ treble level |
| `equalizerMode` | `MusicEqualizerMode` | Equalizer preset mode |
| `voiceLanguage` | `VoiceLanguage` | Selected voice language |
| `customizedProgramId` | `String` | Last used customized program ID |
| `lastSeenFirmwareVersions` | `Map<String, ...>` | Firmware version notification tracking per device |
| `aiHealthAnalysisResults` | `Map<String, AiHealthAnalysisResult>` | Cached AI health scan results |

## Adding a New Preference Field

### Step 1 — Add field to `OnePreference`

```dart
@JsonKey(defaultValue: false)
bool myNewFlag = false;
```

Always use `@JsonKey(defaultValue: ...)` — ensures safe deserialization from stored JSON.

### Step 2 — Add getter + setter in `OnePreferenceRepository`

```dart
bool get myNewFlag => _pref.myNewFlag;

set myNewFlag(bool value) {
  if (_pref.myNewFlag == value) return;
  _pref.myNewFlag = value;
  _save();
}
```

The setter pattern:
1. Guard against no-op changes
2. Mutate the model field
3. Call `_save()` to persist immediately

### Step 3 — Regenerate

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Usage

```dart
// Access via Provider (in widgets or viewmodels)
final prefs = context.read<OnePreferenceRepository>();

// Read
bool isScentOn = prefs.isScentOn;

// Write (auto-persists and notifies listeners)
prefs.isScentOn = false;

// For batch operations with explicit notification
await prefs.saveAutoMassagePreset(preset, notify: true);
```

## Conventions

- Always use `@JsonKey(defaultValue: ...)` for every field
- `_save()` must always be called after mutating `_pref`
- For complex sync operations, use a guard flag (e.g., `_isSyncingAutoPreset`) to prevent re-entrancy
- `OnePreferenceRepository` is provided at the `OneSubApp` shell level — access via `context.read<OnePreferenceRepository>()`
- Preference changes automatically trigger `notifyListeners()` through the setter pattern, so `Consumer`/`context.select` widgets will rebuild
