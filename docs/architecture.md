# Acadex Architecture (Phase 1)

Acadex follows a **feature-first MVVM** architecture powered by **Riverpod**, **go_router**, and **Material 3**.

## Folder Structure

- `lib/main.dart`: Application entry point wrapping `AcadexApp` in Riverpod's `ProviderScope`.
- `lib/app/app.dart`: Root `ConsumerWidget` configuring `MaterialApp.router`, Material 3 light/dark themes, and `appRouterProvider`.
- `lib/core/`: Shared, feature-agnostic infrastructure:
  - `constants/`: App-wide constants and route paths.
  - `router/`: Centralized `go_router` configuration (`appRouterProvider`).
  - `theme/`: Material 3 `ThemeData` definitions.
  - `widgets/`: Reusable UI components.
  - `utils/`: Shared helpers and formatters.
- `lib/features/<feature>/`: Self-contained feature modules organized by MVVM:
  - `model/`: Immutable state and domain/data models.
  - `viewmodel/`: Riverpod `Notifier` / `AsyncNotifier` classes managing state.
  - `view/`: Flutter widgets and screens consuming ViewModels.
  - `data/`: Feature repositories and data sources (to be added in later phases).

## Asset Naming Conventions

- `assets/images/`: Raster/vector illustrations using `snake_case` (e.g., `empty_notes.png`).
- `assets/icons/`: App and feature icons using `snake_case` (e.g., `ic_acadex.svg`).
- `assets/fonts/`: Custom font files if added later.
