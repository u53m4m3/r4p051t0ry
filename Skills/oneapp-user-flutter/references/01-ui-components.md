# UI Rules & Shared Components

## UI Rules

- Use `OsimSize` enum from `lib/utils/osim_size.dart` for consistent spacing/sizing — avoid magic numbers:
  ```dart
  OsimSize.x16.space              // SizedBox(width: 16, height: 16)
  OsimSize.x16.spaceVertical      // SizedBox(height: 16)
  OsimSize.x16.spaceHorizontal    // SizedBox(width: 16)
  OsimSize.x16.paddingAll         // EdgeInsets.all(16)
  OsimSize.x16.paddingHorizontal  // EdgeInsets.symmetric(horizontal: 16)
  OsimSize.x16.paddingVertical    // EdgeInsets.symmetric(vertical: 16)
  OsimSize.x16.paddingTop         // EdgeInsets.only(top: 16)
  OsimSize.x8.roundBorderAll      // BorderRadius.circular(8)
  ```
  Predefined sizes: `x0`, `x2`, `x4`, `x6`, `x8`, `x12`, `x16`, `x20`, `x24`, `x32`, `x48`, `x64`, `x96`, etc.
- Prefer `.spaceVertical` / `.spaceHorizontal` over raw `SizedBox`:
  ```dart
  // Bad
  SizedBox(height: OsimSize.x32.responsiveSize(context))
  // Good
  OsimSize.x32.spaceVertical.responsiveSize(context)
  ```
- Check `lib/utils/sizes.dart` and `lib/utils/dynamic_sizes.dart` for existing utilities before creating new ones
- Prefer `ColoredBox` over `Container` for simple colored backgrounds
- Prefer `DecoratedBox` over `Container` for decorated backgrounds
- Use `SizedBox.shrink()` or `SizedBox.expand()` when appropriate
- Cache heavy widgets (charts, gauges) when possible
- Access theme colors via `context.colorSchemeV3`
- Extract sub-widgets to avoid unnecessary rebuilds
- Use `context.select()` to rebuild only when specific fields change
- Dispose controllers and streams in `State.dispose()`
- Offload heavy JSON/image decoding from UI thread

---

## Shared UI Components (`lib/ui/components_v3/`)

Always check this library before creating any new widget. Organized by category.

## Actions

### OsimButton
**File:** `actions/osim_button.dart`

```dart
// Primary (filled orange)
OsimButton(
  label: 'Continue',
  iconData: OsimIcons.arrow_right_filled,
  size: OsimButtonSize.large,       // large | medium | small | extraSmall
  style: OsimButtonStyle.primary,   // primary | error | brown | white
  isEnabled: true,
  isThrottling: false,
  onPressed: () => doSomething(),
)

// Other factory variants
OsimButton.secondary(...)   // light fill
OsimButton.outlined(...)    // outline only
OsimButton.text(...)        // text only
OsimButton.decorative(...)  // orange border circle
OsimButton.popOut(...)      // custom color pop-out
```

### OsimIconButton
**File:** `actions/osim_icon_button.dart`
```dart
OsimIconButton.filled(iconData: OsimIcons.add, onPressed: addItem)
```

### OsimSwitch
**File:** `actions/osim_switch.dart`
```dart
OsimSwitch(value: isOn, onChanged: (v) => setState(() => isOn = v))
```

### OsimTabToggleButton
**File:** `actions/osim_tab_toggle_button.dart` — Toggle between named tab states.

### OsimClickThrottle
**File:** `actions/osim_click_throttle.dart` — Prevents rapid successive clicks. Used internally by `OsimButton` when `isThrottling: true`.

---

## Selection

### OsimChips / OsimChipsButton
**File:** `selection/osim_chips.dart`

```dart
OsimChips(
  children: [
    (label: 'Relax', iconData: OsimIcons.massage_relax),
    (label: 'Energy', iconData: OsimIcons.massage_energise),
  ],
  isSelected: [true, false],
  style: OsimChipStyle.primary,          // primary | brown | ai
  enabledMultipleSelection: true,
  onPressed: (index) => selectChip(index),
)
```

`OsimChipStyle` variants:
- `primary` — standard orange selection chip
- `brown` — brown-toned chip
- `ai` — white bg, 1px `osimAiBlue` border, AI gradient text

AI chip usage:
```dart
OsimChipsButton(
  isSelected: false,
  style: OsimChipStyle.ai,
  borderWidth: 1.0,
  labelWidget: GradientView(child: Text(label, style: myStyle)),
)
```

### OsimCheckbox / OsimCheckboxWithState
**File:** `selection/osim_checkbox.dart`
```dart
OsimCheckbox(value: isChecked, onChanged: (v) => updateCheck(v))
```

### OsimRadio<T>
**File:** `selection/osim_radio.dart`
```dart
OsimRadio<String>(
  value: 'option1',
  groupValue: selectedOption,
  onChanged: (v) => selectOption(v),
)
```

### OsimSlider
**File:** `selection/osim_slider.dart`
```dart
OsimSlider(
  value: intensity,
  min: 0,
  max: 100,
  divisions: 100,
  onChanged: (v) => setIntensity(v),
  showPreciseController: true,
  indicatorText: 'Intensity',
  leadingIconText: (icon: OsimIcons.subtract, text: 'Low'),
  trailingIconText: (icon: OsimIcons.add, text: 'High'),
)
```

### OsimDropdownButton<T>
**File:** `selection/osim_dropdown_button.dart`
```dart
// Input field style
OsimDropdownButton<String>.inputField(
  items: menuItems,
  initialIndex: 0,
  hintText: 'Select one',
  onChanged: (index) => updateSelection(index),
)

// Expansion button style
OsimDropdownButton<String>.expansion(
  items: menuItems,
  initialIndex: 0,
  onChanged: (index) => updateSelection(index),
)
```

### OsimCarousel / OsimCarouselWithIndicator
**File:** `selection/osim_carousel.dart`
```dart
OsimCarouselWithIndicator(items: programList, onItemSelected: (p) => select(p))
```

### Other Selection Components
- **OsimRangeSelector** — `selection/osim_range_selector.dart` — Select a range of values
- **OsimDateTimePicker** — `selection/osim_date_time_picker.dart` — Date/time selection
- **OsimMoodLightColorPicker** — `selection/osim_mood_light_color_picker.dart` — Specialized color picker for mood light
- **OsimMenu / OsimMenuItem<T>** — `selection/osim_menu.dart` — Dropdown menu (used by OsimDropdownButton)
- **OsimOverlay** — `selection/osim_overlay.dart` — Overlay system for menus and dropdowns

---

## Containment

### OsimCard
**File:** `containment/osim_card.dart`
```dart
OsimCard(
  child: Column(children: [...]),
  color: context.colorSchemeV3.osimWhite,
  radius: OsimSize.x8.value,
  padding: OsimSize.x16.paddingAll,
  elevation: OsimElevation.elevatedCards,
  showBorder: true,
  borderColor: colorScheme.osimOrange,
)
```

### OsimDialogView
**File:** `containment/osim_dialog_view.dart`
```dart
OsimDialogView(
  bannerIcon: Icon(OsimIcons.checkmark_filled),
  bannerShape: BannerShape.normal,   // normal | enlarge | none
  titleText: 'Confirm Action',
  contentText: 'Are you sure?',
  confirmLabel: 'Yes',
  cancelLabel: 'No',
  actionAlignment: ActionAlignment.vertical,  // vertical | horizontal
  alignment: Alignment.bottomCenter,
  onClosed: () => dismissDialog(),
)
```

### OsimBottomSheet
**File:** `containment/osim_bottom_sheet.dart`
```dart
// Persistent
OsimBottomSheet.persistent(
  controller: OsimPersistentBottomSheetController(),
  child: SheetContent(),
  bottomSheetHeightExpandFraction: 0.8,
)

// Modal
showOsimModalBottomSheet(context: context, child: SheetContent())
```
Controller states: `hidden`, `anchored`, `expanded`, `dragging`

### OsimExpansionTile
**File:** `containment/osim_expansion_tile.dart`
```dart
OsimExpansionTile.primary(
  title: 'Advanced Settings',
  initiallyExpanded: false,
  children: [SettingRow(...), SettingRow(...)],
)
```

### Other Containment Components
- **OsimDivider** — `containment/osim_divider.dart` — Horizontal divider line
- **OsimImage** — `containment/osim_image.dart` — Image container with loading states
- **OsimActionSheet** — `containment/osim_action_sheet.dart` — Bottom action sheet with destructive/cancel options

---

## Communication

### OsimIcon
**File:** `communication/osim_icon.dart`
```dart
OsimIcon(
  OsimIcons.massage_relax,
  color: context.colorSchemeV3.osimOrange,
  size: OsimSize.x24.value,
)
```

### OsimSnackBar
**File:** `communication/osim_snack_bar.dart`
```dart
OsimSnackBar(
  context: context,
  messageText: 'Massage started!',
  iconData: OsimIcons.checkmark_filled,
  showCloseIcon: true,
  duration: Duration(seconds: 3),
).show();

// Alert variant
OsimSnackBar.alert(
  context: context,
  messageText: 'An error occurred',
  iconData: OsimIcons.error_triangle,
).show();
```

### OsimBadge
**File:** `communication/osim_badge.dart`
```dart
OsimBadge(label: 'New', backgroundColor: Colors.red)
```

### Other Communication Components
- **OsimBanner** — `communication/osim_banner.dart` — Information banner
- **OsimTextParagraph** — `communication/osim_text_paragraph.dart` — Styled paragraph
- **OsimProgressIndicator** — `communication/osim_progress_indicator.dart` — Progress bar/circular
- **OsimPageIndicator** — `communication/osim_page_indicator.dart` — Carousel page dots
- **OsimStepper** — `communication/osim_stepper.dart` — Numeric stepper display
- **OsimStepperButton** — `communication/osim_stepper_button.dart` — Increment/decrement button

---

## Foundation

### OsimText
**File:** `foundation/osim_text.dart`
```dart
OsimText.titleLarge('Main Title', color: colorScheme.osimBrown, textAlign: TextAlign.center)
OsimText.bodyMedium('Body text')
OsimText.labelSmall('Label')
OsimText.labelLarge('Action Label')
```
Sizes: `titleLarge`, `titleSmall`, `bodyLarge`, `bodyMedium`, `labelLarge`, `labelSmall`

### OsimElevation
**File:** `foundation/osim_elevation.dart`
- `OsimElevation.elevatedCards` — standard card shadow

### MarqueeText
**File:** `foundation/marquee_text.dart` — Scrolling text for long labels

---

## Text Inputs

### OsimTextField
**File:** `text_inputs/osim_text_field.dart`
```dart
OsimTextField(
  labelText: 'Email',
  hintText: 'user@example.com',
  controller: emailController,
  inputType: InputType.emailOrMobile,
  keyboardType: TextInputType.emailAddress,
  prefixIcon: OsimIcon(OsimIcons.email),
  errorMessage: (text) => text.isEmpty ? 'Required' : null,
  onChanged: (value) => validateEmail(value),
)
```
Input types: `text`, `email`, `emailOrMobile`, `mobileNumber`, `decimal`, `numeric`, `password`

---

## Navigation

### OsimAppBar
**File:** `navigation/osim_app_bar.dart` — Custom app bar with OSIM theming.

---

## Gradient Widgets (`lib/ui/widgets/`)

### GradientView
**File:** `lib/ui/widgets/gradient_view.dart`
- Applies AI/custom gradient to any child via `ShaderMask`
- Default gradient is `aiGradientColor`
- Use instead of writing `ShaderMask` manually

### GradientButton
**File:** `lib/ui/widgets/gradient_button.dart`
- Gradient-painted border + translucent gradient fill button
- Supports height, borderWidth, opacity, GradientButtonStyle

### AI Gradient Constant
```dart
const aiGradientColor = LinearGradient(
  colors: [Color(0xFF4FAAE5), Color(0xFF4F9AFF), Color(0xFFB3ABE0)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
```
Do not redeclare locally — import from `gradient_view.dart`.

---

## Component Inventory Summary

| Category | Count | Components |
|----------|-------|-----------|
| Actions | 5 | OsimButton (6 variants), OsimIconButton, OsimTabToggleButton, OsimSwitch, OsimClickThrottle |
| Selection | 11 | OsimChips, OsimCheckbox, OsimRadio, OsimSlider, OsimRangeSelector, OsimCarousel, OsimDropdownButton, OsimDateTimePicker, OsimMoodLightColorPicker, OsimMenu, OsimOverlay |
| Containment | 7 | OsimCard, OsimDialogView, OsimBottomSheet, OsimExpansionTile, OsimDivider, OsimImage, OsimActionSheet |
| Communication | 8 | OsimIcon, OsimSnackBar, OsimBanner, OsimBadge, OsimTextParagraph, OsimProgressIndicator, OsimPageIndicator, OsimStepper |
| Foundation | 3 | OsimText, OsimElevation, MarqueeText |
| Text Inputs | 1 | OsimTextField |
| Navigation | 1 | OsimAppBar |
| Widgets | 2 | GradientView, GradientButton |
