# OBPARK Backend System Architecture & Implementation Blueprint

This document outlines the backend architectural design, API requirements, database schemas, third-party integrations, and hardware communication specifications for the **OBPARK** ecosystem. 

---

## 1. System Architecture Overview
The OBPARK backend is designed as a **Modular Monolith** using **NestJS**. This architecture provides clear boundaries between domain modules (e.g. Challans, EV Stations, E-Commerce Store) while avoiding the operational complexity of microservices in the initial phase. It can be easily broken out into microservices later if load demands it.

```mermaid
graph TD
    Client[Flutter Mobile App] -->|HTTPS / WSS| API_Gateway[Nginx / AWS ALB]
    API_Gateway --> NestJS[NestJS Application Instance]
    
    subgraph NestJS Modules
        AuthMod[Auth & Profile Module]
        EVMod[EV Charging Module]
        StoreMod[Store & Checkout Module]
        VechMod[Vehicle & Insurance Module]
        ChallanMod[Challan & PUCC Module]
    end
    
    NestJS --> AuthMod
    NestJS --> EVMod
    NestJS --> StoreMod
    NestJS --> VechMod
    NestJS --> ChallanMod
    
    EVMod -->|OCPP / WebSockets| Chargers[Physical EV Chargers]
    
    NestJS -->|Caching & Session Store| Redis[(Redis Cache)]
    NestJS -->|Primary Storage & Spatial Queries| Postgres[(PostgreSQL + PostGIS)]
    
    subgraph External integrations
        VahanAPI[Vahan / Govt Registry API]
        PayGateway[Payment Gateway - Razorpay/Stripe]
        SMS[SMS Gateway - Twilio/Msg91]
        ChallanAPI[E-Challan Data Provider]
    end
    
    VechMod --> VahanAPI
    StoreMod --> PayGateway
    AuthMod --> SMS
    ChallanMod --> ChallanAPI
```

---

## 2. Technology Stack Selection & Justification

| Layer | Technology | Justification |
| :--- | :--- | :--- |
| **Language & Runtime** | **Node.js with TypeScript** | Shares type declarations easily with the Flutter frontend. Strong, modern async performance. |
| **Core Framework** | **NestJS** | Provides a structured, opinionated architecture out-of-the-box (Module, Controller, Service pattern). Built-in WebSocket and microservice support. |
| **Primary Database** | **PostgreSQL (v15+)** | Relational model is perfect for orders, vehicles, and billing details. Highly ACID compliant. |
| **Database Extension** | **PostGIS** | Standard for geospatial queries (e.g., finding EV chargers or stores within a specific radius of a user's current GPS location). |
| **Cache & Real-time Store**| **Redis** | Fast read/write cache for expensive third-party vehicle details. Manages WebSocket user connection pools and charging metrics. |
| **Real-time Engine** | **WebSockets (Socket.IO)** | Delivers active charging statuses (SoC %) and live vehicle pick-up locations directly to the app. |
| **IoT Protocol** | **OCPP 1.6J / 2.0.1** | The international communication standard for managing and initiating chargers from the cloud. |
| **File Storage** | **AWS S3 / Cloudflare R2** | Scalable object storage for uploaded vehicle RC cards, driving licenses, and insurance policies. |
| **Hosting & Container** | **Docker + AWS ECS / EKS** | Simplifies environment configurations, scaling, and CI/CD pipelines. |

---

## 3. Database Schema Blueprint (PostgreSQL + PostGIS)

Below is the database structure required to support all application modules.

```sql
-- Enable PostGIS extension for geo-spatial queries
CREATE EXTENSION IF NOT EXISTS postgis;

-- 1. Users Table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone_number VARCHAR(15) UNIQUE NOT NULL,
    full_name VARCHAR(100),
    email VARCHAR(255) UNIQUE,
    avatar_url TEXT,
    is_premium BOOLEAN DEFAULT FALSE,
    premium_expiry TIMESTAMP,
    reward_points INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Vehicles Table
CREATE TABLE vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    vehicle_number VARCHAR(15) UNIQUE NOT NULL, -- e.g. DL3CC10XX
    owner_name VARCHAR(150),
    make VARCHAR(50),
    model VARCHAR(50),
    fuel_type VARCHAR(20), -- PETROL, DIESEL, EV, CNG
    chassis_number VARCHAR(50),
    engine_number VARCHAR(50),
    registration_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. EV Stations Table
CREATE TABLE ev_stations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(150) NOT NULL,
    address TEXT NOT NULL,
    geo_location GEOGRAPHY(Point, 4326) NOT NULL, -- Spatial index
    rating NUMERIC(2, 1) DEFAULT 4.0,
    station_type VARCHAR(50), -- MALL, CORPORATE, HOSPITAL, PUBLIC
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_ev_stations_location ON ev_stations USING GIST(geo_location);

-- 4. Chargers / Outlets Table
CREATE TABLE chargers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_id UUID REFERENCES ev_stations(id) ON DELETE CASCADE,
    charger_serial_no VARCHAR(100) UNIQUE NOT NULL, -- Scanned via QR
    connector_type VARCHAR(20) NOT NULL, -- CCS2, TYPE2, CHADEMO
    charging_speed VARCHAR(20) NOT NULL, -- AC_22KW, DC_FAST_50KW, ULTRA_FAST_100KW
    price_per_kwh NUMERIC(6, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'AVAILABLE', -- AVAILABLE, CHARGING, FAULTED, RESERVED
    current_transaction_id VARCHAR(100)
);

-- 5. Bookings / Charging Sessions Table
CREATE TABLE charging_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    charger_id UUID REFERENCES chargers(id),
    vehicle_id UUID REFERENCES vehicles(id),
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    energy_consumed_kwh NUMERIC(6, 2) DEFAULT 0.0,
    amount_paid NUMERIC(8, 2) DEFAULT 0.0,
    status VARCHAR(20) DEFAULT 'PENDING' -- PENDING, CHARGING, COMPLETED, FAILED
);

-- 6. E-Commerce Stores & Products
CREATE TABLE stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    address TEXT NOT NULL,
    geo_location GEOGRAPHY(Point, 4326) NOT NULL
);
CREATE INDEX idx_stores_location ON stores USING GIST(geo_location);

CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id UUID REFERENCES stores(id) ON DELETE CASCADE,
    name VARCHAR(150) NOT NULL,
    brand VARCHAR(100),
    original_price NUMERIC(8, 2) NOT NULL,
    current_price NUMERIC(8, 2) NOT NULL,
    image_url TEXT,
    stock_quantity INT DEFAULT 0
);
```

---

## 4. Backend API Endpoints & Websocket Specification

### 4.1. Authentication Module
* **`POST /api/v1/auth/send-otp`**
  * *Request Body*: `{ "phone": "+919999999999" }`
  * *Response*: `{ "success": true, "message": "OTP sent successfully" }`
* **`POST /api/v1/auth/verify-otp`**
  * *Request Body*: `{ "phone": "+919999999999", "otp": "123456" }`
  * *Response*: `{ "token": "JWT_HEADER_TOKEN", "user": { "id": "uuid", "name": "..." } }`

### 4.2. Vehicles & Utility Services Module
* **`GET /api/v1/vehicles`**
  * *Response*: Returns array of user's registered vehicles.
* **`POST /api/v1/vehicles`**
  * *Request Body*: `{ "vehicleNumber": "DL3CC10XX" }`
  * *Behavior*: Requests registration data from Government Vahan API, validates it, and inserts it into the `vehicles` table linked to the user's account.
* **`GET /api/v1/utility/challans?vehicleNo=DL3CC10XX`**
  * *Response*: Returns list of pending challans retrieved via traffic API integration.
* **`GET /api/v1/utility/pucc?vehicleNo=DL3CC10XX`**
  * *Response*: `{ "isValid": true, "expiryDate": "2026-09-08", "certificateUrl": "..." }`

### 4.3. EV Charging Finder (Geospatial)
* **`GET /api/v1/ev/stations`**
  * *Query Parameters*: `latitude=19.1154&longitude=72.8727&radius_meters=5000&connector=CCS2`
  * *Database Query (PostGIS)*:
    ```sql
    SELECT id, name, address, rating, 
           ST_Distance(geo_location, ST_MakePoint(longitude, latitude)::geography) AS distance_meters
    FROM ev_stations
    WHERE ST_DWithin(geo_location, ST_MakePoint(longitude, latitude)::geography, radius_meters)
    ORDER BY distance_meters ASC;
    ```
  * *Response*: List of nearby EV stations sorted by distance.

### 4.4. E-Commerce Module
* **`GET /api/v1/stores/nearby?latitude=...&longitude=...`**
  * *Response*: List of nearby spare part stores.
* **`POST /api/v1/orders/checkout`**
  * *Request Body*:
    ```json
    {
      "storeId": "uuid",
      "items": [{ "productId": "uuid", "quantity": 1 }],
      "deliveryAddress": "123 Park Street, Mumbai",
      "paymentMethod": "UPI"
    }
    ```
  * *Response*: `{ "orderId": "uuid", "gatewayPayload": { "razorpayOrderId": "..." } }`

### 4.5. Real-Time Tracking Websocket Events (Socket.io Namespace: `/tracking`)
* **Client Emits**:
  * `joinSession`: `{ "bookingId": "uuid" }`
* **Server Emits**:
  * `locationUpdate`: `{ "lat": 19.123, "lng": 72.891, "bearing": 180.0, "status": "ARRIVING" }` (e.g. for mechanics or towing service agent tracking).
  * `chargingProgress`: `{ "soc": 82, "kwhDelivered": 14.5, "currentPowerKw": 45.2, "costElapsed": 210.0 }` (For real-time charging status).

---

## 5. Third-Party API Directory: Comprehensive Vendor Comparison & Cost Analysis

The following directory breaks down every external API integration needed to operationalize the screens. It provides direct vendor comparisons, price estimations (INR / USD), free tier structures, registration portals, and architectural recommendations.

### 5.1. Authentication (OTP SMS Gateway)
* **Screen Reference**: `login/Loginpage.dart`, `OtpScreen.dart`
* **Purpose**: Verifies user identity via mobile OTP code.

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Firebase Phone Auth** | **10,000 SMS/month** (US/Canada/India; varies slightly by country) | ~₹0.50 - ₹1.50 ($0.006 - $0.018 USD) per verification after free tier limit. | Generous free tier; SDK handles token exchanges and UI flows easily. | Can have delivery latency spikes in certain regional networks. | [Firebase Console](https://console.firebase.google.com/) |
| **Twilio** | No free tier ($15.00 trial credit only) | ~$0.0075 per SMS (US); ~₹1.20 - ₹2.50 ($0.014 - $0.030 USD) in India (carrier regulations apply). | Best-in-class global API delivery rates, reliability, and security documentation. | Extremely costly for Indian SMS templates due to carrier pricing regulations. | [Twilio Portal](https://www.twilio.com/) |
| **Msg91** | 250 free SMS upon signup | ~₹0.12 - ₹0.18 ($0.0014 - $0.0022 USD) per SMS. | Highly cost-efficient for Indian market. Supports DLT registry and WhatsApp channels. | UI/Console is less developer-friendly compared to Firebase/Twilio. | [Msg91 Site](https://msg91.com/) |

* **Recommendation**: Use **Firebase Phone Auth** for the initial MVP stage due to the 10,000 monthly free tier. Migrate to **Msg91** if targeting India exclusively at scale to keep verification costs low.

---

### 5.2. Vehicle Registration Lookup (Vahan Database)
* **Screen Reference**: `profile/AddVehicleScreen.dart`, `homescreen/vehicle_details/VehicleDetailsScreen.dart`
* **Purpose**: Fetches vehicle registry details (Owner name, chassis number, vehicle class, registration dates).

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Surepass** | No free tier (Sandbox key with 50 test calls) | ~₹1.20 - ₹2.00 ($0.014 - $0.024 USD) per successful request. | Highly stable; directly queries Ministry of Road Transport sources. | Requires business verification and PAN/GST card setup. | [Surepass.io Portal](https://surepass.io/) |
| **Signzy** | No free tier (Custom trial request) | ~₹1.50 - ₹2.50 ($0.018 - $0.030 USD) per search. | Excellent enterprise-ready SLAs, encryption, and custom workflow dashboard. | High entry cost; requires monthly volume commits. | [Signzy Dashboard](https://signzy.com/) |
| **Zoop.one** | No free tier | ~₹1.10 - ₹2.00 ($0.013 - $0.024 USD) per call. | Fast response time and modular endpoints (fetch raw registry vs clean mapping). | Support can be slow for small developers. | [Zoop.one Developer](https://zoop.one/) |

* **Recommendation**: **Surepass** offers the easiest signup process for developers and does not force you to commit to massive monthly lookup volumes.

---

### 5.3. E-Challan Check API
* **Screen Reference**: `homescreen/challan/ChallanScreen.dart`, `ChallanDetailScreen.dart`
* **Purpose**: Checks traffic violations and fine amounts associated with a vehicle number.

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Surepass Challan API** | Sandbox credits only | ~₹3.00 - ₹5.00 ($0.036 - $0.060 USD) per search. | Direct updates from central and state police traffic server portals. | Can have higher request timeouts if state traffic servers go offline. | [Surepass.io Challan](https://surepass.io/) |
| **Signzy Challan API** | Sandbox credits only | ~₹4.50 - ₹6.00 ($0.054 - $0.072 USD) per search. | Comprehensive state coverage and unified payment webhook callback handling. | Costly per query compared to Surepass. | [Signzy Dashboard](https://signzy.com/) |

* **Recommendation**: Use **Surepass** and implement caching. Because traffic databases are prone to timeout errors, cache results for 12–24 hours in **Redis** to avoid running paid searches on every screen reload.

---

### 5.4. FASTag Balance, Validation & Toll calculation
* **Screen Reference**: `homescreen/fastag/FastagScreen.dart`, `FastagPaymentGatewayScreen.dart`
* **Purpose**: Check linked card balance, charge wallet balance, and calculate highway tolls.

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Setu (setu.co)** | Sandbox credits | ~₹1.50 ($0.018 USD) per balance fetch; 1.0% - 1.5% commission on wallet recharges. | Offers direct NPCI bank connection gateway for FASTag recharges. | Requires regulatory business audits for live keys. | [Setu.co Platform](https://setu.co/) |
| **TollGuru API** | **500 queries/month free** | ~$0.01 - $0.03 per route toll query after free tier. | Best global toll calculator; returns toll pricing for cars vs multi-axle trucks. | Focused on routing metrics; does not support card balance checking. | [TollGuru Portal](https://tollguru.com/toll-api) |

* **Recommendation**: Integrate **Setu** to handle FASTag balance checks and wallet payment recharges. Use **TollGuru**'s free tier to power your Toll Cost Calculator.

---

### 5.5. Vehicle Insurance Quotes
* **Screen Reference**: `homescreen/insurance/InsuranceScreen.dart`, `PlanSelectionScreen.dart`
* **Purpose**: Allows users to check, compare, and purchase third-party insurance policies.

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **PolicyBazaar / POSP Partner** | **Free Setup** (Commission Share model) | **Free**. The insurer pays you 5% - 15% commission per policy sold. | Great value-add feature that generates revenue rather than costing money. | Complex integration involving offline contract signatures. | Direct partner request via business business portals. |
| **Coverfox API / Digit** | **Free Setup** (Revenue split) | **Free**. Commission-based payouts. | Simplified REST developer endpoints for fetching third-party insurance quotes. | Requires strict regulatory certification (IRDAI licensing in India). | Direct request on [Digit Insurance Partners](https://www.godigit.com/) |

* **Recommendation**: For initial launches, mock the quotes or integrate a referral webview partner, then gradually build a custom POSP partner integration to collect commission revenue.

---

### 5.6. PUCC (Pollution Certificate Status)
* **Screen Reference**: `homescreen/pucc/PuccScreen.dart`, `PuccDetailScreen.dart`
* **Purpose**: Retrieves pollution certificate validity dates.

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Surepass / Zoop.one** | None | Combined under the Vahan lookup pricing (~₹1.20 - ₹2.00). | Instantly returns fitness expiry, road tax validity, and PUCC expiry in one payload. | No standalone PUCC query exists; must request the vehicle record package. | [Surepass.io](https://surepass.io/) |

---

### 5.7. Maps, Autocomplete & Navigation Routing
* **Screen Reference**: `navigation/NavigationScreen.dart`, `stores/StoreLocatorScreen.dart`, `homescreen/ev_station/EvStationFinderScreen.dart`
* **Purpose**: Displays interactive maps, search locations, and calculates routes.

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Google Maps Platform** | **$200 monthly free credits** | Javascript/Flutter Map loads: **$7.00 per 1k loads**. Search Autocomplete: **$2.83 - $17.00 per 1k calls**. | The industry standard for search accuracy and location details. | Costs can escalate rapidly under active usage. | [Google Cloud Console](https://console.cloud.google.com/) |
| **Mapbox** | **25,000 Monthly Active Users (MAUs)** free for Mobile SDK Maps. 100k free Search API queries/month. | Map SDK loads: **$4.00 per 1,000 MAUs** (after 25k). Search API: **$0.75 per 1k requests** (after 100k). | Highly customizable maps and search endpoints with generous free tiers. | POI (Points of Interest) database is slightly less detailed than Google Maps. | [Mapbox Dashboard](https://www.mapbox.com/) |
| **OpenStreetMap (Nominatim)** | **100% Free** | **Free** (No paid limits). | Open-source; completely free hosting options. | Strictly restricts request volume; server slow response times. | [OpenStreetMap Wiki](https://nominatim.org/) |

* **Recommendation**: Use **Mapbox** for mapping, geocoding, and address autocomplete search. The 25,000 monthly active users and 100,000 search queries free tier will keep map operational costs at **$0** throughout your launch and growth phases.

---

### 5.8. Payment Processing Gateway
* **Screen Reference**: `stores/CartPaymentGatewayScreen.dart`, `homescreen/car_services/PaymentMethodScreen.dart`
* **Purpose**: Accepts customer payments (UPI, credit card, netbanking).

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Razorpay** | Free setup | **2.0% transaction fee** (0% or low fee for UPI under ₹2,000 in India). | Best payment rates and bank connection flows for India. Supports UPI intents. | Restricted to businesses within the Indian banking ecosystem. | [Razorpay Sign Up](https://razorpay.com/) |
| **Stripe** | Free setup | **2.9% + $0.30** per transaction (US/Global); ~2.0% in India. | Exceptional international card support and global multi-currency conversions. | Transaction processing fees are higher for local UPI payment methods. | [Stripe Dashboard](https://stripe.com/) |
| **Cashfree** | Free setup | **1.75% - 2.0%** per transaction. | Offers faster settlement cycles and lower base platform processing fees. | Verification and compliance approvals can take longer. | [Cashfree Portal](https://www.cashfree.com/) |

* **Recommendation**: Use **Razorpay** if the primary market is India (best UPI flow and lowest rates). Use **Stripe** if targeting global markets and card payments.

---

### 5.9. Push Notifications
* **Screen Reference**: `homescreen/notifications/NotificationScreen.dart`
* **Purpose**: Sends booking status updates, payment alerts, and reminders.

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Firebase Cloud Messaging (FCM)** | **100% Free** | **Free** (Unlimited notifications). | Integrated natively with Google Play services; lightweight and reliable. | Basic setup; lacks analytics and visual drag-and-drop composers. | [Firebase Console](https://console.firebase.google.com/) |
| **OneSignal** | **10,000 mobile push subscribers free** | Pro plan starting at $9/month. | Easy marketing campaigns setup, user segmentations, and analytics. | Unnecessary cost for system transactional notifications. | [OneSignal Site](https://onesignal.com/) |

* **Recommendation**: Use **Firebase Cloud Messaging (FCM)**. It is free and handles system-triggered notifications (like charging completions or booking updates) reliably.

---

### 5.10. EV Stations Catalog Data
* **Screen Reference**: `homescreen/ev_station/EvStationFinderScreen.dart`
* **Purpose**: Populates the map with EV charging stations.

| Vendor | Free Tier | Price Estimation (Paid) | Pros | Cons | Registration Site |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Open Charge Map API** | **100% Free** | **Free** (Attribution required). | Global database of EV charging locations crowdsourced and open. | Availability status is static; does not show real-time slot usage. | [Open Charge Map](https://openchargemap.org/site/develop/api) |
| **Self-Hosted Database** | **100% Free** | **Free** (Only costs database storage). | Allows you to store real-time status (`AVAILABLE`/`CHARGING`) and manage bookings. | Requires manual catalog building and updates. | N/A (Build inside PostgreSQL) |

* **Recommendation**: Build your own database in **PostgreSQL + PostGIS** for your core partner stations (essential for taking bookings). Supplement it by loading nearby public charging points from **Open Charge Map API** using their free developer API key.

---

## 6. OCPP IoT Charger Integration Specification

To control charging hardware dynamically (starting/stopping session upon scanning the QR code), the backend must support **OCPP 1.6J** or **2.0.1** standard.

### Message Sequence Flow
```
Mobile Client          NestJS Backend Backend (OCPP Server)        EV Charging Station
     |                         |                                          |
     |--- 1. Scan QR --------->|                                          |
     |    (charger_serial)     |                                          |
     |                         |                                          |
     |<-- 2. Confirm Auth -----|                                          |
     |                         |                                          |
     |--- 3. Tap Start ------->|                                          |
     |                         |--- 4. WebSocket: RemoteStartTransaction->|
     |                         |                                          |
     |                         |<-- 5. Accept (Status: Accepted) ---------|
     |                         |                                          |
     |                         |<-- 6. Boot/Start Charging Notification --|
     |                         |                                          |
     |<-- 7. Start Charging ---|                                          |
     |    (Session Active)     |                                          |
     |                         |<<= 8. WebSocket meter values (loop) =====|
     |                         |                                          |
     |<-- 9. Push Progress ----|                                          |
     |    (WebSockets)         |                                          |
```

### OCPP Message Example: Remote Start Command (JSON over WS)
Sent from our backend system to the charger to begin session:
```json
[
  2,
  "unique-msg-id-1234",
  "RemoteStartTransaction",
  {
    "connectorId": 1,
    "idTag": "USER_TOKEN_RFID_OR_UUID",
    "chargingProfile": {
      "chargingProfileId": 1,
      "stackLevel": 0,
      "chargingProfilePurpose": "TxProfile",
      "chargingSchedule": {
        "chargingRateUnit": "W",
        "chargingSchedulePeriod": [
          {
            "startPeriod": 0,
            "limit": 50000
          }
        ]
      }
    }
  }
]
```

---

## 7. Security & Performance Best Practices

1. **Rate Limiting (Throttle OTP & Vahan)**:
   * Implement NestJS Throttler guards. 
   * Limit `/send-otp` requests to **1 request per 2 minutes** per phone number to prevent SMS spam billing attacks.
   * Limit `/vehicles` lookups to **5 checks per day** per user account.
2. **Data Encryption**:
   * Encrypt vehicle numbers and registration details at rest if storing PII.
   * Store payment gateway integration secret keys inside AWS Secrets Manager or secure `.env` files (never hardcoded in source control).
3. **Database Performance Indexing**:
   * Utilize `GIST` indexes for spatial columns (`geo_location` in `ev_stations` and `stores`).
   * Create unique indices on `vehicle_number` and foreign keys like `user_id` to make relational joins run in milliseconds.

---

## 8. Step-by-Step Implementation Roadmap

```
Phase 1: Setup & User Authentication
 └── Configure NestJS Workspace & Docker Container
 └── Integrate Firebase SMS / SMS Gateway
 └── User Profile registration & JWT Auth implementation

Phase 2: Core Utilities Integration
 └── Integrate Vahan API & E-Challan lookup endpoints
 └── Implement caching logic in Redis
 └── Document uploads via AWS S3

Phase 3: EV Station Finder & IoT Setup
 └── Configure PostgreSQL + PostGIS location queries
 └── Build basic OCPP WebSocket listener server for charging hardware
 └── Real-time session monitoring socket connections

Phase 4: Store & Payments
 └── E-Commerce product catalog & Cart CRUD APIs
 └── Razorpay/Stripe checkout API integration
 └── Payment confirmation webhooks

Phase 5: Performance & Security Auditing
 └── Load testing WebSockets connection pools
 └── Setup throttling rate limiters
 └── Production deployment via AWS ECS
```


------------------------------------------------------------------------------
OBPARK Application: Deep Screen Analysis & Backend API Requirements
This document provides a comprehensive analysis of the OBPARK application's screens, defines the backend APIs required to support its features, categorizes necessary third-party integrations (categorized by cost and provider), evaluates the mobile technology stack, and recommends the optimal backend architecture.

1. App Context & Overview
OBPARK is a comprehensive automotive utility ecosystem. It acts as an aggregator and management tool for vehicle owners, handling:

Vehicle Registry & Verification (Vahan queries)
E-Challan lookup and payment
FASTag wallet management and recharge
Vehicle Insurance comparison and purchasing
PUCC booking, validation, and history
EV Charging Station Finder, reserving, and real-time charging session control
On-demand Car Services booking and live technician tracking
E-Commerce Store for car accessories/parts with map localization and delivery tracking
2. Deep Screen Analysis & Required Backend APIs
Below is the screen-by-screen flow mapping to the API endpoints needed on the backend server.

A. Authentication & User Management
Screens:
Loginpage.dart
OtpScreen.dart
ProfileScreen.dart
PersonalDetailScreen.dart
AddVehicleScreen.dart
Frontend Actions: User logs in with a mobile number, gets an OTP, completes verification, saves profile details, and registers vehicle license plates.
Required Backend APIs:
POST /api/v1/auth/send-otp
Request: { "phone": "string" }
Action: Triggers SMS gateway to send a 4- or 6-digit OTP.
POST /api/v1/auth/verify-otp
Request: { "phone": "string", "code": "string" }
Response: { "token": "JWT_TOKEN", "user": { "id": "uuid", "isNew": bool } }
GET /api/v1/user/profile (Protected)
Response: User profile fields, rewards balance, and registered vehicles.
PUT /api/v1/user/profile (Protected)
Request: Name, email, avatar, etc.
GET /api/v1/user/vehicles (Protected)
Response: List of registered vehicles.
POST /api/v1/user/vehicles (Protected)
Request: { "vehicleNumber": "string", "model": "string", "make": "string" }
Action: Validates vehicle number and links it to user's profile.
DELETE /api/v1/user/vehicles/:id (Protected)
B. E-Challan Screen Flow
Screens:
ChallanScreen.dart
ChallanDetailScreen.dart
ChallanPaymentScreen.dart
ChallanSuccessScreen.dart
ChallanReceiptScreen.dart
ChallanHistoryScreen.dart
Frontend Actions: User enters vehicle number -> views unpaid traffic tickets -> pays fine -> gets digital receipt -> views payment logs.
Required Backend APIs:
GET /api/v1/challan/search?vehicleNo=... (Protected)
Response: List of pending challans (Challan No, Violations, Date, Fine Amount, City/State). Queries commercial Vahan/Challan aggregation API.
POST /api/v1/challan/payment/initiate (Protected)
Request: { "challanIds": ["string"], "amount": 2000 }
Response: Payment gateway order session payload.
POST /api/v1/challan/payment/verify (Protected)
Request: { "paymentId": "string", "orderId": "string", "signature": "string" }
Action: Confirms payment and triggers secondary API to pay the government traffic department.
GET /api/v1/challan/history (Protected)
Response: List of challans paid through OBPARK.
GET /api/v1/challan/receipt/:bookingId (Protected)
Response: Returns PDF byte stream or PDF URL of paid challan receipt.
C. FASTag Screen Flow
Screens:
FastagScreen.dart
FastagPaymentGatewayScreen.dart
FastagPaymentSuccessScreen.dart
Frontend Actions: Check card balance, calculate toll costs between cities, recharge the tag, or request a brand new tag.
Required Backend APIs:
GET /api/v1/fastag/balance?vehicleNo=... (Protected)
Response: { "tagId": "string", "balance": 450.00, "status": "ACTIVE" }
POST /api/v1/fastag/recharge/initiate (Protected)
Request: { "vehicleNo": "string", "amount": 500 }
Response: Gateway payment payload.
GET /api/v1/fastag/tolls/calculate?origin=...&destination=...&vehicleType=...
Response: { "totalTolls": 4, "totalCost": 380.00, "routeDetails": [...] } (Integrates with a routing engine and toll fee database).
POST /api/v1/fastag/apply (Protected)
Request: Uploads RC copy, ID details, and shipping address.
Response: Application reference ID.
D. Vehicle Insurance
Screens:
InsuranceScreen.dart
VehicleDetailsScreen.dart
PlanSelectionScreen.dart
UploadDocumentsScreen.dart
PaymentSummaryScreen.dart
PolicyHistoryScreen.dart
Frontend Actions: User uploads documents, selects an insurance policy, pays premium, and gets the policy document.
Required Backend APIs:
GET /api/v1/insurance/quotes?vehicleNo=... (Protected)
Response: Array of quotes from insurance companies (HDFC, Acko, etc.) for Third Party vs Comprehensive coverage.
POST /api/v1/insurance/documents (Protected)
Request: Multi-part form-data (RC PDF/Images).
Response: S3 document URL.
POST /api/v1/insurance/policy/buy (Protected)
Request: { "quoteId": "string", "vehicleNo": "string", "documentUrls": [...] }
Response: Payment token and transaction metadata.
GET /api/v1/insurance/policies (Protected)
Response: List of active and expired policies.
E. PUCC (Pollution Certificate)
Screens:
PuccScreen.dart
PuccBookingScreen.dart
PuccDetailScreen.dart
PuccHistoryScreen.dart
Frontend Actions: Checks expiry date of current certificate, finds testing centers near user's GPS coordinates, books a slots, pays, and downloads certificate.
Required Backend APIs:
GET /api/v1/pucc/status?vehicleNo=... (Protected)
Response: { "status": "EXPIRED/ACTIVE", "expiryDate": "2026-06-15" }
GET /api/v1/pucc/centers?lat=...&lng=...&radius=5 (Protected)
Response: Geo-sorted physical testing centers.
POST /api/v1/pucc/booking (Protected)
Request: { "centerId": "string", "date": "string", "slot": "string", "vehicleNo": "string" }
Response: Booking confirmation.
F. EV Station Finder & Charger Control
Screens:
EvStationFinderScreen.dart
EvStationDetailsScreen.dart
EvQrScannerScreen.dart
EvStartChargingScreen.dart
EvChargingProgressScreen.dart
EvSessionSummaryScreen.dart
Frontend Actions: Locates stations on map, filters by connector type (CCS2, Type 2) or speed, books a charging slot, scans a physical QR code on the charger, initializes real-time charging, tracks battery levels live, stops charging, and pays.
Required Backend APIs:
GET /api/v1/ev/stations
Query: lat=19.1154&lng=72.8727&radius=10&connectorType=CCS2&chargingSpeed=DC
Response: List of nearby station objects.
GET /api/v1/ev/stations/:id
Response: Detail view of station, pricing, reviews, and status of individual charger units (Available, Occupied, Faulted).
POST /api/v1/ev/bookings (Protected)
POST /api/v1/ev/session/initialize (Protected)
Request: { "qrPayload": "string" }
Action: Verifies the scanned charger serial, maps it, and checks user authorization.
POST /api/v1/ev/session/start (Protected)
Request: { "sessionId": "string" }
Action: Sends an OCPP command (RemoteStartTransaction) to the hardware.
GET /api/v1/ev/session/:id/progress (Protected)
Response: Real-time power metrics, current SoC (State of Charge), energy delivered (kWh), and elapsed cost.
Alternative: Real-time updates delivered via WebSockets instead of polling.
POST /api/v1/ev/session/stop (Protected)
Action: Sends an OCPP command (RemoteStopTransaction) to stop charging.
G. Car Services
Screens:
CarServicesScreen.dart
CarServiceDetailScreen.dart
LiveTrackingScreen.dart
Frontend Actions: Browse cleaning/maintenance options, choose a workshop, pay, and track a pickup agent or mechanic's live location.
Required Backend APIs:
GET /api/v1/services/categories
GET /api/v1/services/workshops?lat=...&lng=...
POST /api/v1/services/booking (Protected)
GET /api/v1/services/booking/:id/track (Protected)
Response: { "status": "PICKED_UP", "driverLocation": { "lat": 19.11, "lng": 72.87 } } (Coordinates are pushed in real-time).
H. E-Commerce Store
Screens:
StoreScreen.dart
CartScreen.dart
CouponScreen.dart
CartAddAddressScreen.dart
CartReceiptScreen.dart
Frontend Actions: Search accessories, manage shopping cart, apply coupon code, add address, pay, and see order receipt.
Required Backend APIs:
GET /api/v1/products?category=...&query=...
GET /api/v1/coupons/validate?code=...&cartValue=... (Protected)
GET /api/v1/user/addresses (Protected)
POST /api/v1/user/addresses (Protected)
POST /api/v1/orders/checkout (Protected)
Request: { "items": [{ "id": "1", "qty": 1 }], "addressId": "...", "couponCode": "..." }
Response: Order creation metadata and payment portal initiation payload.
3. Third-Party APIs: Cost, Status, and Integration Directory
The app relies heavily on external data. Below is the categorization of what is free, what is costly, and where to acquire them.

API Category	Cost Status	Cost Details	Recommended Providers	Where to Register
Maps & Search Routing	Costly / Paid	Google Maps charges per 1,000 requests. Dynamic Maps are expensive ($7.00 per 1k loads). Mapbox is a popular, cheaper alternative.	Google Maps Platform, Mapbox	Google Cloud Console, Mapbox Dashboard
OTP SMS Gateway	Paid (Per SMS)	Typically 
0.005
t
o
0.005to0.04 per SMS (varies by carrier and region). Firebase Auth offers a free tier for mobile verification (up to 10k/month).	Twilio, Firebase Auth (Phone), Msg91	Firebase Console, Twilio Portal
Vehicle Registration Details (Vahan)	Costly / Paid	Government portals are highly restricted. Commercial aggregators charge around ₹1.00 - ₹5.00 (
0.01
−
0.01−0.06) per registration lookup.	Signzy, Surepass, Zoop.one, Vahan API	Signzy Developer Portal, Surepass Portal
Traffic E-Challan Data	Costly / Paid	Commercial APIs charge per vehicle verification. Requires partner/company registration.	Surepass E-Challan API, Signzy Challan API	Surepass Challan API
FASTag Balance & Recharge	Paid / Transaction Fee	Balance checks usually cost a subscription fee. Recharge gateways take a standard MDR fee (0.5% - 2%).	NPCI Direct Integration, Razorpay/Setu FinTech APIs	Razorpay Route, Setu.co
Vehicle Insurance Quotes	Free / Shared Commission	Aggregators offer free APIs if you integrate as a POSP (Point of Sale Person) partner, splitting commission on policies sold.	PolicyBazaar API, Coverfox API, Acko, Digit	Direct partnership request through business portals
PUCC Registry Info	Costly / Paid	Tied together with Vahan API vehicle reports.	Zoop.one, Surepass	Zoop.one Developer
Payment Gateway	Paid (Percent Fee)	No setup fee; pays 1.8% to 3.0% per transaction (Visa, UPI, Mastercard). UPI is often free or has very low MDR.	Stripe, Razorpay, Cashfree, PhonePe PG	Stripe Dashboard, Razorpay Dashboard
Push Notifications	Free	Core messaging service is completely free. Only advanced delivery analytics platforms charge.	Firebase Cloud Messaging (FCM), OneSignal	Firebase Console
EV Station Catalog	Free / Self-Built	Free if compiled locally in your DB. If using aggregators, standard API limits apply. OCPP server backend is self-hosted.	Open Charge Map API (Free/Open Source), OCPP 1.6/2.0.1 (Self-hosted SteVe)	Open Charge Map
4. Mobile Technology Stack Evaluation
Current Client Stack
The application is currently built using:

Framework: Flutter (Multi-platform, compiling to Android/iOS/Web).
State Management: flutter_riverpod (Modern, robust, compile-time safe, and highly testable).
Map & Location Services: google_maps_flutter and geolocator.
Recommendations for the Mobile Application
Network Layer: Migrate generic HTTP requests to dio. It supports custom interceptors (essential for sending JWT bearer tokens on auth screens), global error handling, and request caching.
Local Caching (Offline Database): Integrate Isar Database or Hive for local caching. Since users might scan QR codes or open maps in poor connectivity environments (such as underground parking structures), caching EV station listings and user vehicle profiles locally is highly recommended.
Map Optimizations: For map rendering, configure Map Marker Clustering (google_maps_cluster_manager) to prevent the device from crashing when loading hundreds of EV charging points or stores on the screen.
5. Recommended Backend Tech Stack
To handle real-time geospatial searches (EV stations/Stores), live tracking coordinates, payment webhooks, and IoT hardware interactions (OCPP protocols for EV Chargers), here is the recommended production tech stack:

A. Core Architecture: NestJS (TypeScript / Node.js)
Why:
NestJS provides an enterprise-ready, modular architecture. It makes it easy to structure modules cleanly (e.g., ChallanModule, EVStationModule, PaymentModule, StoreModule).
By using TypeScript, you can share type models (like JSON payloads) between your Flutter client and your backend.
Native support for WebSockets out-of-the-box (crucial for live-tracking vehicle services or charging metrics).
Alternative: Go (Golang) if performance, minimal memory footprints, and heavy raw WebSockets throughput (thousands of concurrent chargers) are your highest priority.
B. Databases
Primary Database: PostgreSQL with PostGIS
Why: Essential for geographic features. Since you have store locators, service centers, and EV station finders, you need geospatial functions like ST_DWithin and ST_Distance to efficiently calculate distances on the database layer. Standard databases (MongoDB, MySQL) are much slower for complex geometric/spatial indexing.
In-Memory Cache & Message Broker: Redis
Why:
Caching costly Vahan/Challan third-party API payloads (saving lookup fees on duplicate checks).
Storing transient, fast-changing live locations of drivers or charging state-of-charge metrics.
C. Live Communication (WebSockets & OCPP)
WebSockets (Socket.IO or WS): For pushing real-time GPS coordinates of towing services/mechanics to 
LiveTrackingScreen.dart
.
OCPP (Open Charge Point Protocol) Implementation: Use a Node.js library or a dedicated sub-service (e.g. SteVe or a custom WS server) to manage connection pools from physical charge points. The EV chargers connect via WebSockets directly to the backend to report energy metrics.
D. Infrastructure & Deployment
Containerization: Docker (ensures local development and production matches).
Hosting: AWS (Amazon Web Services):
AWS ECS (Fargate) or EKS for application runtime.
AWS RDS for PostgreSQL (Managed database).
ElastiCache for Redis.
AWS S3 for RC documents and insurance policy PDFs.