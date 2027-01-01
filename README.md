<h1 align="center">Al ve Götür</h1>

<p align="center">
  A Turkish-language Flutter storefront with a live catalog, local accounts and simulated checkout.
</p>

<p align="center">
  <strong>Flutter</strong> &nbsp;·&nbsp; Dart &nbsp;·&nbsp; Provider &nbsp;·&nbsp; Dio &nbsp;·&nbsp; SharedPreferences
</p>

<p align="center">
  <a href="#run-locally">Run locally</a> &nbsp; / &nbsp;
  <a href="#inside-the-app">Architecture</a> &nbsp; / &nbsp;
  <a href="#verification">Tests</a> &nbsp; / &nbsp;
  <a href="LICENSE">MIT license</a>
</p>

## Storefront

| Discover | Product details | Favorites |
| :---: | :---: | :---: |
| [![Catalog with a featured jacket and category filters](screenshots/home.png)](screenshots/home.png) | [![Product sheet with a quantity selector](screenshots/detail.png)](screenshots/detail.png) | [![Saved items for the active account](screenshots/favorites.png)](screenshots/favorites.png) |

Search by title or description, filter by category and sort by price or rating. Open a product to choose a quantity, or use the **+** button to add one unit directly from the grid.

| Shopping cart | Checkout | Profile & orders |
| :---: | :---: | :---: |
| [![Shopping cart with quantity controls and a subtotal](screenshots/cart.png)](screenshots/cart.png) | [![Delivery form and coupon applied to a demo order](screenshots/payment.png)](screenshots/payment.png) | [![Local profile and expandable order history](screenshots/profile.png)](screenshots/profile.png) |

The screenshots were captured from Flutter widgets at 412 × 892 logical pixels using a fictional local account and a cached [Fake Store API](https://fakestoreapi.com/products) response. Product names, images and USD prices come from the catalog.

## Run locally

Use Flutter with Dart 3.7 or a compatible Dart 3 release, plus an Android emulator or a connected device. The catalog and remote images require internet access. No API key or backend setup is required.

```sh
git clone https://github.com/BerkeKeklicek/e-ticaret-uygulamasi.git
cd e-ticaret-uygulamasi
flutter pub get
flutter run
```

### Try a complete order

1. Choose **Misafir olarak devam et** to browse as a guest, or create a local account and sign in.
2. Add products worth at least **$20**. Open **Sepet** and select **Ödemeye geç**.
3. Enter fictional delivery details. Choose **KUPON10** for 10% off a $20 subtotal or **KUPON50** for 50% off a $100 subtotal.
4. Tap **Siparişi tamamla**. Open the latest order in **Profil** and verify that the cart is empty.

> [!NOTE]
> Checkout is a simulation. It collects no card credentials, processes no payment and sends no order to a merchant. Use fictional profile details and a unique demo password.

## Inside the app

The app follows an MVVM-style structure. Provider scopes the shopping state to the active account. Switching accounts replaces the navigation stack and creates a separate set of view models.

| Responsibility | Implementation |
| --- | --- |
| Session lifecycle | [SessionRoot](lib/main.dart) restores local sign-in or guest mode and scopes the providers. |
| Catalog | [ProductService](lib/services/product_service.dart) loads products through Dio. [ProductViewModel](lib/viewmodels/product_viewmodel.dart) applies search and category filters in memory. |
| Shared visual system | [Store UI](lib/views/store_ui.dart) defines the palette, typography, quantity controls, totals and checkout actions. |
| Checkout | [ShopStore](lib/services/shop_store.dart) queues writes and saves the updated cart and order history together. |
| Local accounts | [UserService](lib/services/user_service.dart) manages profiles and migrates legacy password records to salted PBKDF2-HMAC-SHA256 values. |

### Why the cart and order history share a record

A checkout can fail after the user taps the button. The store checks that the cart still matches the submitted items, then writes one snapshot with the new order and an empty cart. The UI publishes that change only after the write succeeds. A failed write leaves the cart available for another attempt.

### Storage boundaries

Accounts, favorites and orders stay on the device. Guest sessions share one guest shopping history per installation. Older records without a reliable owner remain untouched. SharedPreferences provides neither server-side authentication nor durable transaction guarantees.

## Verification

```sh
flutter analyze
flutter test
```

The [test suite](test/widget_test.dart) uses in-memory preferences. It covers catalog parsing, favorites, quantity changes, account isolation, failed and duplicate checkouts, password migration, session restoration and cart widget updates.

---

Built by [Şükrü Berke Keklicek](https://github.com/BerkeKeklicek) · [MIT License](LICENSE)
