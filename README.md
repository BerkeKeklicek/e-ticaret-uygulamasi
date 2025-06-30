# E-Commerce Flutter App

A modern, modular, and scalable e-commerce application built with Flutter using the MVVM (Model-View-ViewModel) architecture.  
This project demonstrates best practices in state management, code organization, and UI design for a cross-platform shopping experience.

---

## ✨ Features

- User registration & login
- Product listing & details
- Shopping cart management
- Favorites (wishlist) functionality
- Order history
- Profile management & update
- Local database with SQLite (via sqflite)
- Responsive and modern UI
- MVVM architecture with Provider

---

## 📁 Project Structure

```
lib/
  models/         # Data models (User, Product, Order, CartItem)
  viewmodels/     # Business logic & state management (Provider)
  services/       # Data access, API, and database helpers
  views/          # UI screens, grouped by feature
    cart/
    favorites/
    home/
    product/
    profile/
    auth/
    payment/
    main_layout/
    welcome/
  main.dart       # App entry point
```

---

## 🛠️ Technologies & Packages

- **Flutter** (3.x)
- **Provider** (state management)
- **sqflite** (local database)
- **dio** (networking)
- **google_fonts**, **carousel_slider**, **flutter_screenutil** (UI/UX)
- **go_router** (navigation)
- **intl** (localization/formatting)
- See `pubspec.yaml` for the full list

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install)
- Android Studio, VS Code, or any Flutter-compatible IDE

### Installation

1. **Clone the repository:**
   ```sh
   git clone https://github.com/yourusername/your-repo-name.git
   cd your-repo-name
   ```

2. **Install dependencies:**
   ```sh
   flutter pub get
   ```

3. **Run the app:**
   ```sh
   flutter run
   ```

### Building APK

```sh
flutter build apk --release
```

---

## 🧩 Architecture

This project uses the **MVVM** pattern:

- **Model:** Data classes (e.g., `Product`, `User`, `Order`)
- **ViewModel:** Business logic, state, and data manipulation (Provider)
- **View:** UI screens, separated by feature in `views/`

All business logic and data access are handled in the `viewmodels/` and `services/` layers, keeping UI code clean and maintainable.

---

## 📸 Screenshots

| Home Screen                | Cart Screen                |
|----------------------------|----------------------------|
| ![Home](screenshots/home.png) | ![Cart](screenshots/cart.png) |

| Payment Screen                | Profile Screen                |
|------------------------------|-------------------------------|
| ![Payment](screenshots/payment.png) | ![Profile](screenshots/profile.png) |

---

## 🤝 Contributing

Contributions are welcome!  
Feel free to open issues or submit pull requests for improvements, bug fixes, or new features.

---

## 📄 License

This project is licensed under the MIT License.  
See the [LICENSE](LICENSE) file for details.

---

## 📬 Contact

For questions or feedback, please open an issue or contact [your-email@example.com](mailto:your-email@example.com).

---
