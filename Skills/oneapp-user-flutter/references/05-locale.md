# Localization

**Location:** `lib/l10n/`

## Files

| File | Purpose |
|------|---------|
| `app_en.arb` | English (primary reference) |
| `app_ko.arb` | Korean |
| `app_zh.arb` | Simplified Chinese |
| `app_zh_Hant.arb` | Traditional Chinese |
| `app_zh_Hant_HK.arb` | Hong Kong Traditional Chinese |
| `l10n.yaml` | Codegen config |
| `app_localizations.dart` | Generated — do not edit |

## Accessing Localized Strings

```dart
// Primary pattern
final l10n = AppLocalizations.of(context)!;
Text(l10n.massage_StartMassage)

// Some files use a context.l10n extension — follow the pattern already in the file you're editing
```

## Key Naming Convention

`{scope}_{CamelCaseDescription}` — always prefix with a scope:

```
account_AboutApp        massage_StartMassage
moodLight_Brightness    dashboard_MyDevices
music_Equalizer         tutorial_SkipTutorial
```

Common scopes: `account_`, `massage_`, `music_`, `moodLight_`, `dashboard_`, `tutorial_`, `device_`, `store_`, `profile_`, `notification_`

## Adding a New Key

1. Add to `app_en.arb` (and all other language ARBs):
   ```json
   "myFeature_StartButton": "Start",
   "@myFeature_StartButton": {
     "description": "Label for start button in my feature"
   }
   ```
2. Regenerate: `flutter gen-l10n`
3. Use: `AppLocalizations.of(context)!.myFeature_StartButton`

## Locale Resolution

Custom priority-based locale matching:
1. zh_Hant_HK (full match)
2. language + script match
3. language-only match

Configured in `MaterialApp` with `AppLocalizations.localizationsDelegates` and `AppLocalizations.supportedLocales`.

## Translation Tooling

| Command | Purpose |
|---------|---------|
| `flutter gen-l10n` | Regenerate from ARB files |
| `python3 tools/translation_gen/csv_to_arb.py` | Convert CSV/POEditor sources to ARB |
| `python3 tools/translation_gen/poeditor_to_json.py <project...> --generate` | Fetch from POEditor and regenerate |
| `python3 tools/translation_gen/poeditor_to_json.py <project...> --check-duplicates` | Audit for duplicate keys |
| `python3 tools/translation_gen/find_unused_localizations.py --categories generic,dialog,product` | Find unused keys |

Install dependencies first: `pip3 install -r tools/requirements.txt`

## Conventions

- **When working on UI, write content as plain inline strings first** (e.g., `'Start Massage'`). User handles localization separately — do not wire up `AppLocalizations` during UI implementation unless instructed.
- Always add `@key` metadata entries with a description when adding ARB keys
- Update **all** language ARBs together when adding a new key (en, ko, zh, zh_Hant, zh_Hant_HK)
- Never use raw hardcoded strings in already-localized screens — check whether surrounding code uses `AppLocalizations` and match the pattern
- Do not hand-edit generated `app_localizations*.dart` files
