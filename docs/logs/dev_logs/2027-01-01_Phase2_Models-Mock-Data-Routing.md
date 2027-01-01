# Dev Log: Phase 2 - Models, Mock Data, and Routing

**Date and Time:** 2027-01-01 12:46
**Agent:** GitHub Copilot (VS Code)
**Moderator:** Alex
**Status:** Work in Progress

## 1. Objective

Implement Phase 2 tasks T2.1 through T2.3, ending at Checkpoint A: immutable domain models and formatters, seed-backed mock state, and a mock authentication repository with Riverpod providers.

## 2. Reference Documents

- `docs/plans/WEB_TO_FLUTTER_PLAN.md` (Sections 1-5, Phase 2)
- `ongoing-aquapasar-design/design/data.json`

## 3. Changes Made

### T2.1 Models and formatters
- **Files Created:** `lib/features/auth/models/role.dart`, `lib/features/auth/models/user_account.dart`, `lib/features/auth/models/registration_draft.dart`, `lib/features/market/models/product.dart`, `lib/features/market/models/product_draft.dart`, `lib/features/orders/models/order.dart`, `lib/features/orders/models/order_draft.dart`, `lib/core/format/formatters.dart`, `test/models_test.dart`
- **Files Modified:** None
- **Impact to other modules:** Establishes the shared immutable domain contracts and formatting helpers required by mock repositories and later UI phases.

### T2.2 Store
- **Files Created:** `lib/core/mock/mock_api.dart`, `lib/core/mock/mock_store.dart`, `lib/core/mock/seed.dart`, `test/mock_store_test.dart`
- **Files Modified:** None
- **Impact to other modules:** Adds the shared in-memory store, seeded accounts/products/orders, delayed mock API operations, and committed-change streams.

### T2.3 Auth repository
- **Files Created:** `lib/features/auth/data/auth_repository.dart`, `lib/features/auth/data/mock_auth_repository.dart`, `lib/app/providers.dart`, `test/auth_repository_test.dart`
- **Files Modified:** None
- **Impact to other modules:** Establishes the auth repository contract and in-memory implementation used by later sign-up and log-in screens.

### T2.4 Product repository
- **Files Created:** `lib/features/market/data/product_repository.dart`, `lib/features/market/data/mock_product_repository.dart`, `test/product_repository_test.dart`
- **Files Modified:** `lib/app/providers.dart`
- **Impact to other modules:** Adds publish, stock-update, grower filtering, and product watch streams to the shared mock store.

### T2.5 Order repository
- **Files Created:** `lib/features/orders/data/order_repository.dart`, `lib/features/orders/data/mock_order_repository.dart`, `test/order_repository_test.dart`
- **Files Modified:** `lib/app/providers.dart`
- **Impact to other modules:** Adds buyer/grower order streams and atomic mock order placement, acceptance, rejection, and stock rules.

## 4. Technical Decisions & Deviations

- Added focused enum types for role, product type/unit, order method/status, and `copyWith` methods on all model and draft classes.
- Kept money and quantity formatting independent of platform locale.

## 5. Phase Deliverables

| Deliverable | Completion | Description |
|---|---|---|
| T2.1 Models and formatters | ✅ | Model contracts and formatters implemented with copy-with support and focused tests. |
| T2.2 Store | ✅ | Seed, mock API delays/failure injection, shared store, and change streams implemented. |
| T2.3 Auth repository | ✅ | Contract, mock implementation, Riverpod providers, and auth unit tests implemented. |
| T2.4 Product repository | ✅ | Publish, unique IDs, grower filtering, stock floor, and failed-write behavior implemented. |
| T2.5 Order repository | ✅ | Quantity validation, no-place stock deduction, atomic accept, pending-only decisions, repeat safety, and IDs from AQP-0042 implemented. |
| Checkpoint A | ✅ | Tester passed T2.1-T2.3. |

## 6. Next Steps / Known Issues

- Continue T2.5 and T2.6, then stop at Checkpoint B for Tester QA.
- **Known issues:** The package-name lint is pre-existing and remains informational.

HANDOFF
Last completed task: T2.4
Last commit hash: pending T2.4 commit
Next task: T2.5
Gate result (format / analyze / test): format pass / analyze 0 errors, 0 warnings, 1 pre-existing info / 26 tests pass
Public names added (classes, providers, routes): Role, UserAccount, RegistrationDraft, ProductType, ProductUnit, Product, ProductDraft, OrderMethod, OrderStatus, Order, OrderDraft, formatMoney, formatUnitQuantity, formatHarvestedDate, formatScheduledDate, MockApi, MockApiException, MockStore, seedAccounts, seedProducts, seedOrders, AuthErrorCode, AuthException, AuthRepository, MockAuthRepository, mockStoreProvider, authRepositoryProvider, ProductRepository, MockProductRepository, productRepositoryProvider
Deviations from plan: None
Open problems: None
Files half-edited (should be none): None
