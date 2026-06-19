---
name: osim-bluetooth
description: |
  Shared Flutter package for BLE (Bluetooth Low Energy) communication with OSIM massage chairs.
  Triggers when working within /Users/home/Documents/Dev/flutter_dev/oneapp/shared/osim_bluetooth
  or when the user mentions: osim_bluetooth, osim bluetooth, BLE package, bluetooth shared package,
  flutter_blue_plus wrapper, BLE service, BLE repository, BLE profile, shared BLE module,
  ble_service.dart, ble_repository.dart, ble_profile.dart, BLE logging, BLE state diff,
  bluetooth connection, BLE device model, BLE exceptions, or any work on the shared BLE
  communication layer used by OSIM apps. Use this skill whenever the user is working on
  BLE-related shared code, asking about BLE architecture, device profiles, or needs context
  about how the bluetooth layer works — even if they don't explicitly ask for the skill.
---

# osim_bluetooth — Shared Flutter BLE Communication Package

## Project Overview

A shared Flutter package providing a complete BLE (Bluetooth Low Energy) communication layer for OSIM massage chair apps. It wraps `flutter_blue_plus` behind clean architecture layers — giving consuming apps a high-level API for scanning, connecting, reading, writing, subscribing, and monitoring BLE devices without touching raw bluetooth APIs directly.

**Project Root:** `/Users/home/Documents/Dev/flutter_dev/oneapp/shared/osim_bluetooth`

Used by: `one_demoapp`, `oneapp_user`, and other OSIM Flutter projects via path dependency.

## Tech Stack

- **Framework:** Flutter (Dart)
- **BLE Library:** flutter_blue_plus ^1.36.8
- **Immutability:** Freezed ^3.2.3 (code-generated immutable models)
- **Logging:** logger ^2.6.2 (multi-output with file persistence)
- **Storage:** sembast ^3.8.5 (embedded NoSQL for log files)
- **Shared Dependencies:** osim_utils, osim_core (sibling packages)
- **Code Generation:** build_runner for Freezed models

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────┐
│  Consuming App (one_demoapp, oneapp_user)               │
│  - Creates device-specific BleProfile subclass          │
│  - Uses BleRepository for connection management         │
└──────────────────────┬──────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────┐
│  BleProfile (Abstract Base — 545 lines)                 │
│  - connect/disconnect lifecycle                         │
│  - GATT read/write/subscribe with retry                 │
│  - State diff stream for protocol monitoring            │
└──────────────────────┬──────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────┐
│  BleRepository (Single Source of Truth — 653 lines)     │
│  - Device caching (scanned + connected)                 │
│  - Connection lifecycle with 5-retry loop               │
│  - RSSI monitoring, unexpected disconnect handling      │
│  - Reactive streams (scanResults, connectedDevices)     │
└──────────────────────┬──────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────┐
│  BleService (Thin Wrapper — 174 lines)                  │
│  - Direct flutter_blue_plus API calls                   │
│  - Returns FBPEntity DTOs, never domain models          │
└──────────────────────┬──────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────┐
│  flutter_blue_plus (External Library)                   │
└─────────────────────────────────────────────────────────┘

Cross-cutting: BleLogger (686 lines) + Exception Hierarchy
Optional:      State Diff Pipeline (classify → diff → interpret)
```

## Key Patterns & Conventions

- **Repository Pattern** — BleRepository is the ONLY layer that touches BleService. All other code goes through Repository.
- **Anti-Corruption Layer** — FBPEntity DTOs wrap flutter_blue_plus types. If the library API changes, only the DTO + mapper need updates.
- **Abstract Profile Base** — Device-specific logic lives in BleProfile subclasses. The base handles connection, retry, GATT ops.
- **Immutable Models** — All domain models and DTOs use Freezed for immutability and copyWith.
- **Stream-Based Communication** — Scan results, connection state, notifications, and diffs all flow via Dart Streams.
- **Structured Exception Hierarchy** — BleException base with device-level and service-level subtypes.
- **Write-with-Retry** — Exponential backoff with jitter for reliable BLE writes (in BleProfile).
- **Protocol Diff Pipeline** — Classify responses → compute byte diffs → interpret via JSON schema.

## Reference Files

| # | Topic | Description |
|---|-------|-------------|
| 01 | [Package Architecture](references/01-package-architecture.md) | Directory structure, layer rules, exports, dependency flow, conventions |
| 02 | [Service & Repository](references/02-service-repository.md) | BleService wrapper, BleRepository caching/streams/lifecycle, BleDeviceMapper |
| 03 | [Domain Models](references/03-domain-models.md) | BleDeviceModel, characteristics, write events, bluetooth state, RSSI, DTOs |
| 04 | [BLE Profile](references/04-ble-profile.md) | Abstract base class, connection flow, GATT operations, write-with-retry, lifecycle hooks |
| 05 | [State Diff System](references/05-state-diff-system.md) | Response classifiers, diff engine, protocol schema, byte interpreter |
| 06 | [Logging & Exceptions](references/06-logging-exceptions.md) | BleLogger (30+ methods), BleLifecycleLogger, exception hierarchy |

Read reference files as needed based on the user's question. Start with 01 for orientation, then jump to the relevant domain.

## Quick Start

### Adding a New Device Profile

1. Define services in `domain/models/ble_profile/` — create a class with `BleProfileService` definitions listing UUIDs and characteristic properties
2. Create a profile subclass extending `BleProfile` — override `profileServices`, implement device-specific operations
3. Use `connect()`, `write()`, `read()`, `notifications()` from the base class
4. See reference [04-ble-profile.md](references/04-ble-profile.md) for the full pattern

### Reading/Writing Characteristics

All GATT operations flow through BleRepository (via BleProfile):
- `read(serviceUuid, charUuid)` — read with retry
- `write(serviceUuid, charUuid, data)` — simple write
- `writeWithRetries(...)` — write with ACK waiting and exponential backoff
- `notifications(serviceUuid, charUuid)` — subscribe to notifications stream

### Running Code Generation

After modifying Freezed models:
```bash
cd /Users/home/Documents/Dev/flutter_dev/oneapp/shared/osim_bluetooth
dart run build_runner build --delete-conflicting-outputs
```
