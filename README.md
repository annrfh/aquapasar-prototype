# aquapasar-prototype

## Run the prototype

### Prerequisites

- Flutter SDK with Android SDK support
- An Android emulator/device, or Chrome for local Flutter web previews

### Run locally

```powershell
flutter pub get
flutter run
```

For a debug APK:

```powershell
flutter build apk --debug
```

The output APK is written to `build\app\outputs\flutter-apk\app-debug.apk`.

### Demo accounts

The prototype uses seeded mock accounts. All demo passwords are `demo123`.

| Role | Name | Phone |
|---|---|---|
| Grower | Ahmad | `0123456789` |
| Grower | Akua Hijau | `0110000002` |
| Grower | Tani Jaya | `0110000003` |
| Buyer | Siti | `0134567890` |
| Buyer | Kafe Sudut Hijau | `0110000005` |
| Buyer | Puan Mariam | `0110000006` |

Use the Login screen with either phone/password pair above. The app is currently a mock-data prototype and does not call Firebase services.

## Demo and Screenshots

Screenshots are arranged in the order indicated by their numeric prefixes.

### Getting started

| Landing page | Choose account type | Registration details | Grower home |
| --- | --- | --- | --- |
| <img src="Demo_Screenshots/01LandingPage.png" alt="AquaPasar landing page" width="200" /> | <img src="Demo_Screenshots/02RegisterPage.png" alt="Choose whether to register as a grower or buyer" width="200" /> | <img src="Demo_Screenshots/03RegisterInfo.png" alt="Registration details and phone verification" width="200" /> | <img src="Demo_Screenshots/04GrowerMainPage.png" alt="Grower home dashboard with orders and selling actions" width="200" /> |

### Grower flow

| My stall | Add a product | Review an order | Orders |
| --- | --- | --- | --- |
| <img src="Demo_Screenshots/05GrowerStall.png" alt="Grower's stall and product inventory" width="200" /> | <img src="Demo_Screenshots/06GrowerSellAProduct.png" alt="Grower product listing form" width="200" /> | <img src="Demo_Screenshots/07GrowerOrderApproval.png" alt="Grower reviews and accepts or rejects an order" width="200" /> | <img src="Demo_Screenshots/08GrowerOrder.png" alt="Grower orders list" width="200" /> |

### Buyer flow

| Marketplace | Product details | Checkout | My orders |
| --- | --- | --- | --- |
| <img src="Demo_Screenshots/51BuyerMainPage.png" alt="Buyer marketplace with search and product filters" width="200" /> | <img src="Demo_Screenshots/52BuyerProductDetails.png" alt="Buyer product details" width="200" /> | <img src="Demo_Screenshots/53BuyerProductCheckOut.png" alt="Buyer selects quantity and delivery or pickup options" width="200" /> | <img src="Demo_Screenshots/54BuyerOrders.png" alt="Buyer's orders list" width="200" /> |