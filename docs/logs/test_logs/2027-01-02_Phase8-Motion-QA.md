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
| T8-QA-03 | Existing buyer Market widget test initialization | UI settles or test uses bounded pumping despite fish loop | FAIL | `T4.1 market search...` timed out in `_pumpBuyerApp` at `pumpAndSettle`. |
| T8-QA-04 | Existing Grower Home widget test initialization | UI settles or test uses bounded pumping despite pending-order pulse | FAIL | `T5.1 published product appears on Grower Home` timed out at `pumpAndSettle`. |
| T8-QA-05 | Profile-mode animated-art scrolling | Profile run records scrolling frame timings | NOT RUN | Profile APK built, but device installation was canceled; moderator requested no app launch. |
| T8-QA-06 | Static analysis | No new analyzer diagnostics | PASS | Only the pre-existing package-name info remains. |

---

## 3. Automated Testing

**Tests Run:**

```text
flutter test test/product_art_test.dart test/shared_widgets_test.dart
flutter test --timeout=10s --plain-name "T4.1 market search, filters, empty state, and sold-out guard" test/phase4_checkpoint_a_test.dart
flutter test --timeout=10s --plain-name "T5.1 published product appears on Grower Home" test/phase5_checkpoint_a_test.dart
flutter analyze
```

**Result:**

- Passed: 13 focused Phase 8 widget tests.
- Failed: Two pre-existing screen tests time out at `pumpAndSettle` while a repeating animation is active.
- Static analysis: One pre-existing `package_names` info in `pubspec.yaml:1`; no new diagnostics.
- Not run: Full regression and runtime profile scroll measurement.

**Coverage:** Shared button and page motion, product-art loops, reduced motion, and the directly affected Market and Grower Home settling behavior.

---

## 4. Issues Found

### [BUG-P8-01] Existing widget tests time out on looping screen animations

- **Severity:** Medium
- **Category:** Other / Regression
- **Location:** `test/phase4_checkpoint_a_test.dart:32`, `test/phase5_checkpoint_a_test.dart:88`; repeating effects in `lib/core/theme/app_motion.dart`

**Expected:**

The existing widget tests for the Market and Grower Home complete without a `pumpAndSettle` timeout, and the Phase 8 checkpoint can verify that repeating animations do not hang test pumping.

**Actual:**

Both tests time out at `pumpAndSettle` after the fish loop or pending-order pulse is mounted. The animation loops are expected to remain active during normal app use, so `pumpAndSettle` cannot reach a settled frame on those screens.

**Steps to Reproduce:**

1. Run the bounded T4.1 command above.
2. Observe `pumpAndSettle timed out` in `_pumpBuyerApp`.
3. Run the bounded T5.1 command above.
4. Observe `pumpAndSettle timed out` after pumping Grower Home.

**Evidence:**

Both bounded local widget-test commands failed at the listed `pumpAndSettle` calls. The focused Phase 8 widget tests pass.

---

## 5. Final Status

**Status:** CONDITIONALLY PASSED

**Summary:**

The focused T8.1-T8.3 motion and reduced-motion tests pass. Two existing tests that mount repeating animations still time out, and profile-mode scrolling has not been measured.

**Required Action:**

Before checkpoint sign-off, update affected tests to use bounded pumps or a reduced-motion test setup, rerun the full widget suite, and perform the profile scrolling check manually.

---

# Retest History

## Retest — 2027-01-02

**Status:** CONDITIONALLY PASSED

**Issues Retested:**

- None.

**New Issues:**

- [BUG-P8-01] Existing Market and Grower Home widget tests time out with repeating motion.

**Notes:**

No app launch was performed during this review. Profile scrolling remains for the moderator's manual run.
