# StoryLua

**StoryLua** is a Flutter application for creating stories and comics with AI, styled with a comic-book design system featuring bold ink outlines, newsprint and noir surfaces, and comic-inspired typography.

## Tech Stack

- **Framework**: Flutter (Dart SDK `^3.8.0`)
- **State Management**: `flutter_riverpod` & `riverpod_annotation`
- **Navigation**: `go_router` (`lib/app_router.dart`)
- **Networking**: `dio`, `retrofit`, `retrofit_generator`
- **Models & Codegen**: `freezed`, `freezed_annotation`, `json_serializable`, `json_annotation`, `build_runner`
- **Design & Typography**: `google_fonts` (`Bangers` for display/SFX headings & `Comic Neue` for readable dialogue, captions, and UI)

## Design System

Located in `lib/core/design/`:

- `app_colors.dart` — `AppColors` comic palette (pop-art accents, newsprint light mode, midnight noir dark mode, semantic colors)
- `typography.dart` — `AppTypography` Material `TextTheme` plus `sfxStyle`, `speechBubbleStyle`, and `captionStyle`
- `app_theme.dart` — `AppTheme.light` and `AppTheme.dark` with comic-panel borders and button/input styling
- `design.dart` — barrel export for the design system

## Getting Started

```bash
flutter pub get
flutter run
```

### Code Generation

When adding or modifying Freezed, JSON Serializable, or Retrofit models/clients:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Static Analysis & Tests

```bash
flutter analyze
flutter test
```
