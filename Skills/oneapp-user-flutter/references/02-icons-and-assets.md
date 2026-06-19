# OsimIcons & Image Assets

## OsimIcons

**Location:** `lib/utils/osim_icons.dart` (generated — do not edit manually)

### Structure

Generated class mapping icon names to `IconData`:
```dart
class OsimIcons {
  static const _kFontFam = 'OsimIcons';
  static const String? _kFontPkg = null;

  static const account_management = IconData(59392, fontFamily: _kFontFam, fontPackage: _kFontPkg);
  static const add = IconData(59395, fontFamily: _kFontFam, fontPackage: _kFontPkg);
  // ... 300+ icons
}
```

- **Font family:** `OsimIcons`
- **Font package:** `null` (bundled in assets)
- All icons are `static const IconData` — never construct `IconData` manually

### Usage

```dart
// With Flutter Icon widget
Icon(OsimIcons.add)

// With OsimIcon component (preferred — applies OSIM theming)
OsimIcon(
  OsimIcons.massage_relax,
  color: context.colorSchemeV3.osimOrange,
  size: OsimSize.x24.value,
)
```

### Common Icon Categories

| Category | Examples |
|----------|---------|
| Control | `add`, `subtract`, `delete`, `close`, `settings`, `edit` |
| Navigation | `arrow_chevron_left`, `arrow_chevron_right`, `arrow_chevron_up`, `menu` |
| Status | `bluetooth_connected`, `pair`, `cloud_checked`, `checkmark_filled`, `error_triangle` |
| Features | `massage_relax`, `music`, `moodLight`, `scent`, `warm_air`, `airbag` |
| Products | `product_udream2`, `product_udiva4`, `product_ugalaxy_sync` |
| Programs | `custom_program_shoulder`, `massage_sleep`, `tension` |
| UI | `notification_bell`, `favorite_filled`, `heart`, `calendar` |

### Conventions

- Always use `OsimIcons.iconName` — never hardcode `IconData` codepoints
- Use `OsimIcon` widget (from `lib/ui/components_v3/communication/osim_icon.dart`) for styled icons
- To add a new icon: place SVG in the icons source, then regenerate with `python3 tools/icon_gen/icon_to_otf.py`

---

## Image Assets

Three sources to check, in priority order:

### 1. UiAssetConfig (per-product images)

**File:** `lib/one_subapp/config/ui_asset_config.dart`

Product-specific images injected via `ProductConfig.uiAssetConfig`. Access via:
```dart
final assets = context.read<ProductConfig>().uiAssetConfig;
```

Fields:
| Field | Type | Purpose |
|-------|------|---------|
| `productImage` | `String` | Product display image path |
| `autoReconnect` | `ImageConfig` | Auto-reconnect illustration |
| `speakerBanner` | `ImageConfig` | Speaker/audio banner |
| `ottoman` | `ImageConfig` | Ottoman image |
| `uprightPosition` | `ImageConfig` | Upright chair position |
| `comfortPosition` | `ImageConfig` | Comfort chair position |
| `zeroGravityPosition` | `ImageConfig` | Zero gravity chair position |
| `chairBase` | `ImageConfig` | Chair base image |
| `chairBackrest` | `ImageConfig` | Chair backrest image |
| `chairFootrest` | `ImageConfig` | Chair footrest image |
| `chairRoof` | `ImageConfig` | Chair roof image |
| `singleMusicPlaying` | `ImageConfig` | Music playing illustration |
| `chairIcon` | `IconData` | Chair icon for UI |

### 2. OneAppAssetPath (app-wide shared images + lottie)

**File:** `lib/utils/oneapp_asset_path.dart`

Static const string paths for shared app images:
```dart
class OneAppAssetPath {
  static const _basePath = 'assets/images';
  static const _subAppPath = 'lib/subapp/shared/assets';

  static const noProductFound = '$_basePath/no_device_found.png';
  static const noRecordFound = '$_basePath/no_record.png';
  static const noInformation = '$_basePath/no_information.png';
  static const searchWithLoupeGirl = '$_basePath/search_with_loupe_girl.png';
  static const accountGirl = '$_basePath/account_girl.png';
  static const feedbackGirl = '$_basePath/feedback_girl.png';
  static const searchAiFigure = '$_subAppPath/search_ai.png';
  static const lightbulbAnimation = 'assets/lottie/light_bulb.json';
  static const blinkingStarsWhiteLargeAnimation = ...;
  // rPPG emoji assets, sleep assets, notification icons, etc.
}
```

### 3. OneAppImagePath (app-wide body/device images)

**File:** `lib/utils/image_path.dart`

```dart
class OneAppImagePath {
  static const kPersonBody = 'assets/images/massage_part_body.png';
  static const kShoulderPositionDetectedGif = 'assets/images/shoulder_position_detected.gif';
  static const kReconnectGif = 'assets/images/reconnect_device.gif';
}
```

### Legacy per-product assets

Located in `lib/subapp/<product>/` (e.g., `udream2_assets.dart`, `ulove3_assets.dart`). Only relevant when working on legacy product code.

---

## Colors — OsimColorScheme

**File:** `lib/utils/theme/osim_color_scheme.dart`

Access via `context.colorSchemeV3` (extension in `lib/utils/theme/contract/base_theme.dart`).

Rules:
- **Never hardcode hex color values** in widgets
- If a color from Figma doesn't exist in `OsimColorScheme`, **add it** to the scheme first
- Use `OsimColor.opacityXX` getters (e.g. `.opacity30`) for alpha variants — do not use `.withAlpha()` or `.withOpacity()`

Key AI-feature color:
- `colorScheme.osimAiBlue` — `#4FAAE5` — AI chip border, AI accent

### AI Gradient

Canonical gradient defined in `lib/ui/widgets/gradient_view.dart`:
```dart
const aiGradientColor = LinearGradient(
  colors: [Color(0xFF4FAAE5), Color(0xFF4F9AFF), Color(0xFFB3ABE0)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
```
- Do not redeclare locally — import and use `aiGradientColor` or `GradientView`

