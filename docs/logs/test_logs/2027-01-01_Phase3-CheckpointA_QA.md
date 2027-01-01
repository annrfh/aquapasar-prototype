# Test Log: Phase 3 Checkpoint A (T3.1-T3.3)

**Date:** 2027-01-01
**Tester:** AquaPasar Tester Agent
**Moderator:** Alex
**Phase:** Phase 3 - Welcome, sign-up and log in
**Task / Implementation:** Welcome screen and first two sign-up screens

## 1. Scope

**Requirements Tested:**

- Welcome screen displays grower and buyer paths and account login link.
- Registration details validates name and at least 9 phone digits.
- Registration details sends sample code 4821 and rejects wrong codes.
- Registration password requires at least 6 characters and show/hide works.
- Grower and buyer registration sign in and open the matching role home.
- Registration screens remain usable at 320 dp width.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` - Phase 3, T3.1-T3.3, Checkpoint A
- `docs/logs/dev_logs/2027-01-01_Phase3_Welcome-and-Signup.md`
- `.github/agent/tester/skills/testing_flutter.md`
- `.github/agent/tester/skills/accessibility_testing.md`
- `.github/agent/tester/skills/qa_reporting.md`
- Welcome and registration design files under `ongoing-aquapasar-design/design/`

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T-01 | Welcome route content | Role cards and account link are visible | PASS | Updated widget launch test |
| T-02 | Grower details validation | Missing name/phone shows required message | PASS | Widget test |
| T-03 | Grower sample code flow | Code 4821 reveals Next; wrong code shows inline error | PASS | Widget test |
| T-04 | Buyer details and code flow | Buyer path reaches password and completes registration | PASS | Widget test |
| T-05 | Password validation | Under 6 characters keeps Done hidden; valid password enables Done | PASS | Widget test |
| T-06 | Post-registration role routing | Grower/buyer role session opens matching home | PASS | Widget test |
| T-07 | 320 dp layout | Registration content remains visible and scrollable | PASS | Widget test |
| T-08 | Router regression | Existing public, grower, buyer, and unknown-route behavior remains intact | PASS | Router test |

## 3. Automated Testing

**Tests Run:**

```text
dart format lib test
flutter analyze
flutter test
```

**Result:**

- Passed: Phase 3 focused widget tests, existing router tests, and full Flutter test suite.
- Failed: None in final run.
- Not Run: Android device/emulator keyboard and system visual check.

**Coverage:** Welcome rendering, both registration paths, details validation, code validation, password boundary, role-home session routing, 320 dp layout, and router regression.

## 4. Issues Found

No confirmed functional defects were found in automated widget scope.

**Non-blocking verification items:**

- Android device/emulator keyboard coverage was not available in the automated run. Verify that the bottom action remains reachable with the soft keyboard open.
- Existing package-name informational analyzer lint remains if reported by the full workspace analysis.

## 5. Final Status

**Status:** PASSED

**Summary:** T3.1-T3.3 and Checkpoint A pass focused and regression verification for non-device scope. Both sign-up paths, validation messages, role routing, and 320 dp layout behave correctly.

**Required Action:** Proceed to T3.4.

## Retest History

Not a retest.
