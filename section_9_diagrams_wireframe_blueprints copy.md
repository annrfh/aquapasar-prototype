# Section 9: UI/UX Prototype Design — Diagrams & Wireframe Blueprints (Member 3)

> **Usage Note:** This file provides Mermaid diagrams (which you can render directly in Markdown viewers, Notion, GitHub, or paste/adapt into Mermaid Live Editor / draw.io / Figma) plus visual wireframe layouts for **8 screens (`SCR-01` to `SCR-08`)** covering **T1–T6** and **UX1–UX5**.

## 1. Context Diagram (Level 0 DFD)

Shows the **Aquaponics Marketplace Prototype** as a single central system interacting with its two primary external actors: **Farmer (Grower)** and **Buyer**.

```mermaid
flowchart LR
    Farmer(["Farmer / Grower"])
    Buyer(["Buyer"])
    System(("Aquaponics\nMarketplace\nSystem\n(Prototype)"))

    %% Farmer <-> System
    Farmer -->|"Product details, photo,\nprice, unit, harvest date (T2)"| System
    Farmer -->|"Stock adjustments (+ / -),\nsold-out status (T3)"| System
    Farmer -->|"Order decision:\nAccept / Reject (T4)"| System
    System -->|"New order alert &\norder details (T4)"| Farmer
    System -->|"Stock / draft feedback\n& validation alerts (UX2, UX4)"| Farmer

    %% Buyer <-> System
    Buyer -->|"Search query, category\n& filter criteria (T5)"| System
    Buyer -->|"Order request: quantity,\ndelivery/pickup, payment (T6)"| System
    System -->|"Filtered produce list,\nfreshness & stock info (T5)"| Buyer
    System -->|"Order confirmation &\nstatus updates (T6)"| Buyer

```

## 2. UML Use Case Diagram

Maps the two primary actors (**Farmer** and **Buyer**) as **human stick figures** to the six core tasks (**T1–T6**) within the Aquaponics Marketplace system boundary.

### Visual Stick-Figure UML Use Case Diagram (SVG)

<svg width="820" height="440" viewBox="0 0 820 440" xmlns="http://www.w3.org/2000/svg" style="background:#ffffff;border:1px solid #d0d7de;border-radius:8px;max-width:100%;height:auto;font-family:Arial,sans-serif;">
  <!-- Farmer Stick Figure -->
  <g id="farmer-actor" stroke="#1f2328" stroke-width="2.5" fill="none">
    <circle cx="75" cy="145" r="16" fill="#f6f8fa"/>
    <line x1="75" y1="161" x2="75" y2="215"/>
    <line x1="48" y1="180" x2="102" y2="180"/>
    <line x1="75" y1="215" x2="52" y2="255"/>
    <line x1="75" y1="215" x2="98" y2="255"/>
  </g>
  <text x="75" y="278" text-anchor="middle" font-size="13" font-weight="bold" fill="#1f2328">Farmer</text>
  <text x="75" y="295" text-anchor="middle" font-size="11" fill="#57606a">(Grower)</text>

  <!-- Buyer Stick Figure -->
  <g id="buyer-actor" stroke="#1f2328" stroke-width="2.5" fill="none">
    <circle cx="745" cy="145" r="16" fill="#f6f8fa"/>
    <line x1="745" y1="161" x2="745" y2="215"/>
    <line x1="718" y1="180" x2="772" y2="180"/>
    <line x1="745" y1="215" x2="722" y2="255"/>
    <line x1="745" y1="215" x2="768" y2="255"/>
  </g>
  <text x="745" y="278" text-anchor="middle" font-size="13" font-weight="bold" fill="#1f2328">Buyer</text>

  <!-- System Boundary -->
  <rect x="155" y="20" width="510" height="400" rx="10" fill="#f6f8fa" stroke="#1f2328" stroke-width="2"/>
  <text x="410" y="43" text-anchor="middle" font-size="13" font-weight="bold" fill="#1f2328">Aquaponics Marketplace Prototype</text>

  <!-- Use Cases -->
  <g stroke="#1f2328" stroke-width="1.6" fill="#ffffff">
    <ellipse cx="410" cy="80" rx="115" ry="22"/>
    <ellipse cx="285" cy="145" rx="105" ry="22"/>
    <ellipse cx="285" cy="210" rx="105" ry="22"/>
    <ellipse cx="285" cy="275" rx="105" ry="22"/>
    <ellipse cx="535" cy="175" rx="105" ry="22"/>
    <ellipse cx="535" cy="255" rx="105" ry="22"/>
    <ellipse cx="285" cy="365" rx="95" ry="20" stroke-dasharray="4 3"/>
    <ellipse cx="535" cy="365" rx="95" ry="20" stroke-dasharray="4 3"/>
  </g>

  <!-- Use Case Labels -->
  <g font-size="11.5" fill="#1f2328" text-anchor="middle">
    <text x="410" y="84">T1: Register / Log In &amp; Role</text>
    <text x="285" y="149">T2: List Product for Sale</text>
    <text x="285" y="214">T3: Update Harvest &amp; Stock</text>
    <text x="285" y="279">T4: Receive &amp; Confirm Order</text>
    <text x="535" y="179">T5: Search, Filter &amp; View</text>
    <text x="535" y="259">T6: Place an Order</text>
    <text x="285" y="369">Save Offline Draft (UX2)</text>
    <text x="535" y="369">Validate Stock &amp; Confirm (UX4)</text>
  </g>

  <!-- Actor Associations -->
  <g stroke="#24292f" stroke-width="1.5">
    <!-- Farmer lines -->
    <line x1="95" y1="175" x2="295" y2="80"/>
    <line x1="102" y1="180" x2="180" y2="145"/>
    <line x1="102" y1="185" x2="180" y2="210"/>
    <line x1="102" y1="190" x2="180" y2="275"/>

    <!-- Buyer lines -->
    <line x1="725" y1="175" x2="525" y2="80"/>
    <line x1="718" y1="180" x2="640" y2="175"/>
    <line x1="718" y1="185" x2="640" y2="255"/>
  </g>

  <!-- Include / Extend Relationships -->
  <g stroke="#57606a" stroke-width="1.3" stroke-dasharray="5 4" fill="none">
    <line x1="285" y1="167" x2="285" y2="345"/>
    <line x1="535" y1="277" x2="535" y2="345"/>
  </g>
  <text x="292" y="315" font-size="10.5" fill="#57606a">&lt;&lt;extend&gt;&gt; (offline)</text>
  <text x="542" y="315" font-size="10.5" fill="#57606a">&lt;&lt;include&gt;&gt;</text>
</svg>

### Stick-Figure ASCII Fallback (If viewing in plain text)

```
     O                      +-------------------------------------------+
    /|\                     |     Aquaponics Marketplace Prototype        |
    / \                     |                                           |
  Farmer--------------------|---- (T1: Register / Log In & Select Role) ----|----O
  (Grower)                  |                                           |   /|\
    |                       |  (T2: List Product)   (T5: Search/View)   |   / \
    +-----------------------|----  |               \                    |----Buyer
    |                       |      v (extend)         v                   |
    +-----------------------|---- (Save Draft)       (T6: Place Order) ---|----+
    |                       |                           | (include)     |
    +-----------------------|---- (T3: Update Stock)    v               |
                            |    (T4: Confirm Order) (Validate/Confirm) |
                            +-------------------------------------------+
```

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

## 5. User-Flow Diagram (Covering T1–T6 + Edge Cases)

Shows decision points for **offline saving**, **stock validation**, and **action confirmation** directly tied to **UX2–UX4**.

```mermaid
flowchart TD
    A["Start: Open App"] --> B["Select Language BM or EN and Role"]
    B --> C["T1: Register or Log In"]
    C --> D{"Role Selected?"}

    D -->|"Farmer"| E["Farmer Home: My Products"]
    E --> F{"Farmer Action"}
    F -->|"List Product T2"| G["Fill Form: Photo, Type, Qty, Unit, Price, Harvest Date"]
    G --> H{"Online Connection?"}
    H -->|"Yes"| I["Publish Listing and Show Stock Updated"]
    H -->|"No"| J["Save Offline Draft and Sync Later"]

    F -->|"Update Stock T3"| K["Adjust Qty with + or - or Mark Sold Out"]
    K --> L["Confirm Harvest Date and Save"]
    L --> M["Show Stock Updated"]

    F -->|"Manage Order T4"| N["Open Incoming Order Details"]
    N --> O{"Accept or Reject?"}
    O -->|"Accept"| P["Confirm Accept and Move to Active Orders"]
    O -->|"Reject"| Q["Confirm Reject and Notify Buyer"]

    D -->|"Buyer"| R["Buyer Home: Marketplace"]
    R --> S["T5: Search, Filter by Category, Price, Distance or Harvest Date and View Item"]
    S --> T["T6: Tap Order, Set Qty, Delivery or Pickup and Payment"]
    T --> U{"Qty Within Stock?"}
    U -->|"No"| V["Show Stock Limit Warning"]
    V --> T
    U -->|"Yes"| W["Review Summary and Confirm Order"]
    W --> X["Display Order Confirmation with Order ID"]
```

## 6. Low-Fidelity Wireframe Blueprints (`SCR-01` to `SCR-08`)

Use these structural blueprints in Figma/Penpot to build your **8 low-fidelity wireframes** (large touch targets $\ge 48\text{dp}$, visible text labels on all icons, clear units like `kg` / `piece`, and step indicators where helpful).

### `SCR-01` — Welcome, Role Selection & Auth (`T1` | Shared)

```mermaid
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

```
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

```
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

```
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

```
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

```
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

```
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

```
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