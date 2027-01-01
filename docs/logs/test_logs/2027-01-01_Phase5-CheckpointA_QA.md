# Test Log: Phase 5 Checkpoint A

**Date:** 2027-01-01
**Tester:** GitHub Copilot (Copilot SDK)
**Moderator:** Alex
**Phase:** Phase 5 - Grower Home, Selling and Stall
**Task / Implementation:** T5.1 Grower Home, T5.2 Sell Draft, T5.3 Review and Publish

---

## 1. Scope

**Requirements Tested:**

- Sell defaults, quantity minimum, price validation, and review draft creation.
- Publish repository writes and grower/buyer streams.
- Published products appear on Grower Home.
- Published products appear on the buyer Market.
- Published products appear on the Grower Stall route.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` Phase 5, T5.1-T5.3 and Checkpoint A.
- `docs/logs/dev_logs/2027-01-01_Phase5-Grower-Home.md`
- `docs/logs/dev_logs/2027-01-01_Phase5-Sell-Draft.md`
- `docs/logs/dev_logs/2027-01-01_Phase5-Review-Publish.md`

---

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T5.2-01 | Sell defaults and validation | Fish, Red tilapia, RM 14.00, quantity 18, and quantity minimum 1 | PASS | Unit controller test passed. |
| T5.3-01 | Publish reaches grower and buyer streams | A published product is present in grower and all-product streams | PASS | Repository stream test passed. |
| T5.1-01 | Published product appears on Grower Home | Published product is visible in the grower product preview | PASS | Retest found `Checkpoint Spinach` on Grower Home. |
| T5.3-02 | Published product appears on Buyer Market | Published product is visible or searchable in the buyer Market | PASS | Retest found `Checkpoint Spinach` after switching to Buyer Market and searching. |
| T5.4-01 | Published product appears on Grower Stall | Stall shows the grower's own published products | PASS | Retest found `Stall Spinach` through the Grower Stall route. |

---

## 3. Automated Testing

**Tests Run:**

```text
flutter test
flutter test test\phase5_checkpoint_a_test.dart
flutter test test\phase5_checkpoint_a_test.dart --plain-name "T5.3 published product appears on Buyer Market"
flutter analyze
```

**Result:**

- Initial run: 57 passed, 2 failed.
- Phase 5 retest: 5/5 tests passed.
- Full suite retest: 61/61 tests passed.
- Static analysis: 1 existing package-name info diagnostic for `aqua_pasar__flutter_app`.
- Retest failures: None.

**Coverage:** Sell controller, product publication streams, grower Home, buyer Market, grower Stall routing.

---

## 4. Issues Found

### BUG-01 Published Product Is Missing from Grower Home Preview

- **Severity:** High
- **Category:** Functional
- **Location:** `lib/features/stall/screens/grower_home_screen.dart`, `lib/features/stall/controllers/grower_home_controller.dart`

**Expected:**

After publishing a product, the new product appears in the grower Home preview or is among the newest up-to-three own products.

**Actual:**

The initial retest identified the missing product. The refactored Grower Home now resolves the stream and shows `Checkpoint Spinach`.

**Steps to Reproduce:**

1. Start as grower Ahmad.
2. Publish a product named `Checkpoint Spinach`.
3. Open Grower Home.
4. Observe the My products preview.

**Evidence:**

The focused widget test `T5.1 published product appears on Grower Home` passed after the refactor.

---

### BUG-02 Published Product Is Missing from Buyer Market

- **Severity:** High
- **Category:** Functional
- **Location:** `lib/features/market/controllers/market_controller.dart`, `lib/features/market/screens/market_screen.dart`

**Expected:**

After publication, the buyer Market watch stream includes the new product and search can find it.

**Actual:**

The initial retest found no result for `Checkpoint`. The refactored Market now receives and renders `Checkpoint Spinach`, and the search passes.

**Steps to Reproduce:**

1. Publish `Checkpoint Spinach` from the grower session.
2. Switch to the buyer session.
3. Open Buyer Market.
4. Search for `Checkpoint`.

**Evidence:**

The focused widget test `T5.3 published product appears on Buyer Market` passed after the refactor.

---

### BUG-03 Stall Route Is Still a Placeholder

- **Severity:** High
- **Category:** Functional
- **Location:** `lib/app/router.dart:128`

**Expected:**

The Grower Stall route lists every own product with art, stock, price, and update access.

**Actual:**

The initial retest found the placeholder route. The refactored Stall route now displays the grower's own products.

**Steps to Reproduce:**

1. Publish `Stall Spinach` as grower Ahmad.
2. Navigate directly to `/grower/stall`.
3. Observe the route content.

**Evidence:**

The focused widget test `T5.3/T5.4 published product appears on Grower Stall` passed after the refactor.

---

## 5. Final Status

**Status:** PASSED

**Summary:**

All Phase 5 Checkpoint A scenarios pass after the refactor. Sell validation, publication streams, Grower Home, Buyer Market, and Grower Stall now demonstrate the published-product flow.

**Required Action:**

None.

---

# Retest History

## Retest - 2027-01-01

**Status:** PASSED

**Issues Retested:**

- [BUG-01] — Resolved
- [BUG-02] — Resolved
- [BUG-03] — Resolved

**New Issues:**

- None.
