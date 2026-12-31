# Dev Log: ThemeAssets - Phase 1 Setup, Theme, and Art (T1.1-T1.3)

**Date and Time:** 2026-12-31 19:40  
**Agent:** Gemini Helium (High)  
**Moderator:** Alex  
**Status:** Completed (Phase 1 Checkpoint B reached)

## 1. Objective

Implement Phase 1 tasks T1.1 through T1.6: project dependencies and app shell setup, design tokens and bundled fonts, extracted art assets with `ProductArt`, page structure widgets, control widgets, display/navigation/state widgets, and widget tests.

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

### T1.3 Art
- **Files Created:**
  - `assets/art/kangkung.png` (180x169, decoded from `Depth.dc.html`)
  - `assets/art/lettuce.png` (180x169, decoded from `Depth.dc.html`)
  - `assets/art/catfish.png` (180x145, decoded from `Market.dc.html`)
  - `assets/art/fish_general.png` (180x145, decoded from `Market.dc.html`)
  - `assets/art/tilapia.svg`, `assets/art/leaf.svg`, `assets/art/logo.svg`, `assets/art/role_grower.svg`, `assets/art/role_buyer.svg` (self-contained `#f`/`#l` gradients)
  - `assets/art/nav_home.svg`, `assets/art/nav_sell.svg`, `assets/art/nav_orders.svg`, `assets/art/nav_market.svg`
  - `assets/art/icon_camera.svg`, `assets/art/icon_truck.svg`, `assets/art/icon_cash.svg`
  - `lib/shared/widgets/product_art.dart`
  - `test/product_art_test.dart`
- **Files Modified:** `pubspec.yaml` (declared `assets/art/`)
- **Impact to other modules:** Provides offline art assets and `ProductArt` lookup with fallbacks (`fish_general.png` for unknown fish, `leaf.svg` for unknown vegetables). No base64 embedded in Dart.

### T1.4 Page structure
- **Files Created:** `lib/shared/widgets/scallop_edge.dart`, `lib/shared/widgets/app_header.dart`, `lib/shared/widgets/app_card.dart`, `lib/shared/widgets/app_page.dart`
- **Impact to other modules:** Provides reusable page scaffold, scalloped teal gradient header, and elevated/tappable card primitives using only `AppColors`, `AppText`, and `AppMetrics`. Committed as `dee131c`.

### T1.5 Controls
- **Files Created:** `lib/shared/widgets/back_chip.dart`, `lib/shared/widgets/app_button.dart`, `lib/shared/widgets/app_text_field.dart`, `lib/shared/widgets/choice_chip_row.dart`, `lib/shared/widgets/quantity_stepper.dart`
- **Files Modified:** `lib/shared/widgets/app_header.dart` (reuses `BackChip`)
- **Impact to other modules:** Provides pill buttons (teal, coral, white, dangerText; loading/disabled), text fields with inline error support, equal-width chip rows, bounded quantity stepper, and 48 dp header back chip. Committed as `c763a1d`.

### T1.6 Display and navigation pieces
- **Files Created:** `lib/shared/widgets/status_chip.dart`, `lib/shared/widgets/product_row.dart`, `lib/shared/widgets/order_progress.dart`, `lib/shared/widgets/grower_nav_bar.dart`, `lib/shared/widgets/buyer_nav_bar.dart`, `lib/shared/widgets/state_views.dart`, `test/shared_widgets_test.dart`
- **Impact to other modules:** Provides status chips, reusable produce rows, 3-step order progress indicator, grower bottom nav bar with raised centre Sell button (proper `Stack` hit-testing), buyer bottom nav bar, loading/empty/error views, and widget tests covering button loading/disabled states, stepper min/max limits, nav selection, and 320/430 dp + 1.3× text layout smoke checks.

## 4. Technical Decisions & Deviations

- Kept `package:material_ui/material_ui.dart` throughout instead of mixing in `package:flutter/material.dart`, per plan rule 6.
- Kept existing package name `aqua_pasar__flutter_app`; `flutter analyze` reports one pre-existing `info` lint (`package_names`) at `pubspec.yaml:1:7` with zero Dart errors or warnings.
- Bundled static TTF files (600 and 700 weights) from Google Fonts (`fonts.gstatic.com`) rather than variable fonts so `FontWeight.w600` and `FontWeight.w700` map reliably across Android devices without explicit `fontVariations`. Included both `OFL.txt` licenses from `github.com/google/fonts`.
- Exported nav and UI icon SVGs with `#10302F` / `#0E6B73` stroke colors instead of `currentColor` for predictable rendering and tinting in `flutter_svg`.
- Used `Material(type: MaterialType.transparency)` and `AppColors` tokens exclusively across all shared widgets so zero raw `Color(0x...)` or `Colors.*` references exist outside `core/theme/`.
- Built `GrowerNavBar` raised centre Sell pill using `Stack(clipBehavior: Clip.none)` with `Positioned(top: 0)` inside an expanded hit-test box so taps on the raised top portion register cleanly.

## 5. Phase Deliverables

| Deliverable | Completion | Description |
|---|---|---|
| T1.1 Project setup | ✅ | Dependencies added (`flutter_riverpod 3.5.0`, `go_router 18.2.1`, `flutter_svg 2.6.0`, `integration_test`), `lib/main.dart` wraps `AquaPasarApp` in `ProviderScope`, starter test replaced with launch test. Committed as `772e865`. |
| T1.2 Theme | ✅ | Created `app_colors.dart`, `app_text.dart`, `app_metrics.dart`, `app_theme.dart`; bundled static Baloo 2 & Nunito fonts + OFL licenses in `assets/fonts/`; wired `AppTheme.light` in `app.dart`. Committed as `be479f6`. |
| T1.3 Art | ✅ | Decoded 4 PNGs, exported 12 SVGs with self-contained gradients, registered `assets/art/`, created `ProductArt` and asset rendering test. Committed as `6f54143` (Checkpoint A PASSED, `828fe2e`). |
| T1.4 Page structure | ✅ | Created `scallop_edge.dart`, `app_header.dart`, `app_card.dart`, `app_page.dart`. Committed as `dee131c`. |
| T1.5 Controls | ✅ | Created `back_chip.dart`, `app_button.dart`, `app_text_field.dart`, `choice_chip_row.dart`, `quantity_stepper.dart`; updated `app_header.dart` to reuse `BackChip`. Committed as `c763a1d`. |
| T1.6 Display and navigation pieces | ✅ | Created `status_chip.dart`, `product_row.dart`, `order_progress.dart`, `grower_nav_bar.dart`, `buyer_nav_bar.dart`, `state_views.dart`, and `test/shared_widgets_test.dart`. Committed as `df2346f`, followed by double-check geometry fixes. Ready for Checkpoint B. |

## 6. Next Steps / Known Issues

- Stopped at **Phase 1 Checkpoint B** per moderator instructions. Do not start Phase 2 (`T2.1`) until the Tester Agent completes Checkpoint B QA.
- Double-check fixes applied after `df2346f`: seamless scallop radius in `scallop_edge.dart` (no 3 px gap), proportional `LayoutBuilder` width cap + `FittedBox` on `GrowerNavBar` raised `Sell` button (no overlap at 320 dp + 1.3× text), and `minWidth: 48` on tappable `AppCard`.
- Tester Agent focus: verify shared widgets at 320 and 430 dp wide and 1.3× text scaling, confirm all touch targets are at least 48 dp, confirm zero sample data or raw color values in `lib/shared/widgets/`, and verify offline font rendering/SVG shading visually.

HANDOFF
Last completed task: T1.6 (Phase 1 Checkpoint B reached + double-check fixes)
Last commit hash: see `git log -n 1` (previous: `df2346f` T1.6)
Next task: Phase 2, T2.1 (after Checkpoint B tester sign-off)
Gate result (format / analyze / test): format pass (26 files, 7 formatted) / analyze 0 errors, 0 warnings, 1 pre-existing info (`package_names` on `pubspec.yaml:1:7`) / test 10/10 pass
Public names added (classes, providers, routes): `AquaPasarApp`, `AppColors`, `AppText`, `AppMetrics`, `AppTheme`, `ProductArt`, `ScallopEdge`, `ScallopEdgePainter`, `AppHeader`, `AppCard`, `AppPage`, `BackChip`, `AppButton`, `AppButtonVariant`, `AppTextField`, `ChoiceChipOption`, `ChoiceChipRow`, `QuantityStepper`, `StatusChip`, `StatusChipTone`, `ProductRow`, `OrderProgress`, `OrderProgressStage`, `GrowerNavBar`, `GrowerTab`, `BuyerNavBar`, `BuyerTab`, `AppLoadingView`, `AppEmptyView`, `AppErrorView`
Deviations from plan: Used static TTF weights (600/700) from Google Fonts for reliable Android font weight rendering; replaced `currentColor` in standalone nav/UI SVGs with explicit stroke colors for `flutter_svg` compatibility.
Open problems: None
Files half-edited (should be none): None
