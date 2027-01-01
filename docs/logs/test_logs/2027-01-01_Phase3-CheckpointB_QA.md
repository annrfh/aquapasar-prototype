# Test Log: Phase 3 Checkpoint B (T3.4-T3.6)

**Date:** 2027-01-01
**Tester:** AquaPasar Tester Agent
**Moderator:** Alex
**Phase:** Phase 3 - Welcome, sign-up and log in
**Task / Implementation:** Checkpoint B auth/session verification and Phase 3 regression

## 1. Scope

**Requirements Tested:**

- Grower and buyer login succeed and open the matching role home.
- Wrong password and failed login writes show inline feedback and preserve input.
- Startup restores the correct signed-in route.
- Sign-out confirmation cancels or clears the session.
- Back and direct navigation cannot restore a signed-in screen after sign-out.
- Phase 3 registration and router regression remain passing.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` - Phase 3, T3.1-T3.6, Checkpoint B
- `docs/logs/dev_logs/2027-01-01_Phase3_Login.md`
- `docs/logs/dev_logs/2027-01-01_Phase3_Session-Handling.md`
- `docs/logs/dev_logs/2027-01-01_Phase3_Auth-Widget-Tests.md`
- `docs/logs/test_logs/2027-01-01_Phase3-CheckpointA_QA.md`
- `ongoing-aquapasar-design/design/Login.dc.html`

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T-01 | Grower and buyer login | Each role signs in and opens its matching home | PASS | Widget tests |
| T-02 | Wrong password | Inline error appears and both entered values remain | PASS | Widget test |
| T-03 | Login write failure | Inline retry feedback appears; credentials remain and session stays signed out | PASS | Widget test |
| T-04 | Startup session restoration | Existing session redirects to its role home | PASS | Widget test |
| T-05 | Sign-out confirmation | Cancel retains session; confirm clears it and returns to Welcome | PASS | Widget test |
| T-06 | Back after sign-out | Back does not restore the previous signed-in screen | PASS | Widget test |
| T-07 | Protected route after sign-out | Direct navigation to a grower route redirects to Welcome | PASS | Added Checkpoint B assertion |
| T-08 | Signup, validation, route regression | Phase 3 signup flows and router checks remain passing | PASS | Full suite |

## 3. Automated Testing

**Tests Run:**

```text
flutter test test/phase3_auth_test.dart test/phase3_login_session_test.dart test/router_test.dart
flutter test
flutter analyze
flutter devices
```

**Result:**

- Passed: Focused Phase 3 auth/session/router tests (17 tests); full Flutter test suite (45 tests).
- Failed: No tests failed.
- `flutter analyze`: no Dart errors or warnings; one existing `package_names` info lint at `pubspec.yaml:1` (command exits non-zero).
- Not Run: Android emulator/device test. `flutter devices` listed Windows, Chrome, and Edge only.

**Coverage:** Signup and validation regression, both login roles, invalid credentials, failed login write, startup session restore, confirmation/cancellation, Back after sign-out, and protected-route redirect after sign-out.

## 4. Issues Found

The Checkpoint B acceptance criterion passes: after a successful sign-out, neither Back nor direct navigation to a protected grower route restores a signed-in screen.

The audit notes optional robustness cases outside the explicit Phase 3 acceptance criteria; see `docs/logs/audit_logs/2027-01-01_AUDIT_Phase3_CheckpointB.md`:

- Direct navigation to the registration password route can use an empty fallback draft.
- Sign-out write failures are not handled by the shell.
- The previously documented concurrent duplicate-phone registration race remains.

**Non-blocking verification items:**

- Physical Android behavior remains unverified; Checkpoint A's automated keyboard-inset check passed, but a device-level smoke check was unavailable and is not a Checkpoint B criterion.
- The existing package-name informational analyzer lint remains.

## Retest History

Not a retest.

## 5. Final Status

**Status:** PASSED

**Summary:**

Checkpoint B's signed-out route protection, Back behavior, both login paths, and session restoration pass automated widget verification. The audit observations are outside the explicit Phase 3 acceptance criteria and do not block this checkpoint.

**Required Action:**

None for Checkpoint B. Consider the out-of-scope robustness observations separately if deep-link registration or concurrent registration is supported later.
