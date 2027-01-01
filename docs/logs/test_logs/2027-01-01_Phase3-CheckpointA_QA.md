# Test Log: Phase 3 Checkpoint A (T3.1-T3.3)

**Date:** 2027-01-01
**Tester:** AquaPasar Tester Agent
**Moderator:** Alex
**Phase:** Phase 3 - Welcome, sign-up and log in
**Task / Implementation:** Independent Checkpoint A verification and retest of T3.1-T3.3

## 1. Scope

**Requirements Tested:**

- Welcome screen displays grower and buyer paths and account login link.
- Registration details validates name and at least 9 phone digits, sends sample code 4821, and rejects wrong codes.
- Short-password feedback and password visibility match the plan and designs.
- Duplicate phone displays an error and a login link.
- Both registration paths sign in and open the matching role home.
- Registration actions remain reachable at 320 × 568 dp with simulated keyboard insets.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` - Phase 3, T3.1-T3.3, Checkpoint A
- `docs/logs/dev_logs/2027-01-01_Phase3_Welcome-and-Signup.md`
- `.github/agent/tester/skills/testing_flutter.md`
- `.github/agent/tester/skills/qa_reporting.md`
- `ongoing-aquapasar-design/design/Password.dc.html`
- `ongoing-aquapasar-design/design/BuyerPassword.dc.html`
- Welcome and registration design files under `ongoing-aquapasar-design/design/`

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T-01 | Welcome route content | Role cards and account link are visible | PASS | `test/widget_test.dart` |
| T-02 | Details and code validation | Missing details and wrong code show their specified messages | PASS | Widget tests |
| T-03 | Grower and buyer registration | Both flows complete and route to the matching home | PASS | Widget tests |
| T-04 | Password show/hide | Password visibility toggles in both directions | PASS | Widget test |
| T-05 | Duplicate phone handling | Duplicate phone shows an error and a login link | PASS | Widget test |
| T-06 | Short-password feedback | Under-six-character password shows “Use at least 6 characters.” | PASS | Verified after BUG-01 fix |
| T-07 | Keyboard insets | Details and password actions can be scrolled into the visible viewport at 320 × 568 dp | PASS | Simulated 280 dp bottom inset; device keyboard not run |
| T-08 | Router regression | Existing public, grower, buyer, and unknown-route behavior remains intact | PASS | `test/router_test.dart` |

## 3. Automated Testing

**Tests Run:**

```text
dart format test/phase3_auth_test.dart
flutter test test/phase3_auth_test.dart
flutter test
flutter analyze
```

**Result:**

- Passed: Formatting; both signup paths; details/code validation; show/hide; duplicate-phone handling; simulated keyboard reachability; router regression.
- Passed: Phase 3 and router tests (11 tests); full Flutter suite (39 tests).
- `flutter analyze`: no Dart errors or warnings; one existing `package_names` info lint in `pubspec.yaml:1` (command exits non-zero).
- Not Run: Android device/emulator keyboard and system visual check.

**Coverage:** Welcome rendering, both registration paths, details/code validation, short-password feedback, password visibility, duplicate-phone handling, role-home routing, simulated keyboard insets, and router regression.

## 4. Issues Found

No unresolved functional defects found. BUG-01 from the prior retest was fixed and is marked resolved below.

**Non-blocking verification items:**

- Physical Android keyboard behavior remains unverified; the simulated keyboard-inset widget test passes.
- The existing package-name informational analyzer lint remains.

## 5. Final Status

**Status:** CONDITIONALLY PASSED

**Summary:**

Both signup paths, validation messages, duplicate-phone handling, password visibility, and simulated keyboard reachability pass. The only remaining verification item is physical Android keyboard/system visual confirmation.

**Required Action:**

Proceed to T3.4. Spot-check keyboard behavior on an Android emulator/device when available.

## Retest History

### Retest — 2027-01-01 (initial independent recheck)

**Status:** FAILED

**Issues Retested:**

- Prior Checkpoint A pass — superseded; its keyboard check was not covered and its password-message claim was not supported by a test.

**New Issues:**

- [BUG-01] — Required short-password feedback is missing.

**Notes:**

The retest added coverage for simulated keyboard insets, password visibility, and duplicate-phone feedback. Keyboard-inset actions remain reachable; the short-password message assertion fails. Physical-device keyboard behavior remains open.

### Retest — 2027-01-01 (after password feedback fix)

**Status:** CONDITIONALLY PASSED

**Issues Retested:**

- [BUG-01] — Resolved. Under-six-character input now displays “Use at least 6 characters.”

**New Issues:**

- None.

**Notes:**

Focused Phase 3/router tests (11) and the full Flutter suite (39) pass. Simulated keyboard insets leave the details and password actions reachable. Physical Android keyboard and system visual behavior were not run.
