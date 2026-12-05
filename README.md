<p align="center">
  <img src="assets/icons/logo.png" alt="GhorBari Logo" width="160" />
</p>

<h1 align="center">GhorBari — Real Estate Mobile App</h1>

<p align="center">
  A modern Flutter real estate marketplace app for buying, renting, and selling properties in Bangladesh.<br/>
  <strong>SE331 C2 Capstone Project</strong> • Frontend (Flutter + GetX)
</p>

---

## About the Project

**GhorBari** is a full-featured real estate mobile application built with **Flutter** and **GetX**, connected to the **GhorBari Real Estate REST API** (Node.js, TypeScript, Express, MongoDB). Users can browse featured listings, search and filter properties by purpose, type, price range, bedrooms, and amenities, publish or manage their own property listings with photos, save favorites, and receive real-time notifications — with no role-based login restrictions.

---

## Key Features

- **Onboarding & Persistent Sessions**
  - One-time onboarding flow persisted via `SharedPreferences`.
  - Persistent JWT access & refresh token storage with automatic token rotation and auto-login.
- **Authentication & Verification**
  - Register with 6-digit email OTP verification and resend OTP support.
  - Login with email or phone number + password, plus Google Sign-In support.
  - Forgot password & OTP-based password reset.
  - Phone number SMS OTP verification.
- **Home & Property Discovery**
  - Featured property listings, banner slider, and quick category pills (Buy, Rent, Apartment, House, Duplex, Plot, Land, Commercial).
  - Full property catalog with infinite-scroll pagination, search, sorting, and advanced filter bottom sheet (purpose, property type, price range, minimum bedrooms, and amenities).
- **Property Details**
  - Image gallery, detailed specifications, amenities, owner/agent contact info, favorite toggling, and owner edit/delete actions.
- **Sell / List a Property**
  - Multi-section listing form supporting both **For Sale** and **For Rent** properties.
  - Multi-image upload (up to 8 photos via `multipart/form-data`) and editing of existing listings.
- **User Profile & Preferences**
  - View and edit profile details (`fullName`, `phone`, `language`, and profile photo).
  - Change password, view **My Listings**, and manage **Saved Favorites**.
  - Multi-language support (**English** & **Bangla**).
- **Notifications**
  - Notification center with unread count badge, mark single notification as read, and mark all as read.

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter (Material 3) & Dart |
| State Management, DI & Routing | GetX (`get`) |
| Networking | `http` & `http_parser` (centralized `ApiClient` with auto JWT refresh) |
| Local Storage | `shared_preferences` (`AppSharedPref`) |
| UI & Responsiveness | `flutter_screenutil_plus`, `google_fonts`, `flutter_easyloading` |
| Media | `image_picker` |
| Backend API | Node.js, TypeScript, Express, MongoDB ([API Docs](https://ghorbari-backend.vercel.app/api-docs)) |

---

## Project Structure

```text
lib/
├── core/
│   ├── api/            # ApiClient (JWT auto-refresh, multipart) & ApiEndpoint
│   ├── constants/      # Colors, images, design tokens
│   ├── font/           # Typography configuration
│   ├── localization/   # AppStrings & en/bn translations
│   ├── logger/         # AppLogger
│   ├── storage/        # AppSharedPref (onboarding, tokens, user profile)
│   └── widgets/        # Shared reusable UI components
├── features/
│   ├── all_properties/ # Paginated browse, search & advanced filters
│   ├── auth/           # Login, register, OTP verification, password reset
│   ├── bottom_nav/     # Main bottom navigation shell
│   ├── home/           # Featured listings, banners, categories
│   ├── notifications/  # Notifications list & unread badge
│   ├── onboarding/     # First-launch onboarding screens
│   ├── profile/        # Profile, my listings, favorites, password change
│   ├── property_detail/# Single property details & owner actions
│   ├── routes/         # AppRoutes & AppPages (session-aware initial route)
│   ├── search/         # Property search screen
│   └── sell/           # Publish & edit property listings with photos
├── ghorbari.dart       # Root GetMaterialApp & theme setup
└── main.dart           # App entry point & SharedPreferences init
```

---

## Backend & API

- **Base URL:** `https://ghorbari-backend.vercel.app/api/v1`
- **Swagger / OpenAPI Docs:** [https://ghorbari-backend.vercel.app/api-docs](https://ghorbari-backend.vercel.app/api-docs)
- **Demo Account:** `demo@ghorbari.app` / `DemoPass123`

---

## Getting Started

### Prerequisites

- Flutter SDK (latest stable)
- Dart SDK `^3.13.5`
- Android Studio / VS Code with an Android emulator or physical device

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/Binary-Thief/Ghorbari-Frontend.git
cd Ghorbari-Frontend

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

The generated APK will be located at `build/app/outputs/flutter-apk/app-release.apk`.
