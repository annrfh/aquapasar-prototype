# Test Log: Phase 2 Checkpoint A

**Date:** 2027-01-01  
**Tester:** AquaPasar Tester Agent  
**Moderator:** Alex  
**Phase:** Phase 2 — Models, Mock Data, and Routing  
**Task / Implementation:** Verify T2.1–T2.3 and Checkpoint A

---

## 1. Scope

**Requirements Tested:**

- Seeded mock accounts, products, and orders match the design reference.
- Mock authentication supports registration, rejects duplicate phones, wrong passwords, and wrong roles, and signs out by clearing the session.
- Directly related model and mock-store tests remain passing.
- Formatting, analysis, and test gates.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` — Phase 2, T2.1–T2.3, Checkpoint A
- `docs/logs/dev_logs/2027-01-01_Phase2_Models-Mock-Data-Routing.md`
- `ongoing-aquapasar-design/design/data.json` (read-only)

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T-01 | Seed parity: accounts | Three growers and three buyers have the same IDs, names, farms, distances, and addresses as `data.json`. | PASS | Seed adds mock-only phone numbers and `demo123` passwords; reference data does not specify authentication credentials. |
| T-02 | Seed parity: products | All five products match the reference IDs, names, types, art keys, prices, units, stocks, growers, and “today” harvest date. | PASS | “Today” is represented by `seedNow` (2026-11-12). |
| T-03 | Seed parity: orders | All three orders match IDs, buyer/product, quantity, status, method, scheduled time, and address. | PASS | Reference `new` maps to `pending`; unit price is derived from the referenced product and `createdAt` is seeded separately. |
| T-04 | Register and sign in | Valid demo sign-in and new registration succeed; the registered account becomes the session. | PASS | `test/auth_repository_test.dart` |
| T-05 | Duplicate phone | Registration with an existing normalized phone is rejected as `duplicatePhone`. | PASS | `test/auth_repository_test.dart` |
| T-06 | Wrong password | Sign-in is rejected as `invalidCredentials`. | PASS | `test/auth_repository_test.dart` |
| T-07 | Wrong role | Sign-in with a role that differs from the account role is rejected as `wrongRole`. | PASS | `test/auth_repository_test.dart` |
| T-08 | Sign out | Signing out clears the session. | PASS | `test/auth_repository_test.dart` |
| T-09 | Related model/store behavior | Model copy/formatting and mock-store seed, stream, and failed-write checks pass. | PASS | Covered by the full suite. |
| T-10 | Formatting | Dart formatter reports no changes in `lib` or `test`. | PASS | 43 files checked; 0 changed. |
| T-11 | Static analysis | No errors or warnings. | PASS* | One pre-existing `package_names` informational lint remains at `pubspec.yaml:1:7`. |

## 3. Automated Testing

**Tests Run:**

```text
dart format lib test
flutter analyze
flutter test
```

**Result:**

- Passed: Formatting check (43 files, 0 changed); Flutter test suite (20 tests).
- Failed: No test failures. `flutter analyze` exited 1 solely because of the existing informational `package_names` diagnostic; there were no analyzer errors or warnings.
- Not Run: None.
- Analysis note: The development log identifies this lint as pre-existing.

**Coverage:** Full existing Flutter test suite, including authentication, mock store, and model tests.

## 4. Issues Found

None in the assigned scope. The existing package-name informational lint is non-blocking and unrelated to T2.1–T2.3 behavior.

## 5. Final Status

**Status:** PASSED

**Summary:**

Seed records match the design data, required authentication scenarios pass, and all 20 tests pass. Formatting made no changes. Analysis has no errors or warnings; it reports only the known package-name info diagnostic.

**Required Action:**

None for Checkpoint A. The package-name lint may be addressed separately.
