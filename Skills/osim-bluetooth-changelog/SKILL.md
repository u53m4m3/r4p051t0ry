---
name: osim-bluetooth-changelog
description: |
  Tracks changes to the osim_bluetooth shared package and keeps skill documentation up to date.
  Triggers when the user mentions: osim-bluetooth changelog, bluetooth package changes,
  update bluetooth skills, skill sync for bluetooth, what changed in osim_bluetooth,
  or when code changes are made to files within
  /Users/home/Documents/Dev/flutter_dev/oneapp/shared/osim_bluetooth and the user wants to
  record or track those changes.
---

# osim_bluetooth Changelog

## Purpose

This skill maintains a living record of changes made to the osim_bluetooth shared package. When code changes, use this skill to:

1. **Record** what changed (files modified, features added/removed/modified)
2. **Identify** which reference files in `osim-bluetooth/references/` need updating
3. **Update** the affected skill files
4. **Log** the change below

## How to Use

### Recording a Change

When code changes are made to the package, create an entry with:

```markdown
### [YYYY-MM-DD] — Summary of Change

**Files Changed:**
- `path/to/file.dart` — Description of change

**Skills Affected:**
- `osim-bluetooth/references/XX-file.md` — What needs updating
- `osim-bluetooth/SKILL.md` — If main skill needs updating

**Update Status:** Pending | In Progress | Done
```

### Triggering Skill Updates

After recording a change:
1. Read the affected reference files
2. Read the changed source code
3. Update the reference files to reflect the new code
4. Mark the changelog entry as "Done"
5. Add a timelog entry in `osim-bluetooth-timelog/SKILL.md`

## Reference File Map

| Source Area | Reference File |
|-------------|---------------|
| `lib/osim_bluetooth.dart`, `lib/helper_ui.dart`, `pubspec.yaml` | `01-package-architecture.md` |
| `lib/services/ble_service.dart`, `lib/repository/ble_repository.dart`, `lib/repository/mappers/` | `02-service-repository.md` |
| `lib/domain/models/ble_device_model.dart`, `ble_device_characteristic.dart`, `ble_write_event.dart`, `device_bluetooth_state.dart`, `rssi_quality.dart`, `lib/dto/` | `03-domain-models.md` |
| `lib/domain/models/ble_profile/base/ble_profile.dart`, `lib/domain/models/ble_profile/ble_profile_service.dart` | `04-ble-profile.md` |
| `lib/domain/models/state_diff/` (all classifiers, engine, interpretation) | `05-state-diff-system.md` |
| `lib/logger/ble_logger.dart`, `lib/logger/ble_lifecycle_logger.dart`, `lib/exceptions/` | `06-logging-exceptions.md` |

---

## Change Log

<!-- Newest entries first -->

### [2026-03-06] — Initial Skill Creation

**Summary:** Created comprehensive skill documentation for the osim_bluetooth shared package.

**Files Created:**
- `osim-bluetooth/SKILL.md` — Main skill entry point
- `osim-bluetooth/references/01-package-architecture.md` — Package architecture reference
- `osim-bluetooth/references/02-service-repository.md` — Service & repository reference
- `osim-bluetooth/references/03-domain-models.md` — Domain models reference
- `osim-bluetooth/references/04-ble-profile.md` — BLE profile reference
- `osim-bluetooth/references/05-state-diff-system.md` — State diff system reference
- `osim-bluetooth/references/06-logging-exceptions.md` — Logging & exceptions reference
- `osim-bluetooth-changelog/SKILL.md` — This changelog skill
- `osim-bluetooth-timelog/SKILL.md` — Time log skill

**Skills Affected:** All (initial creation)

**Update Status:** Done
