# Code Generation & Routing

## Code Generation

Uses **Freezed + json_serializable** for immutable value objects.

**Build command:**
```bash
dart run build_runner build --build-filter="lib/path/to/model.g.dart"
```

**Never edit:** `*.g.dart`, `*.freezed.dart`, `objectbox.g.dart`

**Freezed model example:**
```dart
@freezed
class AuthToken with _$AuthToken {
  const factory AuthToken({
    @Default('') String accessToken,
    @Default('') String refreshToken,
  }) = _AuthToken;

  factory AuthToken.fromJson(Map<String, dynamic> json) =>
      _$AuthTokenFromJson(json);
}
```

**JSON serializable model example:**
```dart
@JsonSerializable()
class Warranty {
  const Warranty({this.warrantyDate, this.productType});

  factory Warranty.fromJson(Map<String, dynamic> json) =>
      _$WarrantyFromJson(json);

  @JsonKey(name: 'warrantyDate')
  final String? warrantyDate;
  final String? productType;

  Map<String, dynamic> toJson() => _$WarrantyToJson(this);
}
```

---

## Routing (GoRouter)

**Configuration:** `lib/route/app_route_config.dart`

Structure uses `StatefulShellRoute.indexedStack` for main tabs:
- Devices (home)
- Well-being
- Store
- Profile

**Navigation wrapper:** `AppNavigator.goNamed(routeName, extra: data)`
**Route constants:** `AppRoute` enum with nested routes
**Access router:** `AppRouteConfig.routerConfig`
**Route parameters:** Use typed route parameters with `GoRouterState`
**Route modules:** Organized in `lib/route/modules/`
**Traffic checker:** Auth/region validation at redirect level

**Strongly-typed route arguments** for subapp navigation:
- `MassageDetailRouteArgs`, `MassagePreparationRouteArgs`, `RppgMeasurementRouteArgs`, etc.
- Located in `lib/one_subapp/route/one_routes_args.dart`
