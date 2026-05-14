# Eventeny — Event Ticket Purchasing Platform

A cross-platform mobile app for browsing events and purchasing tickets, built with **Flutter** (frontend), **PHP 8.2** (backend API), and **MySQL 8** (database).

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Tech Stack](#2-tech-stack)
3. [Architecture](#3-architecture)
4. [Prerequisites](#4-prerequisites)
5. [Backend Setup](#5-backend-setup)
6. [Frontend Setup](#6-frontend-setup)
7. [Running the App](#7-running-the-app)
8. [API Reference](#8-api-reference)
9. [Testing](#9-testing)
10. [Project Structure](#10-project-structure)
11. [Security Notes](#11-security-notes)
12. [Known Limitations & Future Work](#12-known-limitations--future-work)

---

## 1. Project Overview

Eventeny lets users:
- Browse and search upcoming events
- View per-event ticket types (VIP, Early Bird, General Admission, etc.)
- Select ticket quantities with real-time inventory enforcement
- Complete a mock checkout with order confirmation
- Review their full order history

---

## 2. Tech Stack

| Layer | Technology | Notes |
|---|---|---|
| Mobile UI | Flutter 3.x / Dart | iOS + Android from a single codebase |
| State Management | `ChangeNotifier` + `Provider` | No heavy third-party state package |
| HTTP Client | `package:http` | Standard Dart HTTP package |
| Secure Storage | `flutter_secure_storage` | JWT stored in Keychain / Keystore |
| Backend | PHP 8.2 | Hand-rolled router, no framework |
| Auth | JWT (HS256, hand-rolled) | No external PHP JWT library |
| Database | MySQL 8.x via PDO | Prepared statements throughout |

---

## 3. Architecture

```
Flutter App  ──HTTPS/JSON──►  PHP REST API  ──PDO──►  MySQL 8
   │                               │
Provider/ChangeNotifier        Controller → Service → Repository
```

The PHP backend follows a strict **Controller → Service → Repository** layering with a custom PSR-4 autoloader (no Composer runtime dependencies).

---

## 4. Prerequisites

| Tool | Minimum version | Check |
|---|---|---|
| PHP | 8.2 | `php --version` |
| MySQL | 8.0 | `mysql --version` |
| Flutter | 3.19 | `flutter --version` |
| Dart | 3.3 | bundled with Flutter |

---

## 5. Backend Setup

### 5a. Clone & configure environment

```bash
cd backend
cp .env.example .env
```

Edit `.env` and fill in your MySQL credentials and a strong JWT secret:

```
DB_HOST=localhost
DB_PORT=3306
DB_NAME=eventeny
DB_USER=root
DB_PASS=your_password_here
JWT_SECRET=generate_with___openssl_rand_-hex_32
```

Generate a secure secret:

```bash
openssl rand -hex 32
```

### 5b. Create database and run schema

```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS eventeny CHARACTER SET utf8mb4;"
mysql -u root -p eventeny < database/schema.sql
```

### 5c. Seed sample data (optional but recommended)

```bash
mysql -u root -p eventeny < database/seed.sql
```

This inserts 6 upcoming events with multiple ticket types each.

### 5d. Start the PHP development server

```bash
php -S localhost:8000 -t public
```

The API is now available at `http://localhost:8000/api/v1`.

**Verify it's running:**

```bash
curl http://localhost:8000/api/v1/events
```

You should receive a JSON array of events.

---

## 6. Frontend Setup

### 6a. Install dependencies

```bash
cd flutterapp
flutter pub get
```

### 6b. Configure the API base URL

Open [flutterapp/lib/utils/constants.dart](flutterapp/lib/utils/constants.dart) and set `kApiBaseUrl` for your target:

| Target | URL |
|---|---|
| Android emulator | `http://10.0.2.2:8000/api/v1` ✅ (default) |
| iOS simulator | `http://localhost:8000/api/v1` |
| Physical device | `http://<your-LAN-ip>:8000/api/v1` |

### 6c. Android minimum SDK (required for flutter_secure_storage)

In `flutterapp/android/app/build.gradle.kts`, ensure:

```gradle
android {
    defaultConfig {
        minSdkVersion 21   // flutter_secure_storage requires ≥ 18; 21 is recommended
    }
}
```

---

## 7. Running the App

Make sure the PHP backend is running, then:

```bash
cd flutterapp
flutter run            # picks a connected device/emulator automatically
flutter run -d chrome  # web preview (limited — secure storage uses memory)
```

### Full flow to test

1. Launch app → **Register** a new account
2. Browse events on the **Events List** screen
3. Tap an event → **Event Detail** with ticket selectors
4. Select quantities → tap **Proceed to Checkout**
5. Review the **Order Summary** → tap **Confirm Purchase**
6. See the **Order Confirmation** screen with a reference number
7. Tap the receipt icon in the top-right to view **Order History**
8. Tap logout → log in again with the same credentials

---

## 8. API Reference

All endpoints are prefixed with `/api/v1`. Authenticated endpoints require:

```
Authorization: Bearer <jwt_token>
```

All responses follow the envelope:

```json
{ "success": true, "data": { ... }, "message": "..." }
```

### Auth

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| POST | `/auth/register` | No | Register; returns user + JWT |
| POST | `/auth/login` | No | Login; returns user + JWT |

**Register / Login request body:**

```json
{ "name": "Jane Doe", "email": "jane@example.com", "password": "secret123" }
```

### Events

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| GET | `/events` | No | List all upcoming events (with `min_price`) |
| GET | `/events/{id}` | No | Single event + embedded ticket types |
| GET | `/events/{id}/tickets` | No | Ticket types only |

### Orders

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| POST | `/orders` | Yes | Place an order |
| GET | `/orders` | Yes | Order history for current user |
| GET | `/orders/{id}` | Yes | Single order detail |

**POST /orders body:**

```json
{
  "items": [
    { "ticket_type_id": 3, "quantity": 2 },
    { "ticket_type_id": 4, "quantity": 1 }
  ]
}
```

**Success response (201):**

```json
{
  "success": true,
  "data": { "order_id": 42, "total": 149.97, "status": "paid" },
  "message": "Order placed successfully"
}
```

### Error codes

| Code | Meaning |
|---|---|
| 401 | Unauthorized / invalid or expired JWT |
| 404 | Resource not found |
| 409 | Conflict (duplicate email, insufficient inventory) |
| 422 | Validation error |
| 500 | Server error |

---

## 9. Testing

### Backend — manual tests with curl

```bash
# Register
curl -X POST http://localhost:8000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@example.com","password":"password123"}'

# Login (copy the token from the response)
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'

# List events
curl http://localhost:8000/api/v1/events

# Get event with tickets
curl http://localhost:8000/api/v1/events/1

# Place order (replace TOKEN)
curl -X POST http://localhost:8000/api/v1/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer TOKEN" \
  -d '{"items":[{"ticket_type_id":1,"quantity":2}]}'

# View orders
curl http://localhost:8000/api/v1/orders \
  -H "Authorization: Bearer TOKEN"
```

### Frontend — Flutter widget test

```bash
cd flutterapp
flutter test
```

### Key edge cases covered

| # | Scenario | Expected behaviour |
|---|---|---|
| 1 | Duplicate email registration | 409 — email already in use |
| 2 | Wrong password | 401 — invalid credentials |
| 3 | Expired / tampered JWT | 401 — Unauthorized |
| 4 | SQL injection in email field | 422 — treated as invalid email |
| 5 | Non-existent event | 404 — event not found |
| 6 | Sold-out ticket type | Shown as "Sold Out", controls disabled |
| 7 | Exceed available quantity | + button disabled at `available` limit |
| 8 | Empty cart checkout | 422 — order must contain at least one item |
| 9 | Concurrent last-ticket purchase | MySQL `SELECT FOR UPDATE` prevents oversell |
| 10 | Network timeout in checkout | Error snackbar shown; no duplicate order |
| 11 | Unauthenticated order attempt | 401 — redirect to login |
| 12 | Double-tap Confirm button | Second tap ignored while submitting |

---

## 10. Project Structure

```
event-ticket-purchasing/
├── backend/
│   ├── public/
│   │   └── index.php               # Entry point & router
│   ├── src/
│   │   ├── bootstrap.php           # PSR-4 autoloader
│   │   ├── Controllers/            # HTTP layer
│   │   │   ├── AuthController.php
│   │   │   ├── EventController.php
│   │   │   └── OrderController.php
│   │   ├── Services/               # Business logic
│   │   │   ├── AuthService.php
│   │   │   ├── EventService.php
│   │   │   └── OrderService.php
│   │   ├── Repositories/           # SQL queries via PDO
│   │   │   ├── UserRepository.php
│   │   │   ├── EventRepository.php
│   │   │   ├── TicketRepository.php
│   │   │   └── OrderRepository.php
│   │   ├── Models/                 # Data classes
│   │   │   ├── Event.php
│   │   │   ├── TicketType.php
│   │   │   └── Order.php           # also contains OrderItem
│   │   ├── Middleware/
│   │   │   └── AuthMiddleware.php  # JWT validation
│   │   ├── Helpers/
│   │   │   └── JwtHelper.php       # Hand-rolled HS256 JWT
│   │   └── Database/
│   │       └── Connection.php      # PDO singleton
│   ├── database/
│   │   ├── schema.sql
│   │   └── seed.sql
│   └── .env.example
│
└── flutterapp/
    ├── android/                    # Android platform project
    ├── ios/                        # iOS platform project
    ├── lib/
    │   ├── main.dart               # App entry + MultiProvider + auth gate
    │   ├── models/                 # Immutable data classes with fromJson
    │   ├── providers/              # ChangeNotifier state (idle/loading/success/error)
    │   ├── services/               # HTTP calls via ApiService
    │   ├── screens/                # One file per screen
    │   ├── widgets/                # Reusable widgets
    │   └── utils/
    │       ├── constants.dart      # API URL, colours, keys
    │       └── validators.dart     # Form validation helpers
    ├── test/
    │   └── widget_test.dart
    └── pubspec.yaml
```

---

## 11. Security Notes

- Passwords hashed with `PASSWORD_BCRYPT` — never stored in plain text
- JWT tokens signed with HMAC-SHA256; expire after **24 hours**
- All SQL uses **PDO prepared statements** — no string interpolation
- Unit prices are **always read from the database**, never trusted from the client request body
- Concurrent purchases use **`SELECT FOR UPDATE`** inside a MySQL transaction to prevent overselling
- CORS headers are permissive for local development — restrict `Access-Control-Allow-Origin` in production
- Add rate limiting on `/auth/*` endpoints before deploying to production

---

## 12. Known Limitations & Future Work

| Limitation | Suggested improvement |
|---|---|
| Mock payment only | Integrate Stripe / PayPal SDK |
| No push notifications | Add FCM for order updates |
| No image upload | Add admin dashboard with S3 storage |
| JWT not refreshed | Implement refresh-token rotation |
| No search / filter | Add full-text search on events |
| No offline support | Add SQLite caching layer |
| No rate limiting | Add PHP middleware or nginx rules |
| Single-server DB | Add connection pooling / read replicas |
