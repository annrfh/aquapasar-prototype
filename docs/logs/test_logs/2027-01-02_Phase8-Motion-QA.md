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
| T8-QA-03 | Full unit/widget regression with Phase 8 motion | All existing tests complete without hanging on active loops | PASS | 77/77 tests passed after legacy suites enabled reduced-motion accessibility; dedicated Phase 8 tests still exercise enabled motion. |
| T8-QA-04 | Profile-mode animated-art scrolling | Profile run records scrolling frame timings | NOT RUN | Benchmark source is ready; no device/profile run was performed as requested. |
| T8-QA-05 | Static analysis | No new analyzer diagnostics | PASS | One pre-existing `package_names` info remains; no errors or warnings. Flutter exits 1 because of this info. |
| T8-QA-06 | Moderator-reported phone check: entrance, buttons, fish, plants, navigation, Buyer scroll, reduced motion | Reported motion checks behave as expected and system reduced-motion setting stops animations | PASS | Moderator reports these checks passed; interactive controls under reduced motion and profile-mode scrolling were not reported. |

---

## 3. Automated Testing

**Tests Run:**

```text
flutter test
flutter test test/product_art_test.dart test/shared_widgets_test.dart
flutter analyze
```

**Result:**

- Full unit/widget suite: 77 passed, 0 failed.
- Focused Phase 8 widget tests: 13 passed, 0 failed.
- Previous targeted Market and Grower Home timeout tests are included in the passing full suite.
- Static analysis: One pre-existing `package_names` info in `pubspec.yaml:1`; no errors or warnings. The command exits 1 because of that info.
- Not run: App launch and profile-mode runtime scroll measurement, per moderator instruction.

**Coverage:** Shared button and page motion, product-art loops, reduced-motion behavior, all existing widget regressions, and the previously affected Market and Grower Home routes.

---

## 4. Issues Found

### [BUG-P8-01] Phase 8 looping motion caused widget-test settlement timeouts — Resolved

- **Severity:** Medium
- **Category:** Regression
- **Location:** `test/helpers/reduced_motion.dart` and the legacy widget suites that use `pumpAndSettle`

**Expected:**

Legacy regression widget tests complete without waiting indefinitely for production-intended looping animations; focused Phase 8 tests continue to verify motion-enabled behavior.

**Actual:**

The earlier full run had 17 `pumpAndSettle` timeouts. The test setup now enables reduced-motion accessibility for affected legacy suites and restores the platform feature after each test. Dedicated Phase 8 widget tests explicitly verify enabled motion. The retest full suite passes 77/77 tests.

**Steps to Reproduce:**

1. Run `flutter test`.
2. Confirm all tests pass, including the previously timing-out Phase 3-5 and router tests.
3. Run `flutter test test/product_art_test.dart test/shared_widgets_test.dart` to confirm Phase 8 motion-on and reduced-motion coverage remains active.

**Evidence:**

Fix record: `docs/logs/fix_logs/2027-01-02_FIX_Phase8_Reduced-Motion-Test-Setup.md`. Retest: 77/77 full-suite tests and 13/13 focused Phase 8 tests passed.

---

## 5. Final Status

**Status:** CONDITIONALLY PASSED

**Summary:**

Automated motion tests and the full unit/widget regression pass. The moderator reports that phone-level motion and reduced-motion checks are okay. Profile-mode scrolling remains unverified. Three additional phone-reported UI/session issues are recorded below and were not fixed.

**Required Action:**

Complete the profile-mode scroll performance check before Phase 8 checkpoint sign-off. Track the three reported bugs for separate follow-up; no fixes were made in this task.

## Manual Phone Checklist — Moderator-Reported Results

The moderator reported the checks below as completed on a phone on 2027-01-02. Phone model, Android version, and build mode were not provided.

### Motion enabled

- [x] Page entrance reported working fine.
- [x] Buttons reported okay.
- [x] Fish motion reported okay.
- [x] Plant motion reported okay.
- [x] Pending-order page navigation reported okay. Whether the pulse itself was observed was not specified.
- [x] Buyer page scrolling reported okay.
- [ ] Grower scrolling with animated art was not specifically reported.

### Reduced motion

- [x] Reduced motion in system settings reported to stop animations.
- [ ] Whether controls remain usable while reduced motion is enabled was not specifically reported.

### Profile scrolling

- [ ] On the physical phone in profile mode, run the Phase 8 animated-art scrolling benchmark or otherwise inspect frame performance while repeatedly scrolling the Buyer Market.
- [ ] Record whether scrolling remains smooth and note any visible jank or dropped frames; attach the benchmark/DevTools timing output if available.

## Additional Bugs Reported During Phone Check

These are moderator-reported observations, not independently reproduced in this verification. No app code was changed.

### [BUG-MANUAL-01] Sell bottom-navigation activation ring persists

- **Severity:** Low
- **Category:** UI
- **Location:** Grower Home/Sell bottom navigation

**Expected:**

The activated ring around the Sell button disappears after a few seconds.

**Actual:**

The activation ring reportedly remains visible after the user presses the Sell button.

**Steps to Reproduce:**

1. Open the Grower Home or Sell page.
2. Press the Sell bottom-navigation button.
3. Wait several seconds and check whether the activation ring disappears.

**Evidence:**

Moderator's phone report: “the persisting activated Ring on the Sell button at home/sell page when user press the button.”

### [BUG-MANUAL-02] Bottom navigation moves above the keyboard

- **Severity:** Medium
- **Category:** UI
- **Location:** Screens with a bottom navigation bar and text input

**Expected:**

The bottom navigation stays anchored at the bottom; when the keyboard opens, the keyboard covers or overlays the navigation bar.

**Actual:**

The bottom navigation reportedly rises above the keyboard when an input field is focused.

**Steps to Reproduce:**

1. Open a screen that has bottom navigation and a text input.
2. Focus the input to open the keyboard.
3. Observe the bottom navigation's position relative to the keyboard.

**Evidence:**

Moderator's phone report: “The bottom nav-bar raised above the keyboard when input box is navigated.”

### [BUG-MANUAL-03] Authentication state is not retained after leaving the app

- **Severity:** Medium
- **Category:** Functional / Session
- **Location:** Authentication/session persistence

**Expected:**

The signed-in state remains until the user explicitly signs out or clears app data/cache.

**Actual:**

The app reportedly does not remember the authentication state after the user leaves the app. The report does not specify whether this occurs after backgrounding, closing, or restarting the app.

**Steps to Reproduce:**

1. Sign in.
2. Leave the app and return.
3. Observe whether the signed-in session is retained.

**Evidence:**

Moderator's phone report: “The app dont remember the auth state as soon as user leave the app.”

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

## Retest — 2027-01-02 (Reduced-Motion Test Setup)

**Status:** CONDITIONALLY PASSED

**Issues Retested:**

- [BUG-P8-01] Phase 8 looping motion caused widget-test settlement timeouts — Resolved.

**New Issues:**

- None found in automated verification.

**Notes:**

`flutter test` passed 77/77 tests and the focused Phase 8 command passed 13/13 tests. `flutter analyze` reports only the existing package-name info and exits 1 for that info. The app and profile benchmark were not run; phone verification remains pending per moderator request.

## Manual Phone Check — 2027-01-02

**Status:** CONDITIONALLY PASSED

**Moderator-Reported Checks:**

- Page entrance, buttons, fish motion, plant motion, pending-order navigation, Buyer scrolling, and system reduced-motion behavior — Reported okay.
- Profile-mode scrolling performance — Not reported as tested.

**New Issues:**

- [BUG-MANUAL-01] Sell bottom-navigation activation ring persists.
- [BUG-MANUAL-02] Bottom navigation moves above the keyboard.
- [BUG-MANUAL-03] Authentication state is not retained after leaving the app.

**Notes:**

These are user-reported phone observations and have not been independently reproduced. They were recorded only; no fixes were made. Phone model, Android version, and build mode were not provided.
