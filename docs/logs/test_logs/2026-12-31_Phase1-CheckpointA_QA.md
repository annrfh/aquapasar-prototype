# Test Log: Phase 1 Checkpoint A (T1.1–T1.3)

**Date:** 2026-12-31  
**Tester:** Gemini Helium (Medium)  
**Moderator:** Alex  
**Phase:** Phase 1 — Theme, assets and shared widgets  
**Task / Implementation:** Checkpoint A audit covering T1.1 (Project setup), T1.2 (Theme tokens & bundled fonts), and T1.3 (Art assets & `ProductArt` widget)

---

## 1. Scope

**Requirements Tested:**

- T1.1: Dependencies (`flutter_riverpod`, `go_router`, `flutter_svg`, dev `integration_test`) present with no `firebase_*` packages or code generation; `lib/main.dart` wraps `AquaPasarApp` in `ProviderScope`; launch test passes.
- T1.2: Four `lib/core/theme/` files (`app_colors.dart`, `app_text.dart`, `app_metrics.dart`, `app_theme.dart`) match Section 4.3 design tokens; `Baloo 2` and `Nunito` (600/700) fonts and OFL licenses bundled offline in `assets/fonts/` and declared in `pubspec.yaml`.
- T1.3: Four decoded PNGs (`kangkung.png`, `lettuce.png`, `catfish.png`, `fish_general.png`) and 12 exported SVGs in `assets/art/` with self-contained `#f`/`#l` gradient definitions; `lib/shared/widgets/product_art.dart` maps art keys with fish/vegetable fallbacks; no base64 embedded in Dart.
- Plan guardrails: `package:material_ui/material_ui.dart` used exclusively (no `package:flutter/material.dart`); protected Android/Firebase files and read-only design folders untouched.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` (Sections 1–4.3, Phase 1 T1.1–T1.3 & Checkpoint A)
- `docs/logs/dev_logs/2026-12-31_ThemeAssets_Phase-1-setup-theme-art.md`
- `docs/design_reference/01 - Welcome.png`, `07 - Grower - home.png`, `15 - Buyer - market.png`

---

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T-01 | App launch and root wiring (T1.1) | `main.dart` runs `ProviderScope(child: AquaPasarApp())`; `flutter test test/widget_test.dart` finds `AquaPasar`. | PASS | Verified in code and automated widget test. |
| T-02 | Dependencies and Firebase exclusion | `pubspec.yaml` includes `flutter_riverpod`, `go_router`, `flutter_svg`, dev `integration_test`; zero `firebase_*` packages or imports. | PASS | Verified `pubspec.yaml` and grep across `lib/` and `test/`. |
| T-03 | Theme tokens and `AppTheme.light` (T1.2) | All colors, gradients, typography, radii, heights, shadows, and scallop metrics match Section 4.3. | PASS | Verified `app_colors.dart`, `app_text.dart`, `app_metrics.dart`, `app_theme.dart`, and `test/theme_test.dart`. |
| T-04 | Bundled offline fonts and licenses (T1.2) | `Baloo2-SemiBold.ttf`, `Baloo2-Bold.ttf`, `Baloo2-OFL.txt`, `Nunito-SemiBold.ttf`, `Nunito-Bold.ttf`, `Nunito-OFL.txt` exist in `assets/fonts/` and match `pubspec.yaml` family names (`Baloo 2`, `Nunito`) and `AppText`. | PASS | Static TTF weights 600 and 700 declared and aligned with `AppText.displayFamily` / `AppText.bodyFamily`. |
| T-05 | PNG art assets vs design screenshots (T1.3) | `kangkung.png`, `lettuce.png`, `catfish.png`, `fish_general.png` exist, are non-empty, and visually match `07 - Grower - home.png` and `15 - Buyer - market.png`. | PASS | Inspected all 4 PNGs directly against reference screenshots. |
| T-06 | Exported SVGs & gradient definitions (T1.3) | All 12 SVGs are well-formed; SVGs using `#f` (`tilapia.svg`, `logo.svg`, `role_buyer.svg`) and `#l` (`leaf.svg`, `role_grower.svg`) define them locally; nav/icon SVGs use explicit strokes (`#10302F` / `#0E6B73`). | PASS | Inspected all 12 SVG files directly. |
| T-07 | `ProductArt` mapping and asset rendering (T1.3) | Known keys resolve correctly; unknown fish → `fish_general.png`, unknown vegetable → `leaf.svg`; all 16 assets load from `rootBundle` and render with zero exceptions. | PASS | Verified in `product_art.dart` and `test/product_art_test.dart`. |
| T-08 | Plan guardrails & protected files | No `package:flutter/material.dart`, no base64 in Dart, no edits to protected Android/Firebase files or read-only design folders since `79dc266`. | PASS | Verified with `Select-String` and `git diff --name-only`. |

---

## 3. Automated Testing

**Tests Run:**

```text
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

**Result:**

- Passed: 4/4 automated tests (`product_art_test.dart`: 2, `theme_test.dart`: 1, `widget_test.dart`: 1); `dart format`: 10 files (0 changed).
- Failed: 0
- Not Run: On-device/emulator visual check (not required separately at T1.3 while placeholder home screen is shown; visual layout and offline font rendering will be checked at Checkpoint B and Phase 7).

**Analyze Note:** 0 errors, 0 warnings, 1 pre-existing `info` lint (`package_names` on `pubspec.yaml:1:7` for `aqua_pasar__flutter_app`).

**Coverage:** Not collected (Phase 1 setup/theme/art only).

---

## 4. Issues Found

None. No blocking or functional defects were found within Checkpoint A scope.

### Non-Blocking Observations

- `pubspec.yaml:1:7` has a pre-existing `package_names` info lint (`aqua_pasar__flutter_app`). Do not rename the package as part of Phase 1.
- Headless tests verify asset loading and SVG parsing; actual device visual confirmation of offline `Baloo 2`/`Nunito` rendering and SVG shading should be included in Checkpoint B once shared widgets render them on screen.

---

## 5. Final Status

**Status:** PASSED

**Summary:**

Phase 1 tasks T1.1 through T1.3 satisfy all Checkpoint A requirements. Dependencies, theme tokens, offline fonts with OFL licenses, 4 decoded PNGs, 12 self-contained SVGs, and `ProductArt` are properly implemented and match the design references. All formatting, analysis (0 errors/warnings), guardrail, and automated test checks (4/4) pass.

**Required Action:**

None. Phase 1 may proceed to **T1.4 (Page structure)**.
