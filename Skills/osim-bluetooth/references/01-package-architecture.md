# Package Architecture

## Overview

osim_bluetooth is a shared Flutter package following **Clean Architecture** principles. It provides a layered BLE communication stack that isolates external library dependencies (flutter_blue_plus) behind well-defined boundaries, allowing consuming apps to work with clean domain models and high-level APIs.

## Directory Structure

```
lib/
├── osim_bluetooth.dart          # Main library entry point (25 exports)
├── helper_ui.dart               # UI component exports
│
├── domain/                      # Pure business logic and models
│   └── models/
│       ├── ble_device_model.dart            # Core device entity (Freezed)
│       ├── ble_device_characteristic.dart   # Characteristic definitions
│       ├── ble_write_event.dart             # Write operation events (Freezed)
│       ├── device_bluetooth_state.dart      # Bluetooth adapter state enum
│       ├── rssi_quality.dart                # Signal quality classification
│       ├── ble_profile/                     # Device profile system
│       │   ├── base/ble_profile.dart        # Abstract base (545 lines)
│       │   └── ble_profile_service.dart     # Service/char definitions
│       └── state_diff/                      # Response diff pipeline
│           ├── classifier/                  # Response type classifiers
│           ├── engine/                      # Diff computation
│           └── interpretation/              # Human-readable interpretation
│
├── dto/                         # Data Transfer Objects
│   ├── flutter_blue_plus/       # FBP type wrappers (anti-corruption)
│   └── state_diff/              # Diff result DTOs
│
├── exceptions/                  # Exception hierarchy
│   ├── base/ble_exception.dart  # Abstract base
│   ├── ble_device_exceptions.dart    # Domain-level errors
│   └── flutter_blue_plus_exceptions.dart  # Service-level errors
│
├── logger/                      # Telemetry infrastructure
│   ├── ble_logger.dart          # Main logger (686 lines)
│   └── ble_lifecycle_logger.dart # App lifecycle observer
│
├── repository/                  # Data coordination layer
│   ├── ble_repository.dart      # Single source of truth (653 lines)
│   └── mappers/
│       └── ble_device_mapper.dart  # FBPEntity → BleDeviceModel
│
├── services/                    # External service wrappers
│   └── ble_service.dart         # flutter_blue_plus wrapper (174 lines)
│
└── ui/                          # Flutter widgets
    └── ble_diff_overlay_text.dart  # Diff overlay display
```

## Layer Dependency Rules

```
Domain Models ← depends on NOTHING (pure business logic)
     ↑
     │ used by all layers
     ↓
BleService ← depends on flutter_blue_plus, DTOs
     ↑
BleRepository ← depends on BleService, Mapper, Logger, Domain
     ↑
BleProfile ← depends on BleRepository, Domain, State Diff
     ↑
Consuming App (one_demoapp, oneapp_user)
```

**Hard rules:**
- Domain layer has zero external dependencies
- Only BleService touches flutter_blue_plus directly
- Only BleRepository touches BleService directly
- BleProfile accesses BLE through BleRepository
- DTOs wrap external types at the boundary

## Package Exports

**`osim_bluetooth.dart`** — Main entry point, exports 25 public APIs:
- All domain models (BleDeviceModel, BleDeviceCharacteristic, BleWriteEvent, etc.)
- BLE profile system (BleProfile, BleProfileService)
- State diff system (classifiers, differ, interpreter, schema)
- DTOs (FBPEntity, BleByteDiff)
- Exceptions (all types)
- Logger (BleLogger, BleLifecycleLogger)
- Repository and mapper
- BleService

**`helper_ui.dart`** — Exports UI components separately (BleDiffOverlayText)

## Dependencies (pubspec.yaml)

| Dependency | Version | Purpose |
|------------|---------|---------|
| flutter_blue_plus | ^1.36.8 | Raw BLE operations |
| freezed | ^3.2.3 | Immutable model code generation |
| freezed_annotation | ^3.1.0 | Freezed annotations |
| intl | ^0.20.2 | Date/time formatting (logging) |
| logger | ^2.6.2 | Structured logging |
| osim_utils | path: ../osim_utils | Shared utilities |
| osim_core | path: ../osim_core | Core models/enums |
| sembast | ^3.8.5 | Embedded DB for log persistence |
| version | ^3.0.2 | Semantic version parsing |

## Assets

- `assets/mainboard_response.json` — Protocol schema for state diff interpretation. Loaded at runtime by BleProfile when connecting. Defines byte-by-byte field mappings for mainboard status reports.

## Naming Conventions

- **Files:** `snake_case.dart`
- **Classes:** `PascalCase`
- **Generated files:** `*.freezed.dart`, `*.g.dart` — never edit manually
- **Enums:** `PascalCase` with `camelCase` values
- **Abbreviations:** BLE, FBP, DTO, GATT, MTU, RSSI — used consistently

## Development Workflow

### Adding a new feature

1. Define domain models in `domain/models/`
2. Add DTOs in `dto/` if wrapping external types
3. Update BleService if new low-level BLE operations needed
4. Update BleRepository for coordination logic
5. Run `dart run build_runner build --delete-conflicting-outputs` if Freezed models changed

### Testing

- Unit tests for Repository, Profiles, and Mappers
- Run with `flutter test`
- Analysis with `flutter analyze`
