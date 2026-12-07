# 🚗 OBPARK Mobile Application

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![iOS](https://img.shields.io/badge/iOS-15.0%2B-000000?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com)
[![Android](https://img.shields.io/badge/Android-21%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://developer.android.com)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2B%20Riverpod-074139?style=for-the-badge)](https://riverpod.dev)
[![Package Version](https://img.shields.io/badge/Version-0.1.12%2B17-1A817F?style=for-the-badge)](file:///home/vivek/office/OBPARK-APP/pubspec.yaml)

**OBPARK** is a premier, feature-rich smart mobility and vehicle care ecosystem built with Flutter. Designed for modern vehicle owners, OBPARK provides seamless access to on-demand doorstep mechanics, smart parking slot reservations, EV charging station discovery, traffic challan payments, FASTag recharges, vehicle insurance management, and comprehensive car maintenance services across **Android** and **iOS**.

---

## 🌟 Key Features & Modules

### 🛠️ 1. Book a Mechanic (11-Screen Complete Dynamic Lifecycle)
An end-to-end interactive journey for booking professional doorstep mechanics:
1. **Service Selection (`BookMechanicScreen.dart`):** Categorized list of popular car services with search filtering and responsive grid layouts.
2. **Dynamic Vehicle & Garage (`BookMechanicVehicleDetailsScreen.dart`):** Personal garage selection, auto-filled registration numbers, and new vehicle modal.
3. **Location Selection (`BookMechanicChooseLocationScreen.dart`):** Interactive Google Maps with real-time GPS location detection, drag-to-pin position, custom markers, and address presets.
4. **Date & Slot Selection (`BookMechanicSelectDateTimeScreen.dart`):** Horizontal date picker with real-time day calculation and dynamic time slot selection.
5. **Booking Summary (`BookMechanicBookingSummaryScreen.dart`):** Itemized price breakdown, inspection items, coupon codes, and address confirmation.
6. **Multi-Method Payments (`BookMechanicPaymentScreen.dart`):** UPI, Cards, Net Banking, and Cash on Delivery.
7. **Mechanic Matching Radar (`BookMechanicFindingScreen.dart`):** Animated radar screen finding certified mechanics in real-time.
8. **Live Mechanic Tracking (`BookMechanicAssignedScreen.dart`):** Live map tracking, route display, ETA calculation, and direct contact shortcuts.
9. **Booking Confirmed (`BookMechanicConfirmedScreen.dart`):** Booking ID and technician assignment details.
10. **Service in Progress (`BookMechanicServiceInProgressScreen.dart`):** Real-time vertical stepper tracking inspection, progress, and quality check.
11. **Service Completed & Review (`BookMechanicCompletedScreen.dart`):** Summary, downloadable invoice trigger, and 5-star rating experience.

---

### 🅿️ 2. Smart Parking Slot Reservation
- Search nearby verified parking lots with real-time availability.
- Reserve parking slots in advance with automated entry/exit QR codes.
- Integrated turn-by-turn navigation via Google Maps.

---

### ⚡ 3. EV Charging Station Finder
- Locate nearby EV charging hubs with real-time plug availability (CCS2, Type 2, CHAdeMO).
- Filter by fast charging speed (kW), pricing, and operational status.

---

### 📑 4. Traffic Challan & PUCC Tracker
- Instant traffic challan lookup by vehicle registration number.
- Direct digital challan payment integration.
- PUCC expiry tracking and renewal reminders.

---

### 🏷️ 5. FASTag & Vehicle Insurance Services
- Instant FASTag wallet recharge and balance checking.
- Centralized insurance policy dashboard with expiry notifications.

---

### 🔐 6. Secure Cross-Platform Authentication
- **Phone OTP Verification:** Powered by Firebase Authentication with automatic OTP retrieval.
- **Google OAuth 2.0:** One-tap sign-in with Google Authentication (Android & iOS with native URL schemes).
- **Sign in with Apple:** Native Apple authentication for iOS users (Apple App Store Guideline 4.8 compliant).
- **Account Deletion:** In-app account deletion flow meeting Apple Guideline 5.1.1(v).
- **Token Exchange Sync:** Resilient session fallback supporting offline/degraded backend states.

---

## 🏗️ Architecture & Technology Stack

OBPARK follows **Clean Architecture** principles to separate concerns:

```
                  ┌───────────────────────────────────────────┐
                  │            Presentation Layer             │
                  │   (Screens, Widgets, Riverpod Notifiers) │
                  └─────────────────────┬─────────────────────┘
                                        │
                                        ▼
                  ┌───────────────────────────────────────────┐
                  │               Domain Layer                │
                  │        (Entities, Use Cases, Value)       │
                  └─────────────────────┬─────────────────────┘
                                        │
                                        ▼
                  ┌───────────────────────────────────────────┐
                  │                Data Layer                 │
                  │   (DTOs, Repositories, API DataSources)   │
                  └───────────────────────────────────────────┘
```

### Tech Stack Specifications:
- **Framework:** Flutter `3.x` (Dart `3.x`)
- **State Management:** `flutter_riverpod` (`Notifier`, `StateNotifier`, `ConsumerStatefulWidget`)
- **Maps & Navigation:** `google_maps_flutter`, `geolocator`, `permission_handler`
- **Authentication:** `firebase_auth`, `google_sign_in`, `sign_in_with_apple`
- **Networking:** `http` / REST API
- **UI Components & Icons:** `flutter_svg`, `cupertino_icons`, Custom Brand Typography (`Microgramma`)
- **Supported Platforms:** Android (minSdk 21), iOS (iOS 15.0+)

---

## 📁 Project Directory Structure

```
OBPARK-APP/
├── android/                        # Native Android configuration & Gradle build scripts
│   └── app/
│       ├── build.gradle.kts        # Application ID (obpark.app), SDK versions
│       └── google-services.json    # Firebase Android configuration
├── ios/                            # Native iOS configuration & Xcode project files
│   ├── Flutter/
│   │   ├── Debug.xcconfig          # Debug keys (GOOGLE_MAPS_IOS_API_KEY, REVERSED_CLIENT_ID)
│   │   └── Release.xcconfig        # Release keys for production builds
│   ├── Runner/
│   │   ├── AppDelegate.swift       # Google Maps iOS initialization
│   │   ├── GoogleService-Info.plist# Firebase iOS configuration
│   │   └── Info.plist              # Permissions, URL schemes & bundle identifiers
│   ├── Podfile                     # CocoaPods dependency specification (iOS 15.0)
│   └── Runner.xcworkspace          # Xcode workspace (always open this for iOS builds)
├── assets/                         # SVG icons, images, fonts, and brand assets
│   ├── images/                     # Service SVGs, banners, and illustrations
│   └── Fonts/                      # Microgramma and Michroma font assets
├── lib/                            # Application source code
│   ├── data/                       # DTOs, API clients, and auth remote services
│   ├── domain/                     # Entities and business interfaces
│   ├── models/                     # Data models
│   ├── providers/                  # Riverpod providers (auth, user, booking)
│   ├── services/                   # Google Maps and remote services
│   ├── widgets/                    # Reusable UI widgets
│   ├── firebase_options.dart       # Default Firebase options for iOS & Android
│   ├── main.dart                   # Application entry point
│   └── Screens/                    # Feature screens (login, home, booking, profile)
├── pubspec.yaml                    # Dependencies and package metadata (v0.1.12+17)
└── README.md                       # Project documentation
```

---

## 🚀 Getting Started & Development Setup

### 1. Prerequisites
- **Flutter SDK:** Version `3.27.0` or higher
- **JDK:** OpenJDK `21` (For Android Gradle builds)
- **Xcode & CocoaPods:** Version 15+ & CocoaPods 1.15+ (For iOS builds on macOS)
- **Android Studio:** With Android SDK 34+

### 2. Clone the Repository
```bash
git clone git@github.com:obrive-industries/OBPARK-APP.git
cd OBPARK-APP
```

### 3. Install Dependencies
```bash
flutter pub get
```

### 4. Setup iOS Dependencies (macOS only)
```bash
cd ios
pod install
cd ..
```

### 5. Run the Application
```bash
# Run on connected Android device / Emulator
flutter run -d android

# Run on connected iPhone / iOS Simulator (macOS)
flutter run -d ios
```

---

## 📦 Building for Production Release

### 🤖 Android Releases

#### 1. Android Release APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

#### 2. Android App Bundle (AAB for Google Play Store)
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

---

### 🍏 iOS Releases (Apple App Store & TestFlight)

#### 1. Build the Release IPA
Run from the root project directory on a Mac:
```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..
flutter build ipa --release
```
Output: `build/ios/ipa/OBPARK.ipa`

#### 2. Upload to App Store Connect / TestFlight
- **Via Apple Transporter:**
  1. Open the free **Transporter** app on macOS.
  2. Drag and drop `build/ios/ipa/OBPARK.ipa` into Transporter.
  3. Click **Deliver**.
- **Via Xcode Organizer:**
  1. Open `ios/Runner.xcworkspace` in Xcode.
  2. Select menu: **Window → Organizer**.
  3. Select the latest archive and click **Distribute App → App Store Connect → Upload**.

---

## 🧪 Testing & Static Analysis

```bash
# Run code analysis
flutter analyze

# Run unit and widget tests
flutter test
```

---

## 🎨 Design System
- **Brand Colors:** Dark Teal (`#074139`), Action Gradient (`#1A817F` → `#59D0B5`), Accent Green (`#00E676`)
- **Typography:** `Microgramma` bold headers and `Michroma` UI body text.
- **Components:** Rounded surfaces (`BorderRadius.circular(16)`), subtle elevations, and dynamic state feedback.

---

## 📄 License & Ownership
Copyright © 2026 **Obrive Industries**. All rights reserved. Private repository — unauthorized copying or distribution is strictly prohibited.

