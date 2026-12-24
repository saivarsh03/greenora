# Greenora `lib/` Architecture

This project follows a clean, reusable **feature-first** Flutter structure:

| Folder | Responsibility |
| --- | --- |
| `app/config/` | App-wide runtime config (`app_config.dart`). |
| `app/router/` | Declarative `go_router` configuration and typed route names/paths. |
| `app/theme/` | Material 3 light/dark themes, colors, spacing, typography (`theme.dart` barrel). |
| `core/constants/` | Shared constants, asset paths, and reusable UI strings (`constants.dart` barrel). |
| `core/errors/` | Typed application exceptions. |
| `core/network/` | HTTP client (`dio`) wrapper for future remote sync. |
| `core/services/` | Reusable app services such as local storage and location (`services.dart` barrel). |
| `core/utils/` | Validators, formatters, and pure helper utilities. |
| `core/widgets/` | Shared, feature-agnostic UI components (`widgets.dart` barrel). |
| `data/datasources/` | Local seed/database sources and future remote data sources. |
| `data/models/` | Immutable data models with JSON serialization. |
| `data/repositories/` | Repository interfaces and offline-first implementations. |
| `features/<name>/screens/` | Full-page screens for each feature. |
| `features/<name>/widgets/` | Reusable widgets scoped to a single feature. |
| `features/<name>/providers/` | Riverpod providers/controllers managing feature state. |

## Assets & Tests

- `../assets/{images,icons,illustrations,animations,fonts,data}/` holds static media and optional seed JSON.
  Register `assets/data/` and `assets/fonts/` in `pubspec.yaml` when files are added to them.
- `../test/{helpers,unit,widget,navigation}/` mirrors the architecture for deterministic testing.
