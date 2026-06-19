---
name: one-demoapp-changelog
description: |
  Tracks changes to the One DemoApp project and keeps skill documentation up to date.
  Triggers when the user mentions: demoapp changelog, demo app changes, update demoapp skills,
  skill sync, what changed in demoapp, or when code changes are made to files within
  /Users/home/Documents/Dev/flutter_dev/oneapp/projects/one_demoapp and the user wants to
  record or track those changes.
---

# One DemoApp Changelog

## Purpose

This skill maintains a living record of changes made to the One DemoApp project. When demo app code changes, use this skill to:

1. **Record** what changed (files modified, features added/removed/modified)
2. **Identify** which reference files in `one-demoapp/references/` need updating
3. **Update** the affected skill files
4. **Log** the change below

## How to Use

### Recording a Change

When code changes are made to the demo app, create an entry with:

```markdown
### [YYYY-MM-DD] — Summary of Change

**Files Changed:**
- `path/to/file1.dart` — Description of change
- `path/to/file2.dart` — Description of change

**Skills Affected:**
- `one-demoapp/references/XX-file.md` — What needs updating
- `one-demoapp/SKILL.md` — If main skill needs updating

**Update Status:** Pending | In Progress | Done
```

### Triggering Skill Updates

After recording a change:
1. Read the affected reference files
2. Read the changed source code
3. Update the reference files to reflect the new code
4. Mark the changelog entry as "Done"
5. Add a timelog entry in `one-demoapp-timelog/SKILL.md`

## Reference File Map

Quick reference for which source files map to which skill reference:

| Source Area | Reference File |
|-------------|---------------|
| `lib/main.dart`, `lib/app.dart`, `lib/routing/`, `lib/configs/` | `01-app-architecture.md` |
| `lib/features/home/`, `lib/features/pairing/`, `lib/models/ble_product.dart` | `02-ble-connection.md` |
| `lib/controllers/device_controller.dart`, `lib/controllers/udream2/` | `03-device-controller.md` |
| `lib/controllers/massage_controller/`, `lib/features/auto_massage/`, `lib/features/manual_massage/` | `04-massage-control.md` |
| `lib/controllers/adjustment_controllers/chair_adjustment_controller.dart`, `lib/features/chair_adjustment/` | `05-chair-adjustment.md` |
| `lib/controllers/mood_light/`, `lib/controllers/music/`, `lib/controllers/aroma/` | `06-mood-light-music-aroma.md` |
| `lib/controllers/ota/`, `lib/features/ota/`, `lib/features/download_programs/` | `07-ota-download-programs.md` |
| `lib/controllers/nfc/`, `lib/features/nfc/`, `lib/features/testing/` | `08-nfc-production-testing.md` |

---

## Change Log

<!-- Newest entries first -->

### [2026-03-04] — Created project-skill-plan Meta-Skill

**Summary:** Created a reusable meta-skill that captures the entire process used to build the one-demoapp skill documentation package. When invoked on any new project, it guides Claude through the same systematic workflow: study, decompose, plan, present for approval, execute, verify.

**Files Created:**
- `project-skill-plan/SKILL.md` — The meta-skill (single file, ~250 lines)

**Skills Affected:**
- `one-demoapp-timelog/SKILL.md` — Added SKILL_CREATED entry

**Update Status:** Done

### [2026-03-04] — Initial Skill Creation

**Summary:** Created comprehensive skill documentation for the One DemoApp project.

**Files Created:**
- `one-demoapp/SKILL.md` — Main skill entry point
- `one-demoapp/references/01-app-architecture.md` — App architecture reference
- `one-demoapp/references/02-ble-connection.md` — BLE connection reference
- `one-demoapp/references/03-device-controller.md` — Device controller reference
- `one-demoapp/references/04-massage-control.md` — Massage control reference
- `one-demoapp/references/05-chair-adjustment.md` — Chair adjustment reference
- `one-demoapp/references/06-mood-light-music-aroma.md` — Mood light, music & aroma reference
- `one-demoapp/references/07-ota-download-programs.md` — OTA & download programs reference
- `one-demoapp/references/08-nfc-production-testing.md` — NFC & production testing reference
- `one-demoapp-changelog/SKILL.md` — This changelog skill
- `one-demoapp-timelog/SKILL.md` — Time log skill
- `skills.md` — Central skills index

**Skills Affected:** All (initial creation)

**Update Status:** Done
