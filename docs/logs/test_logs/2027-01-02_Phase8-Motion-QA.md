# Test Log: Phase 8 Motion Pre-Checkpoint Review

**Date:** 2027-01-02
**Tester:** GitHub Copilot (Copilot SDK)
**Moderator:** Alex
**Phase:** Phase 8 - Optional animation polish
**Task / Implementation:** T8.1-T8.3 motion and reduced-motion behavior

---

## 1. Scope

**Requirements Tested:**

- T8.1 600 ms staggered entrance and button press feedback.
- T8.2 3-second swimming fish, bubbles, and pulsing pending-order action.
- T8.3 kangkung sway, lettuce breathing, and reduced-motion behavior.
- Existing widget tests must not hang because of the new repeating animations.
- Profile-mode scroll benchmark availability.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md`, Phase 8 T8.1-T8.3 and checkpoint.
- `docs/logs/dev_logs/2027-01-02_Phase8_T8.1-Entrance-and-Press-Motion.md`
- `docs/logs/dev_logs/2027-01-02_Phase8_T8.2-Fish-and-Pending-Order-Motion.md`
- `docs/logs/dev_logs/2027-01-02_Phase8_T8.3-Plant-Motion.md`
- `docs/logs/test_logs/2027-01-01_Phase7-Full-Regression-QA.md`

---

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T8-QA-01 | Entrance and press feedback, including reduced motion | Motion appears when enabled and is skipped when disabled | PASS | Covered by shared widget tests. |
| T8-QA-02 | Fish and plant art motion, including reduced motion | Fish swims; kangkung sways; lettuce breathes; loops stop with reduced motion | PASS | Product-art widget tests passed. |
| T8-QA-03 | Full unit/widget regression with Phase 8 motion | All existing tests complete without hanging on active loops | FAIL | 60 passed; 17 failed with `pumpAndSettle timed out` across Phase 3-5 and router tests. |
| T8-QA-04 | Profile-mode animated-art scrolling | Profile run records scrolling frame timings | NOT RUN | The benchmark source exists; the prior device installation was canceled, so no profile timing data is available. |
| T8-QA-05 | Static analysis | No new analyzer diagnostics | PASS | One pre-existing `package_names` info remains; `flutter analyze` exits 1 for that info. |

---

## 3. Automated Testing

**Tests Run:**

```text
flutter test test/product_art_test.dart test/shared_widgets_test.dart
flutter test --timeout=10s --plain-name "T4.1 market search, filters, empty state, and sold-out guard" test/phase4_checkpoint_a_test.dart
flutter test --timeout=10s --plain-name "T5.1 published product appears on Grower Home" test/phase5_checkpoint_a_test.dart
flutter test
flutter analyze
```

**Result:**

- Focused Phase 8 widget tests: 13 passed.
- Full unit/widget suite: 60 passed and 17 failed; each failure reported `pumpAndSettle timed out`.
- The targeted Market and Grower Home tests both reproduce the same timeout.
- Static analysis: One pre-existing `package_names` info in `pubspec.yaml:1`, no errors or warnings; the command exits 1 because of the info.
- Not run: Profile-mode runtime scroll measurement; the earlier device installation was canceled.

**Coverage:** Shared button and page motion, product-art loops, reduced motion, and the directly affected Market and Grower Home settling behavior.

---

## 4. Issues Found

### [BUG-P8-01] Phase 8 looping motion causes widget-test settlement timeouts

- **Severity:** Medium
- **Category:** Regression
- **Location:** `lib/core/theme/app_motion.dart`; affected tests in `test/phase3_auth_test.dart`, `test/phase3_login_session_test.dart`, `test/phase4_checkpoint_a_test.dart`, `test/phase5_checkpoint_a_test.dart`, `test/phase5_stock_test.dart`, and `test/router_test.dart`

**Expected:**

The widget suite completes with Phase 8 looping motion enabled, and the checkpoint can verify that test pumping does not hang on those loops.

**Actual:**

The full suite reports 17 `pumpAndSettle timed out` failures (60 passed). The two targeted Market and Grower Home tests also reproduce the timeout. These are test-run failures caused by active repeating animations; this evidence does not establish an app runtime crash or other user-visible production failure.

**Steps to Reproduce:**

1. Run `flutter test`.
2. Observe 17 tests fail with `pumpAndSettle timed out`; affected test files include the Phase 3 auth/session, Phase 4 checkpoint, Phase 5 checkpoint/stock, and router suites.
3. Run either targeted Market or Grower Home command above to reproduce the timeout in isolation.

**Evidence:**

The full run passed 60 tests and failed 17. The focused Phase 8 tests passed 13/13. The two isolated regressions fail in `pumpAndSettle` at `test/phase4_checkpoint_a_test.dart:32` and `test/phase5_checkpoint_a_test.dart:88`.

---

## 5. Final Status

**Status:** FAILED

**Summary:**

The focused T8.1-T8.3 motion and reduced-motion tests pass, but the full widget suite has 17 settlement timeouts after Phase 8 motion was introduced. Profile-mode scrolling has not been measured. The Phase 8 checkpoint acceptance criteria are not yet met.

**Required Action:**

Update affected tests to use bounded pumping or a reduced-motion test setup, rerun the full widget suite, and perform the profile scrolling check on an authorized device before checkpoint sign-off.

---

# Retest History

## Retest — 2027-01-02

**Status:** FAILED

**Issues Retested:**

- None.

**New Issues:**

- [BUG-P8-01] Phase 8 looping motion causes widget-test settlement timeouts.

**Notes:**

Independent verification reran the 13 focused Phase 8 tests, both previously reported screen tests, the full unit/widget suite, and static analysis. The focused tests passed; the full suite had 17 timeout failures and the two targeted screen tests failed. No app launch or profile scroll measurement was performed; profile verification remains pending.
