# Test Log: Phase 5 Checkpoint B

**Date:** 2027-01-01
**Tester:** GitHub Copilot (Copilot SDK)
**Moderator:** Alex
**Phase:** Phase 5 - Grower Home, Selling and Stall
**Task / Implementation:** T5.4 Stall, T5.5 Update Stock, T5.6 Stock Tests

---

## 1. Scope

**Requirements Tested:**

- Stall lists every own product with art, stock, price, and Tap to update.
- Stock editor shows current stock, unit-aware stepper, and harvest-date choices.
- Save persists stock and harvest date.
- Nothing changes until Save.
- Mark as sold out shows the expected message and persists only on Save.
- Restocking changes stock from zero.
- Back with unsaved edits asks to discard.
- Stock changes reach the buyer Market.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` Phase 5, T5.4-T5.6 and Checkpoint B.
- `docs/logs/dev_logs/2027-01-01_Phase5-Stock-Updates.md`
- `docs/logs/test_logs/2027-01-01_Phase5-CheckpointA_QA.md`
- `ongoing-aquapasar-design/design/Stock.dc.html`

---

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T5.5-01 | Edit quantity and harvest date | Draft changes appear only locally; Save persists both | PASS | 18 kg to 19 kg and Yesterday persisted. |
| T5.4-01 | Published product opens from Stall | Stall product opens the stock editor | PASS | Published spinach opened and stock edited. |
| T5.5-02 | Mark sold out | Message appears and state remains unchanged until Save | PASS | Draft stock stayed 18, then Save stored 0. |
| T5.5-03 | Restock after sold out | + Add restores stock from zero | PASS | Stock restocked to 1. |
| T5.6-01 | Back with unsaved edits | Keep editing preserves draft; Discard restores saved stock | PASS | Discard confirmation and discard behavior passed. |
| T5.5-04 | Grower stock route | `/grower/stock/:productId` opens Update stock | PASS | Route test passed. |
| T5.6-02 | Stock reaches buyer Market | Saving sold out makes the buyer tile Sold out | PASS | Store change reached the buyer role and Market screen. |

---

## 3. Automated Testing

**Tests Run:**

```text
flutter test test\phase5_stock_test.dart test\phase5_checkpoint_a_test.dart
flutter test test\phase5_stock_test.dart
flutter test
flutter analyze
```

**Result:**

- Phase 5 focused suite: 10/10 passed.
- Stock/Checkpoint B suite: 6/6 passed.
- Full suite: 67/67 passed.
- Static analysis: 1 existing `pubspec.yaml` package-name info diagnostic; no errors or warnings.

**Coverage:** Stock unit stepper, harvest-date draft handling, Save, sold out, restock, discard confirmation, grower route, Stall integration, buyer Market propagation.

---

## 4. Issues Found

No blocking or confirmed defects found in the Phase 5 Checkpoint B scope.

**Non-blocking observation:**

- `flutter analyze` reports only the existing package-name style info for `aqua_pasar__flutter_app`. It does not affect Phase 5 behavior.

---

## 5. Final Status

**Status:** PASSED

**Summary:**

The complete Phase 5 implementation passes its focused stock tests and Checkpoint B buyer propagation test. The full regression suite also passes.

**Required Action:**

None.

---

# Retest History

No retest required.
