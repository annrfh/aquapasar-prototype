# Dev Log: ThemeAssets - Phase 1 Setup, Theme, and Art (T1.1-T1.3)

**Date and Time:** 2026-12-31 19:40  
**Agent:** Gemini Helium (High)  
**Moderator:** Alex  
**Status:** Work in Progress

## 1. Objective

Implement Phase 1 tasks T1.1 through T1.3 (up to Checkpoint A): project dependencies and app shell setup, design tokens and bundled fonts, and extracted art assets with the `ProductArt` widget.

## 2. Reference Documents

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` (Sections 1-5, Phase 1)
- `ongoing-aquapasar-design/design/Welcome.dc.html`
- `ongoing-aquapasar-design/design/Depth.dc.html`
- `ongoing-aquapasar-design/design/Market.dc.html`
- `ongoing-aquapasar-design/design/Sell.dc.html`
- `ongoing-aquapasar-design/design/Summary.dc.html`
- `docs/design_reference/01 - Welcome.png`, `07 - Grower - home.png`, `15 - Buyer - market.png`

## 3. Changes Made

### T1.1 Project setup
- **Files Created:** `lib/app/app.dart`, `docs/logs/dev_logs/2026-12-31_ThemeAssets_Phase-1-setup-theme-art.md`
- **Files Modified:** `pubspec.yaml`, `pubspec.lock`, `lib/main.dart`, `test/widget_test.dart`
- **Impact to other modules:** Added `flutter_riverpod`, `go_router`, `flutter_svg`, and dev dependency `integration_test` (Flutter SDK). Replaced counter app with `ProviderScope` wrapping `AquaPasarApp` (using `package:material_ui/material_ui.dart`).

### T1.2 Theme
- **Files Created:** `lib/core/theme/app_colors.dart`, `lib/core/theme/app_text.dart`, `lib/core/theme/app_metrics.dart`, `lib/core/theme/app_theme.dart`, `assets/fonts/Baloo2-SemiBold.ttf`, `assets/fonts/Baloo2-Bold.ttf`, `assets/fonts/Baloo2-OFL.txt`, `assets/fonts/Nunito-SemiBold.ttf`, `assets/fonts/Nunito-Bold.ttf`, `assets/fonts/Nunito-OFL.txt`, `test/theme_test.dart`
- **Files Modified:** `pubspec.yaml`, `lib/app/app.dart`
- **Impact to other modules:** Bundled static OFL fonts offline (`Baloo 2` and `Nunito`, weights 600/700) and applied `AppTheme.light` in `AquaPasarApp`.

## 4. Technical Decisions & Deviations

- Kept `package:material_ui/material_ui.dart` throughout instead of mixing in `package:flutter/material.dart`, per plan rule 6.
- Kept existing package name `aqua_pasar__flutter_app`; `flutter analyze` reports one pre-existing `info` lint (`package_names`) at `pubspec.yaml:1:7` with zero Dart errors or warnings.
- Bundled static TTF files (600 and 700 weights) from Google Fonts (`fonts.gstatic.com`) rather than variable fonts so `FontWeight.w600` and `FontWeight.w700` map reliably across Android devices without explicit `fontVariations`. Included both `OFL.txt` licenses from `github.com/google/fonts`.

## 5. Phase Deliverables

| Deliverable | Completion | Description |
|---|---|---|
| T1.1 Project setup | ✅ | Dependencies added (`flutter_riverpod 3.5.0`, `go_router 18.2.1`, `flutter_svg 2.6.0`, `integration_test`), `lib/main.dart` wraps `AquaPasarApp` in `ProviderScope`, starter test replaced with launch test. Committed as `772e865`. |
| T1.2 Theme | ✅ | Created `app_colors.dart`, `app_text.dart`, `app_metrics.dart`, `app_theme.dart`; bundled static Baloo 2 & Nunito fonts + OFL licenses in `assets/fonts/`; wired `AppTheme.light` in `app.dart`. |
| T1.3 Art | Pending | In progress. |

## 6. Next Steps / Known Issues

- Continue to T1.3 (decode 4 PNGs, export inline SVGs with embedded gradients, create `shared/widgets/product_art.dart`).

HANDOFF
Last completed task: T1.2
Last commit hash: (pending commit)
Next task: T1.3
Gate result (format / analyze / test): format pass / analyze 0 errors, 0 warnings, 1 pre-existing info (`package_names` on `pubspec.yaml:1:7`) / test 2/2 pass
Public names added (classes, providers, routes): `AquaPasarApp`, `AppColors`, `AppText`, `AppMetrics`, `AppTheme`
Deviations from plan: Used static TTF weights (600/700) from Google Fonts for reliable Android font weight rendering.
Open problems: None
Files half-edited (should be none): None
