# Test Log: Recent UI Polish

**Date:** 2027-01-02<br>
**Tester:** GitHub Copilot (Copilot SDK)<br>
**Moderator:** Alex<br>
**Phase:** Post-fix UI polish — Phase 4 Buyer flow, Phase 5 Grower Home, shared shell
**Task / Implementation:** Regression, design-reference, and accessibility verification of recent UI refinements

---

## 1. Scope

**Requirements Tested:**

- Grower Home “Check order” and Buyer “Send order” button colors match their design references.
- Role navigation header gradient and scallop edges render as intended.
- Grower Home product preview uses the requested one-large/two-stacked layout at supported widths.
- Product text remains readable and does not overflow with enlarged system text.
- Buyer order round-trip and existing test coverage remain functional.

**References:**

- `docs/plans/WEB_TO_FLUTTER_PLAN.md`, T4.4 and T5.1.
- `docs/logs/fix_logs/2027-01-02_FIX_Buttons_Reference-Colors.md`
- `docs/logs/fix_logs/2027-01-02_FIX_Header_Scallop-Edges-and-Gradient.md`
- `docs/logs/fix_logs/2027-01-02_FIX_Grower-Home-Product-Preview-Layout.md`
- `docs/logs/fix_logs/2027-01-02_FIX_Grower-Home-Featured-Product-Text.md`
- `docs/design_reference/17 - Buyer - check order.png`
- `ongoing-aquapasar-design/design/Summary.dc.html` and `Depth.dc.html`

---

## 2. Test Results

| ID | Test / Scenario | Expected Result | Status | Notes |
|---|---|---|---|---|
| T-01 | Full Flutter unit/widget suite | All existing tests pass | PASS | 84 tests passed after removing the temporary accessibility probe. |
| T-02 | Buyer order round-trip integration | Buyer can submit an order and complete the tested flow | PASS | 2 integration tests passed. |
| T-03 | Grower Home product layout at 320, 360, 390, and 430 dp | One featured product beside two stacked products, without layout failure | PASS | Existing widget assertions pass; exact proportions still differ from the reference (see BUG-03). |
| T-04 | Buyer “Send order” color compared with screenshot 17 | Coral gradient matches the reference | FAIL | The reference is coral; the app uses teal. The current widget assertion also expects teal. |
| T-05 | Grower Home at 360 dp and text scale 1.3 | Small product details remain readable without overflow | FAIL | Temporary widget probe reproduced a 4 px `RenderFlex` overflow. The probe was removed after verification. |
| T-06 | Static analysis | No new errors or warnings | WARN | One existing `package_names` info at `pubspec.yaml:1`; `flutter analyze` exits 1 because of this info. |

---

## 3. Automated Testing

**Tests Run:**

```text
flutter test
flutter test integration_test/order_round_trip_test.dart
flutter analyze
```

**Result:**

- Full unit/widget suite: 84 passed, 0 failed.
- Buyer order round-trip integration: 2 passed.
- Accessibility probe: failed as described in T-05; temporary file `test/audit_temporary_grower_home_text_scale_test.dart` was removed after the run.
- Static analysis: no errors or warnings; one existing `package_names` info at `pubspec.yaml:1`. The analyzer exits 1 because of this info.
- Not run: manual visual verification on a physical phone after the latest UI changes.

**Coverage:** Recent UI behavior, product layout assertions at four widths, full unit/widget regression, and Buyer order round-trip. Reference comparison used the checked-in design screenshot and read-only HTML designs.

---

## 4. Issues Found

### [BUG-UI-01] Buyer “Send order” color does not match the reference

- **Severity:** Medium
- **Category:** UI
- **Location:** `lib/features/orders/screens/checkout_screen.dart:207`; `test/phase4_buyer_flow_test.dart:130`

**Expected:**

The Buyer “Send order” button uses the coral gradient shown in `docs/design_reference/17 - Buyer - check order.png` and `Summary.dc.html`.

**Actual:**

The checkout uses `AppButtonVariant.teal`. The widget test asserts teal, so it passes while preserving the mismatch with the reference.

**Steps to Reproduce:**

1. Open the Buyer checkout screen.
2. Compare its “Send order” button with `docs/design_reference/17 - Buyer - check order.png`.
3. Observe the app button is teal while the reference button is coral.

**Evidence:**

The checked-in screenshot and `Summary.dc.html` show a coral gradient (`#DD5530` to `#B93A18`). The current checkout implementation and its widget assertion specify teal.

### [BUG-UI-02] Small product details overflow at enlarged text scale

- **Severity:** Medium
- **Category:** Accessibility / UI
- **Location:** `lib/features/stall/screens/grower_home_screen.dart:328-350`

**Expected:**

Small product details remain visible and the layout does not overflow at a 1.3 text scale. Body text should meet the project’s 14sp minimum.

**Actual:**

At 360 dp width and text scale 1.3, the small product detail `Column` overflows by 4 px. Its price text has a base font size of 12sp.

**Steps to Reproduce:**

1. Open Grower Home with three products.
2. Set the test viewport to 360 dp and text scale to 1.3.
3. Observe the `RenderFlex` overflow in the small product detail tile.

**Evidence:**

The temporary widget probe reported `RenderFlex overflowed by 4.0 pixels`; its assertion failed. The probe was removed after the audit run.

### [BUG-UI-03] Grower Home product preview proportions differ from the reference

- **Severity:** Low
- **Category:** UI
- **Location:** `lib/features/stall/screens/grower_home_screen.dart:251-282`

**Expected:**

The design uses a `1fr:1.15fr` column ratio, a 10 dp gap, a 192 dp row, and featured-product name/quantity sizes of 19/30sp.

**Actual:**

The implementation uses equal-width columns, an 8 dp gap, a 196 dp row, and featured-product name/quantity sizes of 18/24sp. The requested one-large/two-stacked arrangement itself passes the existing layout tests.

**Steps to Reproduce:**

1. Open Grower Home with three products.
2. Compare the product preview with `Depth.dc.html`.
3. Observe the column proportions, spacing, row height, and featured text sizes.

**Evidence:**

`Depth.dc.html` specifies the reference dimensions and text sizes; the corresponding Flutter values are in the listed location.

---

## 5. Final Status

**Status:** CONDITIONALLY PASSED

**Summary:**

The full unit/widget suite and Buyer order integration pass, and the requested product arrangement works across the tested widths. The Buyer action color is still inconsistent with the reference, and an enlarged-text layout overflows.

**Required Action:**

Correct the Buyer button color and its test expectation, fix the small-tile text scaling/overflow, and review the remaining low-severity product-preview fidelity differences before sign-off.

---

# Retest History

Not applicable; this is the initial QA report for these recent UI refinements.
