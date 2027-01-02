# Fix Log: Phase 8 - Manual Navigation and Session Bugs

**Date and Time:** 2027-01-02 12:23
**Agent:** GitHub Copilot (Copilot SDK)
**Moderator:** Alex
**Status:** Completed
**Fix Type:** Bug Fix

## 1. Triggered By

- **QA Report / Audit Log:** `docs/logs/test_logs/2027-01-02_Phase8-Motion-QA.md`; `docs/logs/audit_logs/2027-01-02_AUDIT_Phase8_Motion.md`
- **Error Summary:** The Sell activation ring remained visible, the bottom navigation moved above the keyboard, and seeded demo sign-in was lost after app restart.

## 2. Root Cause

- The Sell button border was tied directly to its selected state, so it never faded while that tab remained selected.
- The shared page scaffold used the default keyboard resize behavior, which lifted its bottom navigation above the keyboard.
- Mock authentication stored the active session only in memory, so recreating the store on app restart discarded it.

## 3. Changes Made

- Made the Sell activation ring transient for two seconds without changing selected-tab semantics.
- Prevented pages with bottom navigation from resizing above the keyboard and included the keyboard inset in scrollable body padding.
- Added session persistence for seeded demo-account IDs using SharedPreferences in the production entrypoint. Test/default providers use memory persistence; passwords and newly registered accounts are not persisted.
- Added regression coverage for ring expiry, keyboard/navigation layout, recreated-store restoration and sign-out, and the SharedPreferences adapter.

- **Files Modified:** `lib/app/providers.dart`, `lib/core/mock/mock_store.dart`, `lib/features/auth/data/mock_auth_repository.dart`, `lib/main.dart`, `lib/shared/widgets/app_page.dart`, `lib/shared/widgets/grower_nav_bar.dart`, `pubspec.yaml`, `pubspec.lock`, `test/phase3_login_session_test.dart`, `test/shared_widgets_test.dart`
- **Files Created (if any):** `lib/core/mock/session_persistence.dart`
- **Files Deleted (if any):** None

## 4. Verification Notes

- Full Flutter test suite: 81 tests passed.
- `flutter analyze`: no new diagnostics; only the pre-existing package-name info remains at `pubspec.yaml:1`.
- No app launch or physical-device test was performed. Actual keyboard overlap and persistence across app process recreation remain for manual device retest.

## 5. Ready for Retest

- [x] Yes — The Tester agent should append a retest to `docs/logs/test_logs/2027-01-02_Phase8-Motion-QA.md`.

---

## Appended Follow-Up Fixes

### Follow-up Fix: 2027-01-02

- **Status:** Completed; device retest pending.
- **Additional Changes:** Removed the Sell activation ring entirely. The bottom-navigation issue persisted because Android's activity window was still configured with `adjustResize`, which shrank the native Flutter view before Scaffold layout. Changed the activity to `adjustNothing`; Flutter pages with navigation keep the bar under the IME and retain keyboard-inset scroll padding. Pages without bottom navigation continue to use Scaffold's normal inset resizing.
- **Verification:** Shared-widget suite: 11 tests passed, including Sell-ring removal and Flutter-side keyboard/navigation geometry. `flutter build apk --debug` succeeded. `flutter analyze` reports only the pre-existing package-name info at `pubspec.yaml:1`. Physical-device retest remains pending.

### Follow-up Fix: 2027-01-02 (nested shell IME handling)

- **Status:** Completed; device retest pending.
- **Root Cause:** Route pages are rendered inside a shell-level `Scaffold`. The shell kept its default `resizeToAvoidBottomInset: true`, so it resized the entire nested route to the keyboard boundary even though `AppPage` had opted out. The manifest's `adjustNothing` change did not remove Flutter's shell-level resizing and was not appropriate for the app's edge-to-edge IME-inset flow.
- **Additional Changes:** Restored Android's `adjustResize` mode. Both role shells now keep the full viewport and leave keyboard policy to their nested route page; `AppPage` scrolls its body while keeping navigation behind the IME. Added a router-level widget regression that focuses the Sell price field and checks navigation geometry under simulated keyboard insets.
- **References:** [Flutter Scaffold keyboard behavior](https://api.flutter.dev/flutter/material/Scaffold/resizeToAvoidBottomInset.html); [Flutter nested-Scaffold discussion](https://github.com/flutter/flutter/issues/7036); [Flutter GoRouter shell/nested-Scaffold report](https://github.com/flutter/flutter/issues/151309); [Android edge-to-edge guidance](https://developer.android.com/develop/ui/views/layout/edge-to-edge).
- **Verification:** Full Flutter suite: 82 tests passed. Nested-router IME regression: 7 tests passed after final assertion updates. `flutter build apk --debug` succeeded. `flutter analyze` reports only the pre-existing package-name info at `pubspec.yaml:1`. No device launch; manual keyboard retest remains pending.
