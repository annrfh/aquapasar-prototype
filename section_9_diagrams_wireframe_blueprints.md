# Section 9: UI/UX Prototype Design — Diagrams & Wireframe Blueprints (Member 3)

> **Usage Note:** This file provides Mermaid diagrams (which you can render directly in Markdown viewers, Notion, GitHub, or paste/adapt into Mermaid Live Editor / draw.io / Figma) plus visual wireframe layouts for **8 screens (`SCR-01` to `SCR-08`)** covering **T1–T6** and **UX1–UX5**.

---

## 1. Context Diagram (Level 0 DFD)

Shows the **Aquaponics Marketplace Prototype** as a single central system interacting with its two primary external actors: **Farmer (Grower)** and **Buyer**.

```mermaid
flowchart LR
    Farmer(["Farmer / Grower"])
    Buyer(["Buyer"])
    System(("Aquaponics\nMarketplace\nSystem\n(Prototype)"))

    %% Farmer <-> System
    Farmer -->|"Product details, photo,\nprice, unit, harvest date"| System
    Farmer -->|"Stock adjustments (+ / -),\nsold-out status"| System
    Farmer -->|"Order decision:\nAccept / Reject"| System
    System -->|"New order alert &\norder details"| Farmer
    System -->|"Stock / draft feedback\n& validation alerts"| Farmer

    %% Buyer <-> System
    Buyer -->|"Search query, category\n& filter criteria"| System
    Buyer -->|"Order request: quantity,\ndelivery/pickup, payment"| System
    System -->|"Filtered produce list,\nfreshness & stock info"| Buyer
    System -->|"Order confirmation &\nstatus updates"| Buyer
```

---

## 2. UML Use Case Diagram

Maps the two primary actors (**Farmer** and **Buyer**) to the six core tasks (**T1–T6**) within the Aquaponics Marketplace system boundary.

```mermaid
flowchart TB
    subgraph SystemBoundary["Aquaponics Marketplace Prototype"]
        UC1(["T1: Register / Log In\n& Select Role"])
        UC2(["T2: List Product\nfor Sale"])
        UC3(["T3: Update Harvest\n& Stock"])
        UC4(["T4: Receive & Confirm\n/ Reject Order"])
        UC5(["T5: Search, Filter &\nView Product Details"])
        UC6(["T6: Place an Order"])

        UC_OFFLINE(["Save Offline Draft\n(Poor Connection)"])
        UC_CONFIRM(["Confirm Action\n(Prevent Mis-Tap)"])
        UC_STOCK(["Validate Available\nStock (UX4)"])

        UC2 -.->|"<<extend>>\nif offline"| UC_OFFLINE
        UC4 -.->|"<<include>>"| UC_CONFIRM
        UC6 -.->|"<<include>>"| UC_STOCK
    end

    Farmer(["Farmer\n(Grower)"])
    Buyer(["Buyer"])

    Farmer --- UC1
    Farmer --- UC2
    Farmer --- UC3
    Farmer --- UC4

    Buyer --- UC1
    Buyer --- UC5
    Buyer --- UC6
```

---

## 3. UML Sequence Diagram (End-to-End Order & Stock Flow: T6 → T4 → T3)

Illustrates how **Buyer UI**, **Marketplace System**, and **Farmer UI** coordinate when a buyer places an order (`T6`), a farmer confirms/rejects it (`T4`), and stock updates (`T3`).

```mermaid
sequenceDiagram
    autonumber
    actor Buyer as Buyer
    participant BUI as Buyer UI (SCR-07 / SCR-08)
    participant SYS as Marketplace System (Simulated)
    participant FUI as Farmer UI (SCR-05 / SCR-02)
    actor Farmer as Farmer

    Buyer->>BUI: Tap "Order", enter quantity & select Delivery/Pickup (T6)
    BUI->>SYS: Validate quantity against available stock (UX4)
    alt Quantity exceeds available stock
        SYS-->>BUI: Show inline warning & max available stock
        BUI-->>Buyer: Prompt to adjust quantity
    else Quantity valid
        SYS-->>BUI: Display itemized summary & "Confirm Order" button
        Buyer->>BUI: Tap "Confirm Order"
        BUI->>SYS: Submit order & create order record
        SYS-->>BUI: Show Order Confirmation + Order ID (UX2)
        SYS-->>FUI: Push new-order alert & order details (T4)
        FUI-->>Farmer: Display incoming order card with labeled buttons (UX5)
        Farmer->>FUI: Tap "Accept" (or "Reject")
        FUI-->>Farmer: Show confirmation prompt to prevent accidental tap
        Farmer->>FUI: Confirm decision
        FUI->>SYS: Update order status & adjust stock count (T3)
        SYS-->>FUI: Show "Order Accepted & Stock Updated" toast (UX2)
        SYS-->>BUI: Update buyer order status
    end
```

---

## 4. Information Architecture (Navigation Map)

Replaces the mismatched crop/weather hierarchy with a clean, dual-role mobile structure featuring **3 bottom navigation tabs per role** and labeled navigation items (**UX1, UX5**).

```mermaid
flowchart TD
    START["App Launch\nLanguage Toggle (BM / EN)"] --> ROLE["Role Selection\n(Farmer vs. Buyer)"]
    ROLE --> AUTH["T1: Register / Log In\n(Phone + OTP + Password) [SCR-01]"]

    AUTH -->|Farmer Role| F_HOME["Farmer Home & My Products\n[SCR-02]"]
    AUTH -->|Buyer Role| B_HOME["Buyer Marketplace Home\n[SCR-06]"]

    %% Farmer Bottom Nav (3 Labeled Tabs)
    subgraph FarmerNav["Farmer Bottom Nav (Labeled Icons - UX5)"]
        F_HOME --- F_TAB1["Tab 1: My Products\n(T2, T3)"]
        F_HOME --- F_TAB2["Tab 2: Orders\n(T4)"]
        F_HOME --- F_TAB3["Tab 3: Profile\n(Language / Farm Info)"]
    end

    F_TAB1 --> F_LIST["T2: List New Product\n[SCR-03]"]
    F_TAB1 --> F_STOCK["T3: Update Stock & Harvest\n[SCR-04]"]
    F_TAB2 --> F_ORD_DET["T4: Order Details & Confirm\n[SCR-05]"]

    %% Buyer Bottom Nav (3 Labeled Tabs)
    subgraph BuyerNav["Buyer Bottom Nav (Labeled Icons - UX5)"]
        B_HOME --- B_TAB1["Tab 1: Marketplace\n(T5)"]
        B_HOME --- B_TAB2["Tab 2: My Orders\n(T6 Status)"]
        B_HOME --- B_TAB3["Tab 3: Profile\n(Language / Address)"]
    end

    B_TAB1 --> B_DETAIL["T5: Product Details\n[SCR-07]"]
    B_DETAIL --> B_CHECKOUT["T6: Checkout & Confirmation\n[SCR-08]"]
    B_CHECKOUT --> B_TAB2
```

---

## 5. User-Flow Diagram (Covering T1–T6 + Edge Cases)

Shows decision points for **offline saving**, **stock validation**, and **action confirmation** directly tied to **UX2–UX4**.

```mermaid
flowchart TD
    A(["Start"]) --> B["Select Language (BM/EN) & Role"]
    B --> C{"Existing Account?"}
    C -->|Yes| D["Log In (Phone/Password)"]
    C -->|No| E["Register (Phone + OTP + Role) [T1]"]
    D --> F{"Role?"}
    E --> F

    %% Grower Branch
    F -->|Farmer| G["View My Products [SCR-02]"]
    G --> H{"Action?"}
    H -->|List Product [T2]| I["Fill Form: Photo, Type, Qty+Unit, Price, Harvest [SCR-03]"]
    I --> J{"Internet Available?"}
    J -->|Yes| K["Publish Listing + Toast Confirmation [UX2]"]
    J -->|No| L["Save Offline Draft + Banner [UX2]"]

    H -->|Update Stock [T3]| M["Adjust Qty (+/-) or Mark Sold Out [SCR-04]"]
    M --> N["Save Changes + 'Stock Updated' Feedback"]

    H -->|Manage Order [T4]| O["Open Order Details [SCR-05]"]
    O --> P{"Accept or Reject?"}
    P --> Q["Confirmation Modal [UX4] -> Update Status"]

    %% Buyer Branch
    F -->|Buyer| R["Browse / Search / Filter Produce [T5] [SCR-06]"]
    R --> S["Open Product Details & Freshness Info [SCR-07]"]
    S --> T["Tap Order, Choose Qty & Delivery/Pickup [T6] [SCR-08]"]
    T --> U{"Qty <= Stock & Fields Valid?"}
    U -->|No| V["Show Inline Error / Stock Limit [UX4]"]
    V --> T
    U -->|Yes| W["Review Summary -> Confirm Order -> Show Order ID [UX2]"]
```

---

## 6. Low-Fidelity Wireframe Blueprints (`SCR-01` to `SCR-08`)

Use these structural blueprints in Figma/Penpot to build your **8 low-fidelity wireframes** (large touch targets $\ge 48\text{dp}$, visible text labels on all icons, clear units like `kg` / `piece`, and step indicators where helpful).

### `SCR-01` — Welcome, Role Selection & Auth (`T1` | Shared)
```text
+-----------------------------------+
| [BM | EN]        AQUAPONICS MARKET|
+-----------------------------------+
|  [Logo / Simple Farm+Fish Icon]   |
|  Fresh Aquaponics, Direct to You  |
|                                   |
|  I am a:                          |
|  +-------------+  +-------------+ |
|  | [Farmer]    |  | [Buyer]     | |
|  | Farmer      |  | Buyer       | |
|  +-------------+  +-------------+ |
|                                   |
|  Phone Number: [+60 ___________ ] |
|  OTP Code:     [ _  _  _  _ ]     |
|                                   |
|  [      Continue (Step 1/2)     ] |
|  Already registered? Log In       |
+-----------------------------------+
```

### `SCR-02` — Farmer Dashboard & My Products (`T2`, `T3` | Farmer)
```text
+-----------------------------------+
| My Products      [Offline: OK/Sync]|
+-----------------------------------+
| [Active: 4] [Low Stock: 1] [Sold:1]|
|                                   |
| +-------------------------------+ |
| | [Img] Red Tilapia             | |
| |       18 kg left | RM 14 / kg | |
| |       Harvested: Today        | |
| |       [Update Stock]          | |
| +-------------------------------+ |
| +-------------------------------+ |
| | [Img] Kangkung (Leafy)        | |
| |       5 kg left  | RM 4 / kg  | |
| |       [Update Stock]          | |
| +-------------------------------+ |
|                                   |
| [   + Sell New Product (T2)     ] |
+-----------------------------------+
| [My Prod.] | [Orders (2)] | [Prof.]|  <-- Labeled Nav
+-----------------------------------+
```

### `SCR-03` — List New Product Form (`T2` | Farmer)
```text
+-----------------------------------+
| <- Back    List Product (Step 1/2)|
+-----------------------------------+
| [ + Add / Take Produce Photo ]    |
|                                   |
| Category: (x) Fish  ( ) Vegetables|
| Product Name: [Red Tilapia      ] |
| Quantity:     [ 25 ] Unit:[kg v]  |
| Price:        [14.00] per [kg v]  |
| Harvest Date: [28 Nov 2026  [Cal]]|
|                                   |
| [      Publish Listing          ] |
| [      Save as Draft (Offline)  ] |
+-----------------------------------+
```

### `SCR-04` — Update Harvest & Stock (`T3` | Farmer)
```text
+-----------------------------------+
| <- Back    Update Stock           |
+-----------------------------------+
| Red Tilapia (RM 14.00 / kg)       |
| Current Stock: 18 kg              |
|                                   |
| Adjust Quantity:                  |
|   [  -  ]    [   12   ]    [  +  ] |
|                                   |
| Harvest Date: [28 Nov 2026  [Cal]]|
| [ ] Mark Item as Sold Out         |
|                                   |
| [      Save Stock Update        ] |
+-----------------------------------+
```

### `SCR-05` — Incoming Order Details & Confirmation (`T4` | Farmer)
```text
+-----------------------------------+
| <- Back    Order #ORD-1042        |
+-----------------------------------+
| Status: Pending Farmer Action     |
| Buyer:  Siti (Green Bowl Cafe)    |
|                                   |
| Items:                            |
| - Red Tilapia: 10 kg x RM 14      |
| - Kangkung:     4 kg x RM 4       |
| Total: RM 156.00                  |
|                                   |
| Fulfillment: Delivery             |
| Address: 12 Jln Maju, Seri Kemb.  |
| Preferred Date: 29 Nov, Morning   |
|                                   |
| [   Reject Order  ] [Accept Order]|
+-----------------------------------+
```

### `SCR-06` — Buyer Marketplace Home, Search & Filters (`T5` | Buyer)
```text
+-----------------------------------+
| Marketplace      Location: Seri K.|
+-----------------------------------+
| [Search fish or vegetables...  Q ] |
| [All] [Fish] [Vegetables] [Filter]|
|                                   |
| +-------------------------------+ |
| | [Img] Red Tilapia  | Fresh    | |
| |       RM 14 / kg   | 18 kg left | |
| |       Harvested: Today | 3.2 km | |
| +-------------------------------+ |
| +-------------------------------+ |
| | [Img] Lettuce      | Harvested| |
| |       RM 5 / kg    | 12 kg left | |
| |       Harvested: Today | 2.8 km | |
| +-------------------------------+ |
+-----------------------------------+
| [Market]  | [My Orders] | [Prof.] |
+-----------------------------------+
```

### `SCR-07` — Product Details & Freshness Info (`T5` | Buyer)
```text
+-----------------------------------+
| <- Back    Product Details        |
+-----------------------------------+
| +-------------------------------+ |
| |       [Large Produce Photo]   | |
| +-------------------------------+ |
| Red Tilapia — Aquaponics Farm A   |
| RM 14.00 / kg   | Available: 18 kg|
| Harvest Date: 28 Nov 2026         |
|                                   |
| Quality & Farming Info:           |
| - Closed-loop aquaponics (sample  |
|   water check passed / no chem.)  |
| - Pickup or Local Delivery        |
|                                   |
| [       Order This Item         ] |
+-----------------------------------+
```

### `SCR-08` — Checkout & Order Confirmation (`T6` | Buyer)
```text
+-----------------------------------+
| <- Back    Order Summary (Step 2/2)|
+-----------------------------------+
| Item: Red Tilapia (RM 14.00 / kg) |
| Qty: [ - ] [ 5 ] [ + ] (Max 18 kg)|
|                                   |
| Method: (x) Delivery  ( ) Pickup  |
| Address: [12 Jln Maju, Seri Kemb.]|
| Payment: [Cash on Delivery / E-W v]|
|                                   |
| Subtotal (5 kg):      RM 70.00    |
| Delivery Fee:         RM  5.00    |
| Total Payable:        RM 75.00    |
|                                   |
| [       Confirm Order           ] |
+-----------------------------------+
```