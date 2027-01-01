# Test Log: Phase 2 Checkpoint B (T2.1–T2.6)

**Date:** 2027-01-01<br>
**Tester:** AquaPasar Tester Agent<br>
**Moderator:** Alex<br>
**Phase:** Phase 2 — Models, mock data, and routing<br>
**Task / Implementation:** Full Phase 2 checkpoint verification; Android device simulation temporarily skipped as requested

---

## 1. Scope

**Requirements Tested:**

- T2.1 immutable model copy behavior and money, quantity, harvest-date, and scheduled-date formatters.
- T2.2 seed/store behavior, committed-change streams, and unchanged state after failed writes.
- T2.3 registration, duplicate-phone rejection, sign-in success/failure, role validation, and sign-out.
- T2.4 unique published product IDs, grower filtering, nonnegative stock, streamed updates, and failed-publish atomicity.
- T2.5 quantity validation, no stock deduction on place, sequential IDs beginning at `AQP-0042`, accept-time stock recheck and deduction, pending-only decisions, repeat idempotence, and failed-accept atomicity.
- T2.6 signed-out and wrong-role redirects, Grower and Buyer shells, route placeholders, and unknown-route fallback.
- Android system Back/device behavior is **TEMPORARILY SKIPPED**; no Android device was simulated or launched.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` — Phase 2, T2.1–T2.6, Checkpoint B
- `docs/logs/dev_logs/2027-01-01_Phase2_Models-Mock-Data-Routing.md`
- `docs/logs/test_logs/2027-01-01_Phase2-CheckpointA_QA.md`
- `.github/agent/tester/skills/testing_flutter.md`
- `.github/agent/tester/skills/qa_reporting.md`
- `.github/agent/templates/test_log_template.md`
- `ongoing-aquapasar-design/design/data.json` (read-only reference used by the prior Checkpoint A seed-parity verification)

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T-01 | Model copy behavior and formatters | Copy methods preserve untouched values; money, units, harvested dates, and scheduled dates format as expected. | PASS | `test/models_test.dart`; date formatter assertions added for deterministic coverage. |
| T-02 | Seed and mock-store streams | Seeded accounts/products/orders load; each committed product update emits; failed writes leave state unchanged. | PASS | `test/mock_store_test.dart`; checks two consecutive product commits and failed account write. |
| T-03 | Auth repository behaviors | Valid registration/sign-in work; duplicate phone, wrong password, and wrong role reject; sign-out clears session; failed sign-in has no state effect. | PASS | `test/auth_repository_test.dart`; prior Checkpoint A seed/auth verification also reviewed. |
| T-04 | Product repository | Publish returns unique IDs; grower filtering works; stock is clamped at zero; changes stream; failed publish leaves products unchanged. | PASS | `test/product_repository_test.dart`. |
| T-05 | Order placement | Quantity below 1 or above stock rejects; valid placement creates a pending order without reducing stock; new IDs start at `AQP-0042` and increment. | PASS | `test/order_repository_test.dart`. |
| T-06 | Order acceptance/rejection | Acceptance rechecks current stock, rejects insufficient stock without changing order/stock, deducts on success, and sets accepted; only pending orders change; repeats are idempotent; failed accept leaves both unchanged. | PASS | `test/order_repository_test.dart`; focused insufficient-stock and failed-write cases added. |
| T-07 | Routing and role shells | Signed-out/wrong-role redirects work; Grower and Buyer routes render their own shells; unknown path shows fallback. | PASS | `test/router_test.dart`; widget-level shell/fallback checks added. |
| T-08 | Android Back/device behavior | Verify system Back behavior on Android through role routes and nested placeholders. | TEMPORARILY SKIPPED | Per request, no Android simulation or launch was performed. Evidence remains outstanding for device-level sign-off. |
| T-09 | Formatting | `dart format lib test` completes with no changed files. | PASS | 53 files checked, 0 changed. |
| T-10 | Static analysis | No Dart errors or warnings; known package-name informational diagnostic only. | PASS* | `flutter analyze` exits 1 because of the one informational `package_names` lint at `pubspec.yaml:1:7`; identified as pre-existing in the Phase 2 dev log. |

## 3. Automated Testing

**Tests Run:**

```text
dart format lib test
flutter analyze
flutter test
```

**Result:**

- Passed: Formatting (53 files, 0 changed); Flutter test suite (33 tests, 0 failures).
- Failed: `flutter analyze` returned exit code 1 due only to the existing informational `package_names` diagnostic at `pubspec.yaml:1:7`; no analyzer errors or warnings.
- Not Run: Android device simulation, app launch on Android, and Android system Back verification. This is a temporary, explicitly requested skip.
- Tests added: Focused formatter/date, multiple committed stream emission, order-accept atomicity/recheck, and widget-level role-shell/unknown-route checks. No production code was changed.

**Coverage:** Existing full Flutter unit/widget suite plus focused Phase 2 cases in models, mock store, order repository, and router tests. No Android device-level evidence.

## 4. Issues Found

No confirmed functional defects were found in the tested non-device scope.

**Non-blocking verification items:**

- Android Back/device behavior remains unverified because device simulation was temporarily skipped. Complete an Android device/emulator run of the role-shell and nested-placeholder flows and record the observed system Back behavior before device-level sign-off.
- The analyzer continues to report the known package-name info lint (`pubspec.yaml:1:7`); no code errors or warnings were reported.

## 5. Final Status

**Status:** CONDITIONALLY PASSED

**Summary:**

T2.1–T2.6 non-device requirements passed focused and full-suite verification: all 33 Flutter tests pass, and formatting is clean. Analysis reports only the known informational package-name lint. Android Back/device evidence remains outstanding due to the temporary skip.

**Required Action:**

Complete and log Android device/emulator Back-behavior verification when the temporary skip is lifted. No Phase 2 code fix is identified by this pass.

---

# Retest History

Not a retest. Checkpoint A was previously recorded in `2027-01-01_Phase2-CheckpointA_QA.md`.
