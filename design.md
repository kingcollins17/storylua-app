# StoryLua Comic Design System

StoryLua uses a **neo-brutalist comic-book design system** built around crisp India-ink outlines, hard non-blurred offset shadows, tactile 3D press-down interactions, warm newsprint surfaces (light mode), midnight noir surfaces (dark mode), and expressive pop-art accents.

All design tokens and core primitives live under `lib/core/design/`:
- `app_colors.dart` — Color palette (`AppColors`)
- `typography.dart` — Font pairings & text scale (`AppTypography`)
- `app_theme.dart` — Material 3 light/dark `ThemeData` (`AppTheme`)
- `widgets/comic_panel.dart` — Reusable comic UI primitives (`ComicPressable`, `ComicPanel`, `ComicPillButton`, `ComicRibbonTag`)
- `design.dart` — Barrel export

---

## 1. Core Design Principles

1. **Ink Outlines Everywhere**: Containers, buttons, inputs, and badges use bold `2.0px` (`AppTheme.borderWidth`) solid borders (`inkBlack` in light mode, `chalkWhite` in dark mode).
2. **Hard Offset Drop Shadows**: Elevation is communicated with zero-blur `BoxShadow` offsets (typically `Offset(2, 2)`, `Offset(3, 3)`, `Offset(4, 4)`, or `Offset(5, 5)`), never soft Material shadows (`elevation: 0`).
3. **Tactile 3D Press Physics**: Interactive widgets (`ComicPressable`, `ComicPanel`, `ComicPillButton`) translate down-right by their `shadowOffset` over `70ms` (`Curves.easeOut`) while collapsing their shadow to `Offset.zero`, simulating pressing a physical comic panel into the page.
4. **Sharp vs. Pill Geometry**: Core panels and buttons default to sharp `borderRadius: 0` (or `AppTheme.panelRadius = 12.0` for Material theme inputs/cards), while tags (`ComicRibbonTag`) use `999` pill radius.

---

## 2. Color Tokens (`AppColors`)

### Brand & Pop-Art Accents
| Token | Hex | Usage |
|---|---|---|
| `comicRed` | `#E63946` | Primary hero / Material `primary`, destructive actions, active status badges |
| `comicYellow` | `#FFD60A` | Primary CTAs (`ComicPillButton`, `Create New Comic`, `View Blueprint`), headers, dark-mode panel shadows |
| `comicBlue` | `#1D63FF` | Secondary actions, prompt suggestion chips, focused input border (light mode) |
| `comicPurple` | `#7B2CBF` | AI-generation magic highlights, Solana/feature badges |
| `comicCyan` | `#00B4D8` | Electric cyan interactive highlights, `tertiaryContainer` |
| `comicTeal` | `#4E9F8E` | Signature header & story card background, native splash background |
| `comicCoral` | `#EB7356` | Warm pop accent (settings icons, decorative bubbles) |

### Light Mode (Newsprint & Ink)
| Token | Hex | Usage |
|---|---|---|
| `paperBackground` | `#FFFBF0` | Scaffold / page background |
| `panelSurface` | `#FFFFFF` | Default `ComicPanel`, inputs, speech bubbles |
| `panelSurfaceAlt` | `#FFF2CC` | Secondary narration boxes, status strips, highlight cards |
| `inkBlack` | `#121216` | Primary text, borders, hard drop shadows |
| `inkMuted` | `#4E4E5A` | Secondary text, captions, metadata |
| `halftoneLight` | `#E9E0C9` | Subtle halftone / `outlineVariant` tint |

### Dark Mode (Midnight Noir Comic)
| Token | Hex | Usage |
|---|---|---|
| `noirBackground` | `#12131A` | Scaffold / page background, dark native splash background |
| `noirSurface` | `#1C1E29` | Default dark `ComicPanel`, inputs |
| `noirSurfaceAlt` | `#262938` | Elevated dark panel / secondary surface |
| `chalkWhite` | `#FAF7EE` | Primary text and panel borders in dark mode |
| `chalkMuted` | `#A9AAB8` | Secondary text in dark mode |
| `halftoneDark` | `#2B2E3E` | Subtle halftone / `outlineVariant` tint |

### Semantic Status Colors
| Token | Hex | Usage |
|---|---|---|
| `success` | `#16A34A` | AI ready tags, copied/success toasts |
| `warning` | `#F59E0B` | Warning flushbars/banners |
| `error` | `#DC2626` | Error borders, error flushbars |
| `info` | `#0284C7` | Info flushbars/toasts |

---

## 3. Typography (`AppTypography`)

StoryLua pairs two Google Fonts via `google_fonts`:
- **Display / Cover Titles**: `Bangers` — punchy, high-impact comic lettering.
- **UI / Narration / Dialogue**: `Comic Neue` — clean, legible comic body copy and controls.

### Material `TextTheme` Scale
| Role | Font | Size | Weight | Height | Letter Spacing |
|---|---|---|---|---|---|
| `displayLarge` | `Bangers` | `52` | regular | `1.05` | `1.5` |
| `displayMedium` | `Bangers` | `40` | regular | `1.08` | `1.2` |
| `displaySmall` | `Bangers` | `32` | regular | `1.10` | `1.0` |
| `headlineLarge` | `Bangers` | `28` | regular | `1.15` | `0.9` |
| `headlineMedium` | `Comic Neue` | `24` | `w700` | `1.20` | — |
| `headlineSmall` | `Comic Neue` | `20` | `w700` | `1.25` | — |
| `titleLarge` | `Comic Neue` | `18` | `w700` | `1.30` | — |
| `titleMedium` | `Comic Neue` | `16` | `w700` | `1.35` | — |
| `titleSmall` | `Comic Neue` | `14` | `w700` | `1.35` | — |
| `bodyLarge` | `Comic Neue` | `16` | `w600` | `1.50` | — |
| `bodyMedium` | `Comic Neue` | `14` | `w400` | `1.45` | — |
| `bodySmall` | `Comic Neue` | `12` | `w400` | `1.40` | — |
| `labelLarge` | `Comic Neue` | `14` | `w700` | — | `0.5` |
| `labelMedium` | `Comic Neue` | `12` | `w700` | — | `0.4` |
| `labelSmall` | `Comic Neue` | `11` | `w700` | — | `0.3` |

### Custom Comic Text Helpers
- `AppTypography.sfxStyle({color: comicYellow, fontSize: 24})` — `Bangers`, `letterSpacing: 1.6`, hard `inkBlack` shadow at `Offset(2, 2)`.
- `AppTypography.speechBubbleStyle({color: inkBlack, fontSize: 15})` — `Comic Neue`, `w700`, `height: 1.35`.
- `AppTypography.captionStyle({color: inkBlack, fontSize: 13})` — `Comic Neue`, `w700`, `FontStyle.italic`, `height: 1.35`.

---

## 4. Layout, Shape & Elevation Tokens (`AppTheme`)

- **Border Width**: `AppTheme.borderWidth = 2.0` (top bars use `2.5` bottom border).
- **Theme Border Radius**: `AppTheme.panelRadius = 12.0` (used for Material `CardThemeData`, `FilledButton`, `ElevatedButton`, `OutlinedButton`, and `InputDecorationTheme`; `FloatingActionButton` uses `14.0`).
- **Focused Input Border**: `borderWidth + 0.5` (`2.5px`) in `comicBlue` (light) or `comicYellow` (dark).
- **Elevation**: Always `0` on Material widgets; depth is rendered via hard `BoxShadow` offsets (`Offset(2, 2)` for compact badges/icon buttons, `Offset(3, 3)`–`Offset(4, 4)` for cards/CTAs, `Offset(5, 5)` for dialogs/sheets).
- **Panel Shadows by Mode**:
  - Light mode: `inkBlack`
  - Dark mode: `comicYellow` on `ComicPanel` (`inkBlack` on `ComicPillButton`)

---

## 5. Core UI Primitives (`lib/core/design/widgets/comic_panel.dart`)

- **`ComicPressable` / `ComicPressable.builder`**:
  - Wraps any tappable neo-brutalist widget.
  - Default `shadowOffset: Offset(3, 3)`, `duration: 70ms`, `Curves.easeOut`.
  - Translates child by `shadowOffset` on press down and exposes `isPressed` to collapse the shadow.
- **`ComicPanel`**:
  - Standard bordered container with hard shadow and optional `onTap` press animation.
  - Defaults: `padding: EdgeInsets.all(16)`, `borderRadius: 0`, `borderWidth: 2.0`, `shadowOffset: Offset(4, 4)`.
- **`ComicPillButton`**:
  - Primary action button with optional leading `icon`, `2.0px` border, and `Offset(4, 4)` shadow.
  - Defaults: `backgroundColor: AppColors.comicYellow`, `foregroundColor: AppColors.inkBlack`, `fontSize: 14`.
- **`ComicRibbonTag`**:
  - Uppercase pill badge (`borderRadius: 999`, `1.5px` `inkBlack` border) for statuses and categories (e.g., `AI READY`, `INKING...`, `SCI-FI`, `SOLANA WALLET`, `SAVED ACCOUNT`).

---

## 6. Screen & Feedback Patterns

- **Top Headers**: Full-width `AppColors.comicTeal` banner with a `2.5px` bottom border, `ComicPanel` back button (`panelSurface`), and a `ComicPanel` yellow title box (`comicYellow`).
- **Dialogs & Bottom Sheets**: Transparent `Dialog` / `showModalBottomSheet` wrapping a `ComicPanel` (`shadowOffset: Offset(5, 5)`) with `ComicPillButton` actions.
- **Toasts & Flushbars (`lib/core/extensions/context_extensions.dart`)**: `showComicToast` and `showComicFlushbar` render comic-bordered overlay banners styled with `ComicMessageType` (`info`, `success`, `warning`, `error`).

