# Fix Log: Orders - Double-Tap Send

**Date and Time:** 2027-01-01 19:20
**Agent:** AI assistant using Copilot SDK
**Moderator:** Alex
**Status:** Completed
**Fix Type:** Bug Fix

---

## 1. Triggered By

- **QA Report / Audit Log:** Double-check of T4.4–T4.6
- **Error Summary:** Back-to-back send taps could complete duplicate order writes before the state-driven loading flag fully prevented the second callback.

## 2. Root Cause

The checkout `_submitting` field was state-driven only. It could remain insufficient for an immediate second callback when mock or async timing allowed the action twice before the widget rebuild fully disabled the button.

## 3. Changes Made

- Added a synchronous `_submissionLock` in `CheckoutScreen`.
- `_sendOrder()` now rejects repeated calls before changing UI state or starting the repository operation.
- The lock is released only after the write succeeds or fails.

- **Files Modified:** `lib/features/orders/screens/checkout_screen.dart`, `test/phase4_buyer_flow_test.dart`
- **Files Created:** `docs/logs/fix_logs/2027-01-01_FIX_Orders_Double-Tap-Send.md`
- **Files Deleted:** None

## 4. Verification Notes

- `flutter test --no-pub test/phase4_buyer_flow_test.dart test/order_repository_test.dart`
- 10 tests passed.
- The focused double-tap test now verifies one order from one send action.

## 5. Ready for Retest

- [x] Yes — The double-tap scenario and surrounding buyer-flow tests have been rerun.

### Follow-up Fix: 2027-01-01

- **Status:** Completed
- **Additional Changes:** Added a per-checkout idempotency key to `OrderDraft`. The mock order repository now shares in-flight requests and returns the existing order for repeated successful requests with the same key. Failed requests clear the in-flight entry so the same draft can be retried.
- **Verification:** `flutter test --no-pub` passed all 55 tests. `flutter analyze --no-pub` reported only the existing package-name info in `pubspec.yaml`.
