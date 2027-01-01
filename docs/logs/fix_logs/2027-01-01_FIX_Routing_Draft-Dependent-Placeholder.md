# Fix Log: Routing - Draft-Dependent Placeholder

**Date and Time:** 2027-01-01 22:15
**Agent:** GitHub Copilot (Copilot SDK)
**Moderator:** Alex
**Status:** Completed
**Fix Type:** Bug Fix

---

## 1. Triggered By

- **QA Report / Audit Log:** `docs/logs/audit_logs/2027-01-01_AUDIT_Phase7-Release-Audit.md`
- **Error Summary:** Direct navigation to review-publish or checkout routes could show placeholder screens instead of rejecting missing draft state.

## 2. Root Cause

The router returned `PlaceholderScreen` when a route had no required `ProductDraft` or `OrderDraft` extra. Those fallbacks were not valid application states and were not backed by a completed control flow.

## 3. Changes Made

- Replaced missing-draft review-publish fallback with `UnknownRouteScreen`.
- Replaced missing-draft checkout fallback with `UnknownRouteScreen`.
- Removed the unused `PlaceholderScreen` widget.
- Added router widget coverage for direct navigation to both draft-dependent routes.

- **Files Modified:** `lib/app/router.dart`, `lib/app/shells.dart`, `test/router_test.dart`
- **Files Created:** None
- **Files Deleted:** None

## 4. Verification Notes

- `flutter test test/router_test.dart` passes all 6 tests, including the two direct-navigation fallbacks.

## 5. Ready for Retest

- [x] Yes — The Tester agent should cover the invalid direct-route behavior in the final regression if needed.
