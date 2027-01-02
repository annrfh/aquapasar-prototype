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

None.
