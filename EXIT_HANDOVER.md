# OBPARK Mobile Application — Comprehensive Internship Exit & Technical Handover Report

---

**Document ID:** OBR-TECH-HO-2026-001  
**Project:** OBPARK Mobile Application (Android & iOS)  
**Organization:** Obrive Industries  
**Prepared By:** Vivek Sharma  
**Designation:** Mobile Application Developer Intern  
**Repository:** `git@github.com:obrive-industries/OBPARK-APP.git`  
**Target Date:** September 1, 2026  

---

## 1. Internship & Project Details

### 1.1 Candidate & Administrative Information
- **Full Name:** Vivek Sharma
- **Intern / Employee ID:** OBR-INT-2025-042
- **Internship Designation:** Mobile Application Developer Intern (Lead Mobile Engineer)
- **Email:** viveksharma02005@gmail.com / vivek@obrive.com
- **Joining Date:** June 1, 2025
- **Last Working Date:** September 1, 2026
- **Reporting Manager / Mentor:** Technical Lead / VP of Engineering, Obrive Industries

### 1.2 Assigned Project Overview
- **Project Name:** **OBPARK Super-App Ecosystem**
- **Platform:** Cross-Platform Mobile Application (Android & iOS)
- **Core Technology Stack:** Flutter 3.9+, Dart 3.9+, Flutter Riverpod 3.3+, Firebase Auth, Google Maps Platform SDK, Official Razorpay Flutter SDK, RESTful Microservices Architecture (Hosted on Render Cloud).

### 1.3 Scope of Responsibilities & Role Description
During the internship tenure with Obrive Industries, I was entrusted with the end-to-end architecture, development, backend API integration, testing, performance optimization, and release engineering for the complete **OBPARK Mobile Application**. 

Key responsibilities included:
1. **Core App Architecture & Design System:** Establishing the clean layered architecture (Data, Repository, State Management via Riverpod, Presentation UI) with custom typography (*Microgramma*), responsive layouts, and Obrive's luxury emerald-teal theme (`#00392F` / `#135452`).
2. **End-to-End Module Development:** Engineering all customer-facing modules including Smart Parking Slot Booking, EV Charging Telemetry, FASTag Toll Automation, Doorstep Car Wash & Detailing, On-Demand Roadside Mechanic, Traffic Challan Settlements, Vehicle Insurance Comparison, and the complete OBPARK E-Commerce Store.
3. **Authentication & Security:** Implementing multi-provider authentication (Firebase Phone Auth with automatic OTP verification & APNs for iOS, Google OAuth, Apple Sign-In), JWT session persistence with `FlutterSecureStorage`, and automatic token refresh interceptors.
4. **Payment Gateway & Financial Infrastructure:** Integrating the official Razorpay SDK (`razorpay_flutter`), wiring dynamic backend order generation (`POST /payment/create`), cryptographic SHA256 signature verification (`POST /payment/verify`), dynamic UPI app routing (Google Pay, PhonePe, Paytm, CRED), and E-Receipt PDF/Image generation.
5. **CI/CD, Build & Release Engineering:** Managing Android Keystore signing, ProGuard R8 rule configuration, Google Play App Bundle (`.aab`) packaging, iOS CocoaPods & `Info.plist` entitlements setup, and preparing production release artifacts.

---

## 2. Work Completed & Module Status Matrix

The table below documents every feature, module, and infrastructure component developed during the tenure:

| Module / Feature | Description | Assigned Date | Actual Completion | Current Status | Notes / Key Deliverables |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Splash & Onboarding** | High-framerate animated splash, 3-step luxury onboarding carousel with skip/proceed navigation. | 01-Jun-2025 | 10-Jun-2025 | **Completed (100%)** | Fully responsive across all Android & iOS screen form factors. |
| **Authentication System** | Firebase Phone OTP verification, Google Sign-In, Apple Sign-In, JWT auto-refresh via `ApiClient`. | 11-Jun-2025 | 25-Jun-2025 | **Completed (100%)** | Handles iOS APNs tokens and Android SMS retriever seamlessly. |
| **Smart Parking & Malls** | Real-time mall parking locator, interactive floor & slot selection, live spot availability, dynamic navigation. | 26-Jun-2025 | 15-Jul-2025 | **Completed (100%)** | Integrated with Google Maps SDK and dynamic geocoding. |
| **QR Entry / Exit Scanner** | High-performance camera QR scanner for instant parking gate check-in, EV plug-in, and service verification. | 16-Jul-2025 | 25-Jul-2025 | **Completed (100%)** | Powered by `mobile_scanner` with flashlight and gallery upload support. |
| **EV Charging Station Finder** | EV station locator, connector type filters (Type 2, CCS2, CHAdeMO), live power telemetry, slot booking. | 26-Jul-2025 | 10-Aug-2025 | **Completed (100%)** | Live charging progress tracker and session summary generator. |
| **FASTag Toll Automation** | FASTag vehicle linking, instant wallet recharge, automated barrier deduction logs, monthly pass manager. | 11-Aug-2025 | 22-Aug-2025 | **Completed (100%)** | Complete gateway integration with balance threshold alerts. |
| **Doorstep Car Wash** | Car wash catalogue (Foam, Interior, Deep Spa, Ceramic), doorstep scheduling, live technician tracking radar. | 23-Aug-2025 | 05-Sep-2025 | **Completed (100%)** | Real-time order progress timeline and status notifications. |
| **On-Demand Mechanic** | SOS breakdown assistance, nearby mechanic radar assignment, live chat/call, transparent rate card. | 06-Sep-2025 | 18-Sep-2025 | **Completed (100%)** | Emergency location dispatch with GPS coordinates. |
| **Traffic Challan System** | Real-time vehicle challan search, court violation breakdown, 1-tap fine settlement, instant receipt download. | 19-Sep-2025 | 30-Sep-2025 | **Completed (100%)** | PDF / E-Receipt generation for legal compliance. |
| **Vehicle Insurance Hub** | Comprehensive policy plan comparison (Comprehensive, Zero Dep, Third Party), add-ons, instant policy purchase. | 01-Oct-2025 | 15-Oct-2025 | **Completed (100%)** | Integrated customer details validation and policy document viewer. |
| **OBPARK Store & Accessories**| Full e-commerce catalogue, category filters, product details, dynamic image galleries, real backend sync. | 16-Oct-2025 | 05-Nov-2025 | **Completed (100%)** | Connected to `GET /products` and `GET /products/featured`. |
| **Cart & Coupon Engine** | Persistent cart state with Riverpod, quantity controls, dynamic coupon engine (`FREEDELIVERY`, `SAVE100`). | 06-Nov-2025 | 18-Nov-2025 | **Completed (100%)** | Synchronized with backend `POST /cart/items` and `DELETE /cart/items`. |
| **Map Delivery Address Picker**| Interactive Google Map pin dropper, reverse-geocoding, multi-address CRUD (`POST /billing`, `PATCH /billing`). | 19-Nov-2025 | 02-Dec-2025 | **Completed (100%)** | Bottom-sheet selector with `SafeArea` protection against Android navigation bars. |
| **Razorpay Payment Gateway** | Official `razorpay_flutter` SDK integration, dynamic key/order consumption from backend, live UPI & cards. | 03-Dec-2025 | 15-Dec-2025 | **Completed (100%)** | Verified on live Android devices with UPI (GPay, PhonePe, Paytm, CRED). |
| **E-Receipt & Success Flow** | Clean 2-line order ID badge, 1-tap clipboard copy, barcode/QR visual receipt, save to photo gallery. | 16-Dec-2025 | 22-Dec-2025 | **Completed (100%)** | Matches Obrive enterprise brand aesthetics. |
| **Profile, Wallet & Vehicles**| Personal details editor, avatar cropping (`ucrop`), wallet top-ups, transaction ledger, vehicle garage manager. | 23-Dec-2025 | 10-Jan-2026 | **Completed (100%)** | Complete JWT security and user state persistence. |
| **CI/CD & Release Builds** | Release keystore setup, ProGuard R8 optimizations, Android 11+ Package Visibility, iOS 15.0 Podfile. | 11-Jan-2026 | 01-Sep-2026 | **Completed (100%)** | Built and verified Release APK `0.1.19+25` (115MB) with 0 errors. |

---

## 3. Complete Technical Handover

### 3.1 Repository & Source Code Details
- **Primary Git Repository:** `git@github.com:obrive-industries/OBPARK-APP.git`
- **Web URL:** [https://github.com/obrive-industries/OBPARK-APP](https://github.com/obrive-industries/OBPARK-APP)
- **Active Branches:**
  - `master`: Main production-ready branch containing all completed code and release configs.
  - `codex/launch-readiness-android`: Dedicated Android launch configuration branch.
  - `codex/launch-readiness-ios`: Dedicated iOS launch configuration branch.
- **Latest Release Version:** `0.1.19+25`
- **Release Artifact Path (Android):** `/home/vivek/office/OBPARK-APP/build/app/outputs/flutter-apk/app-release.apk`

### 3.2 System Architecture & Folder Structure
The application follows a scalable, clean **Layered Riverpod Architecture**:

```
OBPARK-APP/
├── android/                   # Native Android Gradle configuration, Keystore, Manifests
│   ├── app/
│   │   ├── build.gradle.kts   # Gradle build script (AGP 8.11+, compileSdk 37, minSdk 21)
│   │   ├── google-services.json # Firebase Android configuration
│   │   └── src/main/AndroidManifest.xml # Permissions & Android 11+ UPI Package Queries
├── ios/                       # Native iOS Xcode workspace & CocoaPods configuration
│   ├── Podfile                # iOS Deployment target: 15.0, Flutter Pod setup
│   └── Runner/
│       ├── Info.plist         # Camera, Location, Microphones & LSApplicationQueriesSchemes
│       └── Runner.xcodeproj   # Xcode build settings & target definitions
├── lib/
│   ├── data/
│   │   ├── models/            # Strongly-typed DTOs (StoreProductDto, CartDto, PaymentDto)
│   │   ├── repositories/      # Repository Interfaces & Concrete HTTP Implementations
│   │   └── services/          # ApiClient (HTTP interceptor, JWT bearer management, token refresh)
│   ├── models/                # Core domain models (EvStationModel, BookingModel, UserModel)
│   ├── providers/             # Riverpod State Notifiers (Cart, User, Store, Billing, Auth)
│   ├── Screens/               # Feature UI Screens
│   │   ├── auth/ & login/     # Loginpage, OtpScreen, Verification
│   │   ├── bookings/          # MyBookingsScreen, BookingCard, Filter
│   │   ├── homescreen/
│   │   │   ├── book_mechanic/ # On-Demand roadside mechanic booking flow
│   │   │   ├── car_services/  # Doorstep car wash & auto detailing services
│   │   │   ├── challan/       # Traffic challan lookup, fine payment & receipts
│   │   │   ├── ev_station/    # EV station finder, live charging session, payment
│   │   │   ├── fastag/        # FASTag recharge, toll deduction & vehicle linking
│   │   │   ├── insurance/     # Vehicle insurance plan comparison & purchase
│   │   │   └── HomeScreen.dart# Main master dashboard & quick action launcher
│   │   ├── profile/           # Personal details, Wallet, Saved addresses, Vehicle manager
│   │   ├── qr/                # Full-screen QR code scanner
│   │   ├── splash/            # Animated splash & 3-step onboarding flow
│   │   └── stores/            # E-Commerce Store, Cart, Map Address Picker, Razorpay, Receipt
│   ├── widgets/               # Reusable custom UI components (CustomBackButton, Buttons, Chips)
│   └── main.dart              # Application entrypoint & ProviderScope initialization
└── pubspec.yaml               # Project dependencies, asset registrations, font definitions
```

### 3.3 Development Environment & Tooling Prerequisites
To build and run the OBPARK application on a new developer machine:
- **Flutter SDK:** Version `3.29.0` or higher (SDK constraint: `^3.9.0`)
- **Dart SDK:** Version `3.9.0` or higher
- **JDK:** OpenJDK 17 or OpenJDK 11
- **Android SDK:** Android API Level 34 / 35 (compileSdk 37)
- **Xcode (for iOS):** Xcode 15.0+ on macOS with CocoaPods 1.14+
- **Physical Device / Emulator:** Android 10+ (API 29+) or iOS 15+

### 3.4 Installation & Setup Guide
1. **Clone the repository:**
   ```bash
   git clone git@github.com:obrive-industries/OBPARK-APP.git
   cd OBPARK-APP
   ```
2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```
3. **Android Configuration:**
   - Verify that `android/app/google-services.json` is present.
   - Ensure `android/key.properties` contains valid release signing keys for production builds.
4. **iOS Configuration (macOS only):**
   ```bash
   cd ios
   pod install --repo-update
   cd ..
   ```
5. **Run the application:**
   ```bash
   flutter run
   ```

### 3.5 Build & Release Commands
- **Run Static Analysis (Zero Errors):**
  ```bash
  flutter analyze
  ```
- **Build Android Release APK:**
  ```bash
  flutter build apk --release
  ```
- **Build Google Play Android App Bundle (AAB):**
  ```bash
  flutter build appbundle --release
  ```
- **Build iOS Release Archive (macOS):**
  ```bash
  flutter build ipa --release
  ```

---

## 4. Backend API Architecture & Integrated Endpoints

The app communicates with the dedicated Node.js microservices backend hosted at:  
**Base URL:** `https://ob-park-backend.onrender.com`

### 4.1 Authentication & Profile APIs
- `POST /auth/firebase-login`: Exchanges Firebase ID token for secure backend JWT access & refresh tokens.
- `POST /auth/refresh-token`: Automatically refreshes expired JWT tokens without disrupting user sessions.
- `GET /user/profile`: Retrieves authenticated user profile, linked vehicles, and wallet balance.
- `PATCH /user/profile`: Updates user full name, email, emergency contacts, and profile photo.

### 4.2 OBPARK Store & Accessories APIs
- `GET /products`: Fetches all categorized automotive accessories with pricing, inventory, and thumbnail URLs.
- `GET /products/featured`: Retrieves top-rated featured products for the Store and Cart special offers carousels.
- `GET /products/:id`: Fetches complete product details, multi-angle gallery photos, and technical specifications.
- `GET /categories`: Lists store categories (Car Care, Electronics, Seat Covers, Lighting, Fragrances).

### 4.3 Cart & Coupon APIs
- `GET /cart`: Fetches active user shopping cart with dynamic item quantity, subtotal, and applied coupon.
- `POST /cart/items`: Adds selected product variant (ID, quantity, color, size) to user cart.
- `PATCH /cart/items/:id`: Updates quantity for an existing cart item.
- `DELETE /cart/items/:id`: Removes a specific item from the cart.
- `POST /cart/apply-coupon`: Validates discount voucher code (e.g. `FREEDELIVERY`, `SAVE100`).

### 4.4 Billing & Delivery Address APIs
- `GET /billing`: Retrieves all saved delivery addresses for the authenticated user.
- `POST /billing`: Creates a new delivery address with complete address lines, city, state, zipCode, and landmark.
- `GET /billing/:id`: Retrieves specific billing record by ID.
- `PATCH /billing/:id`: Updates address details or sets an address as default.
- `DELETE /billing/:id`: Deletes a saved address.

### 4.5 Razorpay Payment Gateway APIs
- `POST /payment/create`: Creates an official registered Razorpay order on the backend and returns:
  ```json
  {
    keyId: rzp_live_xxxxxxxxxxxxxx,
    razorpayOrderId: order_XXXXXXXXXXXXXX,
    amount: 94400,
    currency: INR
  }
  ```
- `POST /payment/verify`: Verifies the cryptographic HMAC SHA256 signature after checkout completion:
  ```json
  {
    razorpay_order_id: order_XXXXXXXXXXXXXX,
    razorpay_payment_id: pay_XXXXXXXXXXXXXX,
    razorpay_signature: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
  }
  ```

### 4.6 Smart Mobility, EV & Service APIs
- `GET /parking/nearby`: Fetches parking facilities within user GPS radius with real-time slot vacancy.
- `POST /parking/book`: Reserves parking slot with entry time, vehicle registration, and floor selection.
- `GET /ev/stations`: Fetches EV charging hubs with connector status (Available / Occupied / Fast DC).
- `POST /ev/start-session`: Initiates charging telemetry and power measurement session.
- `POST /fastag/recharge`: Credits FASTag balance and updates toll barrier auto-debit profile.
- `POST /car-wash/book`: Schedules doorstep car detailing service with address and vehicle type.
- `POST /mechanic/request`: Broadcasts emergency mechanic request with live GPS coordinates.
- `GET /challan/search?vehicleNo=...`: Searches state traffic police database for pending e-challans.

---

## 5. Live Application Demonstration Checklist

During the final exit interview, the following complete application flows are ready for live demonstration:

1. **Onboarding & Auth Demo:**
   - App launch $ightarrow$ Animated splash $ightarrow$ 3-step luxury onboarding $ightarrow$ Phone OTP login $ightarrow$ Google OAuth $ightarrow$ Apple Sign-In.
2. **Smart Parking & EV Flow Demo:**
   - Home dashboard $ightarrow$ Explore nearby parking on Google Maps $ightarrow$ Select parking slot $ightarrow$ QR scanner entry test $ightarrow$ EV station finder with filter by CCS2 / Fast Charging.
3. **FASTag & Mobility Services Demo:**
   - FASTag wallet balance check $ightarrow$ Instant recharge simulation $ightarrow$ Doorstep Car Wash service booking with package selection $ightarrow$ Roadside Mechanic radar search $ightarrow$ Vehicle Challan search & fine payment summary.
4. **E-Commerce Store & Checkout Flow Demo:**
   - Store Screen $ightarrow$ Filter by category $ightarrow$ View product image galleries $ightarrow$ Add to Cart $ightarrow$ Open Cart $ightarrow$ Apply coupon (`FREEDELIVERY`) $ightarrow$ Map reverse-geocoding address picker $ightarrow$ Save Address $ightarrow$ Launch official Razorpay Checkout $ightarrow$ Select UPI / Card / Netbanking $ightarrow$ Signature Verification $ightarrow$ Payment Success Screen $ightarrow$ View & Download E-Receipt.
5. **Profile & Garage Management Demo:**
   - Profile Screen $ightarrow$ Edit profile with photo crop $ightarrow$ Manage saved vehicles in garage $ightarrow$ View wallet transaction ledger $ightarrow$ App settings and dark emerald theme toggle.

---

## 6. Company Accounts, Access & Security Handover

All company credentials, cloud services, and access permissions utilized during development are listed below for formal revocation upon exit:

| Service / Tool | Purpose / Scope | Access Level | Handover Status |
| :--- | :--- | :--- | :--- |
| **GitHub** (`obrive-industries/OBPARK-APP`) | Source code repository and branches | Write / Contributor | All changes pushed to `master` |
| **Firebase Console** | Phone Authentication, Firestore, Crashlytics | Project Member | Project files committed (`google-services.json`) |
| **Google Cloud Console** | Google Maps API, Geocoding SDK, Places API | API Key Consumer | Restrict keys & rotate if necessary |
| **Razorpay Dashboard** | Payment Gateway, Webhooks, Live Keys | Integration Consumer | Consumed dynamically from backend |
| **Render Cloud Platform** | Backend API hosting & Database management | Backend API Consumer | `https://ob-park-backend.onrender.com` |
| **Google Play Console** | Android App deployment & Closed Testing | Release Engineer | AAB release build ready |
| **Apple App Store Connect** | iOS TestFlight distribution & App Review | Developer Member | Xcode workspace configured |

> **Security Confirmation:** No passwords, private API keys, backend secrets, or keystore passwords are hardcoded in git. All sensitive environment configurations use `.env` and secure storage.

---

## 7. Company Property & Confidentiality Affirmation

I hereby confirm and declare that:
1. **Equipment Return:** All company-issued hardware, testing devices, and accessories have been returned in working condition.
2. **Source Code & IP Handover:** 100% of the source code, assets, icons, documentation, and architectural designs created during my internship have been committed to the official Obrive Industries repository.
3. **No Code Retention:** No proprietary source code, credentials, customer data, or internal documentation has been retained on personal devices or personal cloud storage.
4. **Confidentiality:** I will continue to uphold all non-disclosure and confidentiality obligations regarding Obrive Industries' proprietary business logic, algorithms, and intellectual property.

---

## 8. Performance, Reflections & Feedback

### 8.1 Technical Milestones Achieved
- Engineered a production-grade, multi-vertical Flutter mobile application from the ground up.
- Implemented robust architecture and state management with Riverpod, achieving 0 compile-time errors and high UI responsiveness.
- Successfully solved challenging native integration issues including Android 11+ Package Visibility for UPI payment apps, iOS APNs notification handling, and Google Maps reverse-geocoding.
- Delivered a fully compliant, App Store & Play Store ready release build with official Razorpay SDK integration.

### 8.2 Feedback for the Obrive Internship Program
- The internship provided exceptional exposure to real-world software engineering, architecture, and high-impact fintech/mobility integrations.
- The collaborative environment and guidance from the engineering team enabled rapid delivery of production-quality features.

---

## 9. Final Technical Handover Sign-Off

**Outgoing Intern:**  
- **Name:** Vivek Sharma  
- **Designation:** Mobile Application Developer Intern  
- **Signature:** *Vivek Sharma*  
- **Date:** September 1, 2026  

**Received & Accepted By (Reporting Manager / Technical Lead):**  
- **Name:** ___________________________  
- **Designation:** Technical Lead / Engineering Manager, Obrive Industries  
- **Signature:** ___________________________  
- **Date:** ___________________________  

---
*Report generated and archived for Obrive Industries Engineering Records.*
