# Flutter E-Commerce Demo

Browse the [Fake Store API](https://fakestoreapi.com/products) catalog, search by title or description, filter by category, and save favorites. Add items to a cart, apply a coupon, and review simulated orders on the profile screen.

**Demo only.** Use fictional data. Checkout does not charge a card or send an order to a merchant. Local accounts do not provide server-side identity verification. Do not enter real payment details or reuse a password.

## Run locally

Use Flutter with Dart 3.7 or a compatible newer Dart 3 release. Connect an Android device or start an emulator. The product catalog and remote images need internet access.

```sh
git clone --branch develop https://github.com/BerkeKeklicek/e-ticaret-uygulamasi.git
cd e-ticaret-uygulamasi
flutter pub get
flutter run
```

No backend credentials are needed. Continue as a guest or register a local account, then sign in. To try a discount, add at least $20 of products and select `KUPON10` at checkout.

## Screenshots


| Home Screen                | Cart Screen                |
|----------------------------|----------------------------|
| ![Home](screenshots/home.png) | ![Cart](screenshots/cart.png) |

| Payment Screen                | Profile Screen                |
|------------------------------|-------------------------------|
| ![Payment](screenshots/payment.png) | ![Profile](screenshots/profile.png) |

## How the app works

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | Restore the session and recreate scoped providers when the account changes |
| `lib/views/` | Flutter screens, forms and navigation |
| `lib/viewmodels/` | Provider and ChangeNotifier state, search, filters and cart actions |
| `lib/services/product_service.dart` | Dio requests to Fake Store API |
| `lib/services/shop_store.dart` | Queue writes and save the cart and order history together |
| `lib/services/user_service.dart` | Local profiles, account migration and session lifecycle |
| `lib/models/` | Product, cart item, order and user data |

### Local data and upgrades

- SharedPreferences holds local demo data. Each account has its own cart, favorites and orders. Guest sessions on the same installation share a guest profile for shopping data.
- Local passwords are checked against salted PBKDF2-HMAC-SHA256 values. The first launch converts old password records before removing the legacy list. This may take a moment. Profile and order data remain readable on the device.
- The old shared shopping keys have no reliable owner. They are left untouched and are not assigned to any account. Data does not sync across devices.
- Checkout updates a single local snapshot. SharedPreferences does not guarantee durable transactions. This sample is unsuitable for real purchases.

## Verification

```sh
flutter analyze
flutter test
```

The tests use in-memory preferences and no live API. For a manual check, add two items, check out, then open Profile. The order should retain both items while the cart is empty. Sign out, create a second account and confirm the first account's orders are absent.

## License

[MIT](LICENSE)
