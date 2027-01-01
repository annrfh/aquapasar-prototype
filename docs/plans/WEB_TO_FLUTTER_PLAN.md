# AquaPasar: web design to Flutter (UI with mock data)

- **Status:** Execution plan. No AquaPasar feature code is written yet.
- **Prepared:** 31 December 2026, against the `dev` branch and the frozen design.
- **Save as:** `docs/plans/WEB_TO_FLUTTER_PLAN.md`
- **Flutter package:** `aqua_pasar__flutter_app` (repository root). **Android application ID:** `ssw3307.uiux.aquaPasar`
- **Design source of truth (frozen, read-only):** `ongoing-aquapasar-design/design/`
- **Moderator:** Alex

---

## 1. Goal and boundaries

Build every grower and buyer screen as a working Android app on in-memory mock data.

**In scope:** all 19 app screens, mock sign-up and log in, browsing, ordering, listing, stock updates, accept or reject, shared state between the two roles.

**Out of scope:** Firebase SDKs and calls, real SMS, camera and photo upload, payments other than cash on receipt, push alerts, BM/EN toggle, offline drafts, iOS, web, the `Greens` and `Fishes` showcase pages.

**Overrides `.github/agent/developer/agent.md`:** its Firebase mission does not apply to this plan. Do not add `firebase_*` packages or call any Firebase API. A later plan covers integration. No Firebase ping is needed here.

**Truth order:** this plan → `design/*.dc.html` and `data.json` → everything else. `AquaPasar Prototype.html`, `Demo_Screenshots/` and `section_9_diagrams_wireframe_blueprints.md` are background only.

**Persistence:** data lives for one app run. Closing the app restores the seed data.

---

## 2. Execution rules

1. Run one phase at a time, tasks in order. Do not start a later phase's files.
2. Commit each task: `feat(p<phase>): T<phase>.<task> <summary>`, with the issue tag if one matches.
3. **Tester checkpoint after every 3 tasks.** The developer agent stops. The moderator invokes the tester. A `FAILED` result is fixed and retested before the next task starts.
4. Keep one dev log per phase in `docs/logs/dev_logs/`, using the template. Update it after every task.
5. Fixes go to `docs/logs/fix_logs/`, test results to `docs/logs/test_logs/`.
6. Keep `package:material_ui/material_ui.dart`, which the project already uses. Do not mix in `package:flutter/material.dart`.
7. Never edit the four protected Android/Firebase files or the design folders.
8. Common gate after every task: `dart format lib test`, `flutter analyze`, `flutter test`.

### Handoff block (add under "Next Steps / Known Issues" in every dev log)

```
HANDOFF
Last completed task:
Last commit hash:
Next task:
Gate result (format / analyze / test):
Public names added (classes, providers, routes):
Deviations from plan:
Open problems:
Files half-edited (should be none):
```

Start prompt for any model:

> Read `.github/agents/developer.agent.md` and `.github/agent/developer/agent.md`, then `docs/plans/WEB_TO_FLUTTER_PLAN.md` sections 1–5 and Phase N, then the latest dev log in `docs/logs/dev_logs/`. Continue from its HANDOFF block. Do task TN.x only.

If a quota runs out mid-task, commit only what passes the gate and record the rest in the handoff.

---

## 3. Model assignment

| Phase | Work | Suggested | Fallback | Tasks |
|---|---|---|---|---|
| 0 | Preparation | GPT-6 Luna High | Helium Medium | 3 |
| 1 | Theme, assets, shared widgets | Helium High | Hydrogen High | 6 |
| 2 | Models, mock data, routing | Helium High | Hydrogen High | 6 |
| 3 | Welcome, sign-up, log in | GPT-6 Luna High | Helium Medium | 6 |
| 4 | Buyer flow | Helium Medium | Hydrogen Medium | 6 |
| 5 | Grower home, selling, stall | Helium Medium | Hydrogen Medium | 6 |
| 6 | Grower orders, cross-role state | Helium High | Hydrogen High | 3 |
| 7 | Acceptance and audit | GPT-6 Luna High | Helium High | 3 |
| 8 | Optional animation polish | Helium Medium | Luna High | 3 |

Helium leads the design-setting and state-heavy phases. Luna takes tightly specified work, which also spreads your two quotas. These are starting choices: if a model fails the gate twice on one task, switch to the fallback or a higher setting.

---

## 4. Shared contracts

### 4.1 Dependencies

Add with `flutter pub add`, so versions resolve against your SDK: `flutter_riverpod`, `go_router`, `flutter_svg`. Dev: `integration_test` (from the Flutter SDK). No code generation.

### 4.2 Folder layout

```
lib/
  main.dart
  app/            app.dart, providers.dart, router.dart, routes.dart, shells.dart
  core/theme/     app_colors.dart, app_text.dart, app_metrics.dart, app_theme.dart
  core/mock/      mock_api.dart, mock_store.dart, seed.dart
  core/format/    formatters.dart
  shared/widgets/
  features/
    auth/   market/   orders/   stall/
      (each: models/, data/, controllers/, screens/, widgets/ as needed)
assets/  fonts/  art/
```

### 4.3 Design tokens

| Token | Value |
|---|---|
| Ink / page background | `#10302F` / `#F2F6F3` |
| Teal gradient (header, primary) | `#14808A` → `#0A545B` |
| Sell button lip | `#06383D` |
| Coral gradient (urgent action) | `#DD5530` → `#B93A18` |
| Soft teal (steppers, active tab) | `#D5EAEC` |
| Success chip / error text / error chip | `#DCEFD9` / `#A33314` / `#FBE3DC` |
| Borders | `#C5D6D0`, `#D3DED8` |
| Fonts | Baloo 2 (600, 700) headings and `b`; Nunito (600, 700) body; bundled, OFL |
| Sizes | body 15; h1 28–30; h2 19; input 17 |
| Radius | card 20–24; input 16; pill button 26; back chip 24; nav top 28 |
| Heights | button 52; chip 48; input 54; stepper 52 |
| Card shadow | (0,4) `rgba(16,48,47,.14)` + (0,10) blur 20 `rgba(16,48,47,.12)` |
| Header edge | 18 px scallop, 39 px period, colour `#0A545B` |

The mockup frame is 390 × 844. Layouts must scroll and adapt from 320 to 430 wide. Do not hard-code the frame.

### 4.4 Models

| Model | Fields |
|---|---|
| `Role` | `grower`, `buyer` |
| `UserAccount` | `id`, `role`, `name`, `phone`, `password` (mock only), `farm?`, `km?`, `address?` |
| `Product` | `id`, `name`, `type` (`fish`, `vegetable`), `art`, `price` (double), `unit` (`kg`, `bunch`), `stock` (int), `growerId`, `harvestedOn` |
| `Order` | `id` (`AQP-0041`), `buyerId`, `productId`, `qty`, `unitPrice`, `method` (`delivery`, `pickup`), `status`, `scheduledAt?`, `address`, `createdAt` |
| `OrderStatus` | `pending` (design "new"), `accepted`, `rejected`, `delivered` |

`unitPrice` is copied onto the order, so a later price change does not alter it. Money, unit plurals ("bunches") and dates are formatted only in `core/format/`.

### 4.5 Repositories

```dart
abstract class AuthRepository {
  Stream<UserAccount?> watchSession();
  Future<void> requestCode(String phone);
  bool isCodeValid(String code);                    // "4821"
  Future<UserAccount> register(RegistrationDraft d, String password);
  Future<UserAccount> signIn(String phone, String password, Role role);
  Future<void> signOut();
}
abstract class ProductRepository {
  Stream<List<Product>> watchAll();
  Stream<List<Product>> watchByGrower(String growerId);
  Stream<Product?> watch(String id);
  Future<Product> publish(ProductDraft d);
  Future<void> updateStock(String id, int stock, DateTime harvestedOn);
}
abstract class OrderRepository {
  Stream<List<Order>> watchForBuyer(String buyerId);
  Stream<List<Order>> watchForGrower(String growerId);
  Stream<Order?> watch(String id);
  Future<Order> place(OrderDraft d);
  Future<void> accept(String id);   // deducts stock atomically
  Future<void> reject(String id);
}
```

One `MockStore` backs all three. `MockApi` delays reads 350 ms and writes 650 ms; tests inject zero. Operation names follow `<feature>.<method>`, and a test can make any one fail once.

### 4.6 Seed data

Take growers, buyers, products and orders from `data.json` exactly. Add:

| Demo account | Phone | Password |
|---|---|---|
| Ahmad (grower) | 012 345 6789 | demo123 |
| Siti (buyer) | 013 456 7890 | demo123 |

The demo clock is Thursday 12 November 2026, matching the design's order dates.

### 4.7 Routes

| Path | Screen | Design file | Bottom nav |
|---|---|---|---|
| `/welcome` | Role choice | Welcome | — |
| `/register/:role/details` | Name, phone, code | Details, BuyerDetails | — |
| `/register/:role/password` | Password | Password, BuyerPassword | — |
| `/login` | Log in | Login | — |
| `/grower/home` | Home | Depth | Grower |
| `/grower/sell` | Sell form | Sell | Grower |
| `/grower/orders` | Orders | Orders | Grower |
| `/grower/sell/review` | Check and publish | Review | — |
| `/grower/sell/published/:productId` | Live | Published | — |
| `/grower/stall` | My stall | Stall | — |
| `/grower/stock/:productId` | Update stock | Stock | — |
| `/grower/orders/:orderId` | Order detail | Order | — |
| `/buyer/market` | Market | Market | Buyer |
| `/buyer/orders` | My orders | MyOrders | Buyer |
| `/buyer/product/:productId` | Product | Product | — |
| `/buyer/checkout` | Summary | Summary | — |
| `/buyer/sent/:orderId` | Order sent | OrderSent | — |

Signed-out users are sent to `/welcome`. A user cannot open the other role's routes. Deeper screens are pushed, so Back returns to wherever the user came from.

### 4.8 Where the app differs from the mockup

The mockup is a click-through. These changes are intentional, so the tester must not report them as defects.

| Mockup | App |
|---|---|
| Stock screen always shows red tilapia | Any product the grower owns can be edited |
| Order screen always shows the first new order | Opens the order that was tapped |
| Publish, Save, Send order only navigate | They change the mock data |
| Log in accepts anything | Checks phone, password and role |
| No way to sign out | **Addition:** tap the grower's initial on Home; a sign-out icon on the Market header. Both confirm first |
| No buyer view of a rejection | **Addition:** "Rejected" chip in My orders |
| No date picker | New orders show "Time to be arranged" |
| Buyer sign-up asks for no address | New buyers get the demo address |
| Photo button does nothing | Shows "Photos are coming later" |
| Animations | Static until Phase 8 |

---

## Phase 0: Preparation

**Model:** GPT-6 Luna High (fallback: Helium Medium).

**Your part:** replace the plan in `docs/plans/` with this version, connect a phone or start an emulator, invoke the agent, then glance at the running app.

**T0.1 Android package.** `namespace` and `applicationId` are already `ssw3307.uiux.aquaPasar`. Move `MainActivity.kt` to `android/app/src/main/kotlin/ssw3307/uiux/aquaPasar/` and set its `package` line to match. Do not edit the Gradle files or add the Google Services plugin.

**T0.2 Baseline.** Build and run the starter app on the device. Record `flutter --version` and the result in the first dev log.

**T0.3 Agent files.** Replace `<WEB_TO_FLUTTER_PLAN>` in both agent files with `WEB_TO_FLUTTER_PLAN`. Commit.

> **Checkpoint** (tester): app installs under the new ID and opens without crashing.

### Design references

For each screen use both: the screenshot in `docs/design_reference/` for appearance, and the matching `.dc.html` for exact sizes, colours, text and behaviour. States with no screenshot (code sent, wrong code, confirm reject, sold out, vegetables selected) are defined in that source.

| Screenshot | Design file | Screenshot | Design file |
|---|---|---|---|
| 01 | Welcome | 11 | Stall |
| 02 | Details | 12 | Stock |
| 03 | Password | 13 | Orders |
| 04 | BuyerDetails | 14 | Order |
| 05 | BuyerPassword | 15 | Market |
| 06 | Login | 16 | Product |
| 07 | Depth | 17 | Summary |
| 08 | Sell | 18 | OrderSent |
| 09 | Review | 19 | MyOrders |
| 10 | Published | 20, 21 | Showcases, not built |

---

## Phase 1: Theme, assets and shared widgets

**Model:** Helium High. **Needs:** Phase 0.

**T1.1 Project setup.** Add dependencies. Replace the counter app in `lib/main.dart` with `ProviderScope` and `app/app.dart`. Replace the starter test with a launch test.

**T1.2 Theme.** Create the four `core/theme/` files from 4.3. Bundle the fonts and licences in `assets/fonts/` and declare them in `pubspec.yaml`.

**T1.3 Art.** In `assets/art/`:
- Decode the four embedded base64 PNGs (180 px wide) from `Depth.dc.html` and `Market.dc.html`: `kangkung.png`, `lettuce.png`, `catfish.png`, `fish_general.png`.
- Export the inline SVGs as files: `tilapia.svg`, `leaf.svg`, the logo, role and navigation icons. Copy the shared gradient definitions (`#f`, `#l`) into each SVG that uses them.
- Create `shared/widgets/product_art.dart`: `art` key → asset; unknown fish → general fish; unknown vegetable → leaf.
- Never paste base64 into Dart.

> **Checkpoint A** (tester): launch, fonts offline, every art asset renders against the screenshots.

**T1.4 Page structure.** `app_page.dart`, `app_header.dart` (gradient, title, subtitle, back chip, trailing slot), `scallop_edge.dart` (CustomPainter), `app_card.dart`.

**T1.5 Controls.** `app_button.dart` (teal, coral, white, danger text; loading and disabled), `app_text_field.dart`, `choice_chip_row.dart`, `quantity_stepper.dart` (min, max), `back_chip.dart`.

**T1.6 Display and navigation pieces.** `status_chip.dart`, `product_row.dart`, `order_progress.dart` (Sent, Accepted, Delivered), `grower_nav_bar.dart` (raised centre Sell), `buyer_nav_bar.dart`, loading, empty and error views. Widget tests for button loading, stepper limits and navigation selection.

> **Checkpoint B** (tester): widgets at 320 and 430 wide and 1.3× text, touch targets at least 48.

**Done when:** no widget holds sample data or raw colour values, and all gates pass.

---

## Phase 2: Models, mock data and routing

**Model:** Helium High. **Needs:** Phase 1.

**T2.1 Models and formatters.** `features/auth/models/` (`role.dart`, `user_account.dart`, `registration_draft.dart`), `features/market/models/` (`product.dart`, `product_draft.dart`), `features/orders/models/` (`order.dart`, `order_draft.dart`), `core/format/formatters.dart`. Immutable, with `copyWith`.

**T2.2 Store.** `core/mock/mock_api.dart`, `mock_store.dart`, `seed.dart`. Streams emit on every committed change. A failed write changes nothing.

**T2.3 Auth repository.** Interface, mock and providers. Unit tests: register, duplicate phone rejected, wrong password, wrong role, sign out.

> **Checkpoint A** (tester): seed matches `data.json`, auth tests pass.

**T2.4 Product repository.** Publish gives a unique ID. Stock cannot go below 0.

**T2.5 Order repository.** `place` requires `1 ≤ qty ≤ stock` and does **not** deduct stock. `accept` rechecks stock, deducts and sets the status in one step. Only `pending` orders can be accepted or rejected. Repeated calls change nothing. IDs continue from `AQP-0042`.

**T2.6 Router and shells.** `routes.dart`, `router.dart`, `shells.dart` with a `StatefulShellRoute` per role, role guards, and an unknown-route screen. Each route shows a titled placeholder until its phase replaces it.

> **Checkpoint B** (tester): stock and order rules, guards, Android Back.

---

## Phase 3: Welcome, sign-up and log in

**Model:** GPT-6 Luna High. **Needs:** Phase 2. Screens go in `features/auth/screens/`.

**T3.1** `welcome_screen.dart`: logo, two role cards, "I already have an account".

**T3.2** `register_details_screen.dart`, one screen for both roles. Step 2 of 3. "Send me a code" needs a name and at least 9 phone digits, else "Enter your name and phone number." Then show "Code sent. Sample code: 4821". A wrong code shows "Enter the code 4821." "Next" appears only when all is valid.

**T3.3** `register_password_screen.dart`. Step 3 of 3, minimum 6 characters ("Use at least 6 characters."), show/hide. "Done" registers, signs in and opens that role's home. A duplicate phone shows an error with a link to log in.

> **Checkpoint A** (tester): both sign-up paths, validation messages, keyboard does not cover buttons.

**T3.4** `login_screen.dart`: phone, password, show/hide, "Log in as grower", "Log in as buyer". Failures show an inline message and keep the input.

**T3.5** Session handling: startup redirect, `widgets/sign_out_dialog.dart`, clear drafts and navigation history on sign out.

**T3.6** Widget tests for both sign-ups, both log-ins, wrong password, sign out, and Back after sign out.

> **Checkpoint B** (tester): no signed-in screen is reachable after sign out.

---

## Phase 4: Buyer flow

**Model:** Helium Medium. **Needs:** Phase 3.

**T4.1 Market.** `features/market/screens/market_screen.dart`, `controllers/market_controller.dart`. "Fresh today, {name}", name search (case-insensitive), All / Fish / Vegetables, rows with art, farm, km and price. Empty result state. Sold-out products show "Sold out" and cannot be ordered.

**T4.2 Product.** `product_screen.dart`. Large art, seller and distance, price, harvest date, stock. Quantity starts at 2 (kg) or 5 (bunch), capped to stock. Delivery / Pick up, live total, "Cash on receipt", "Check my order".

**T4.3 Summary.** `features/orders/screens/checkout_screen.dart`, `controllers/checkout_controller.dart`. Item, method with address or "Collect from {farm}", sum, total. "Change something" returns with choices kept.

> **Checkpoint A** (tester): search plus filter, quantity limits, totals (2 kg tilapia = RM 28.00).

**T4.4 Send and confirm.** "✓ Send order" places the order once (button locks while saving). `order_sent_screen.dart` shows "{farm} will confirm", item, total and progress at Sent. Back goes to Market, not to Summary.

**T4.5 My orders.** `my_orders_screen.dart`, newest first, header count, status chip and progress for pending, accepted, rejected and delivered.

**T4.6** Tests: browse → order → appears in My orders; double tap makes one order; failed write shows retry and keeps the draft; stock that fell below the draft quantity blocks sending.

> **Checkpoint B** (tester): full buyer journey on a device, against screenshots.

---

## Phase 5: Grower home, selling and stall

**Model:** Helium Medium. **Needs:** Phase 3. Phase 4 is recommended first.

**T5.1 Home.** `features/stall/screens/grower_home_screen.dart`, `controllers/grower_home_controller.dart`. Farm, "Good morning, {name}", initial (sign out). Oldest pending order with "Check order". Up to three own products: one large tile, two small, "See all {count}". Next accepted pick-up. Each block has an empty state for new growers.

**T5.2 Sell.** `sell_screen.dart`, `controllers/sell_controller.dart`. Fish: Red tilapia 14.00, Keli 11.00, Patin 10.00 per kg. Vegetables: Kangkung 2.50 per bunch, Lettuce 9.00 and Spinach 3.00 per kg. Quantity starts at 18, minimum 1. Price must be a number above 0. Photo button shows the "coming later" message.

**T5.3 Review and publish.** `review_screen.dart`, `published_screen.dart`. Values from the draft, "Change something" keeps them, "✓ Publish" creates one product harvested today. Published screen reads it by ID.

> **Checkpoint A** (tester): a published product appears on Home, Stall and the buyer's Market.

**T5.4 Stall.** `stall_screen.dart`: every own product with art, stock, price, "Tap to update".

**T5.5 Update stock.** `stock_screen.dart`, `controllers/stock_controller.dart`. Current stock, stepper (minimum 0, unit-aware), harvest date Today / Yesterday / 2 days ago, "Save", "Mark as sold out" with its message. Nothing changes until Save.

**T5.6** Tests: publish, edit, sold out, restock, Back with unsaved edits asks to discard.

> **Checkpoint B** (tester): stock changes reach the buyer screens.

---

## Phase 6: Grower orders and cross-role state

**Model:** Helium High. **Needs:** Phases 4 and 5.

**T6.1 Orders list.** `features/orders/screens/grower_orders_screen.dart`, `controllers/grower_orders_controller.dart`. "● New" and "✓ Accepted" sections, "{n} new, {m} accepted", empty state. Rejected orders are not listed.

**T6.2 Order detail.** `grower_order_screen.dart`, `controllers/order_decision_controller.dart`. Item, total, method, time, address, "Cash on receipt". "✓ Enough stock, you have {stock}", or a not-enough warning with Accept disabled. Accept applies at once. Reject asks "Reject this order?" with "Yes, reject it" and "Keep the order". Finished orders show the result without buttons.

**T6.3 Cross-role tests.** `integration_test/order_round_trip_test.dart`: Siti orders 2 kg tilapia → sign out → Ahmad accepts → stock 18 becomes 16 → sign out → Siti sees Accepted. Repeat with reject: stock unchanged.

> **Checkpoint** (tester): the round trip, repeat taps, two orders competing for the same stock.

---

## Phase 7: Acceptance and audit

**Model:** GPT-6 Luna High. **Needs:** Phases 1–6.

**T7.1 Visual pass.** Compare all 19 screens with `docs/design_reference/` at 390 wide; spot-check 320, 430 and 1.3× text. Record results in `docs/plans/ACCEPTANCE.md` and fix gaps.

**T7.2 Audit.** Developer audit with the audit template: no dead controls, no sample data in widgets, no Firebase calls, protected files and design folders untouched.

**T7.3 Release check.** All gates, both integration journeys on a device, `flutter build apk --debug`, README with run steps and demo accounts.

> **Checkpoint** (tester): full regression. Status must be `PASSED`.

---

## Phase 8: Optional animation polish

**Model:** Helium Medium. **Needs:** Phase 7 passed.

All motion goes in `core/theme/app_motion.dart` and switches off when the system disables animations.

**T8.1** Staggered entrance (600 ms) and button press feedback.
**T8.2** Swimming fish (3 s), bubbles, pulsing new-order action.
**T8.3** Kangkung sway and lettuce breathing. Check scrolling performance in profile mode.

> **Checkpoint** (tester): motion, reduced motion, no `pumpAndSettle` hangs on looping animations.

---

## 5. Definition of done

- Every route in 4.7 works on Android.
- Both roles share one set of data within a run.
- Stock changes only on publish, Save and Accept.
- Every task has a commit, every phase a dev log, every checkpoint a test log.
- Differences from the mockup are only those in 4.8.
