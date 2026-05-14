# Eventeny — Project Submission

## Table of Contents

1. [Requirements](#1-requirements)
2. [What Was Implemented](#2-what-was-implemented)
3. [System Architecture](#3-system-architecture)
4. [Implementation Details](#4-implementation-details)
5. [Edge Cases](#5-edge-cases)
6. [Trade-offs & Design Decisions](#6-trade-offs--design-decisions)
7. [Known Limitations](#7-known-limitations)

---

## 1. Requirements

The task was to build a cross-platform mobile application for browsing events and purchasing tickets, with the following functional requirements:

| # | Requirement |
|---|---|
| R1 | Users can register and log in with email and password |
| R2 | Authenticated sessions persist across app restarts |
| R3 | Browse a list of upcoming events |
| R4 | View event detail with available ticket types and pricing |
| R5 | Select ticket quantities with real-time inventory enforcement |
| R6 | Complete a checkout with order confirmation |
| R7 | Review full order history |
| R8 | Inventory must not oversell under concurrent purchases |
| R9 | Prices must not be trusted from the client |

Non-functional requirements: REST JSON API backend, mobile-first Flutter frontend, MySQL persistence, JWT authentication.

---

## 2. What Was Implemented

### Backend (PHP 8.2)

- **Auth**: `POST /api/v1/auth/register` and `POST /api/v1/auth/login`
  - bcrypt password hashing
  - Hand-rolled HS256 JWT (no library dependency), 24-hour expiry
  - Input validation: email format, minimum password length, duplicate email detection
- **Events**: `GET /api/v1/events`, `GET /api/v1/events/{id}`, `GET /api/v1/events/{id}/tickets`
  - Event list includes a computed `min_price` field (cheapest ticket type)
  - Event detail embeds all ticket types with live availability
- **Orders**: `POST /api/v1/orders`, `GET /api/v1/orders`, `GET /api/v1/orders/{id}`
  - Auth-gated via JWT Bearer middleware
  - Atomic purchase with `SELECT FOR UPDATE` + MySQL transaction
  - Unit prices read from the database — client-supplied prices are ignored
  - Order items joined with ticket and event names for rich history display
- **Router**: flat `[method, pattern, handler, requiresAuth]` table in `index.php`; `{id}` segments converted to regex capture groups at runtime
- **Database**: 4-table InnoDB schema (users, events, ticket_types, orders, order_items) with foreign keys and indexes; seed script with 6 events and multiple ticket types each

### Frontend (Flutter 3.x / Dart)

- **Screens**: Login, Register, Events List, Event Detail, Checkout, Order Confirmation, Order History (7 screens)
- **State**: `ChangeNotifier` + `Provider` for Auth, Events, Tickets, and Orders — each with an `idle/loading/success/error` status enum
- **Auth gate**: `_AuthGate` widget in `main.dart` watches `AuthProvider` and declaratively switches between `LoginScreen` and `EventsListScreen` without imperative `Navigator.push`
- **Secure storage**: JWT and user fields stored in `FlutterSecureStorage` (Keychain on iOS, Keystore on Android); session restored on cold start
- **Ticket selector**: per-type increment/decrement controls; `+` button disabled when quantity hits `available`; low-stock warning at ≤ 10 remaining; "Sold Out" chip when `available == 0`
- **Checkout**: running total computed client-side from DB-sourced prices; `_submitting` flag prevents double-tap
- **Network**: `ApiService` with 15 s timeout, structured `ApiException` carrying HTTP status code, `SocketException` and `TimeoutException` mapped to a user-friendly message

---

## 3. System Architecture

### High-level overview

```
┌────────────────────────────────────────────────────────────────┐
│                      Flutter Mobile App                        │
│                                                                │
│  ┌──────────┐   ┌──────────────────────────────────────────┐  │
│  │   main   │   │               Screens                    │  │
│  │  .dart   │   │  Login · Register · EventsList           │  │
│  │          │   │  EventDetail · Checkout                  │  │
│  │ _AuthGate│   │  Confirmation · OrderHistory             │  │
│  └────┬─────┘   └──────────────┬───────────────────────────┘  │
│       │  Consumer<AuthProvider> │  context.read / context.watch │
│       └──────────┬─────────────┘                              │
│                  │                                             │
│  ┌───────────────▼─────────────────────────────────────────┐  │
│  │                     Providers                           │  │
│  │  AuthProvider  EventProvider  TicketProvider            │  │
│  │  OrderProvider                                          │  │
│  └───────────────┬─────────────────────────────────────────┘  │
│                  │                                             │
│  ┌───────────────▼─────────────────────────────────────────┐  │
│  │                     Services                            │  │
│  │  AuthService   EventService   OrderService              │  │
│  │  ApiService (http + timeout + ApiException)             │  │
│  └───────────────┬─────────────────────────────────────────┘  │
│                  │  HTTPS / JSON  Bearer <JWT>                 │
└──────────────────┼─────────────────────────────────────────────┘
                   │
          ╔════════▼════════╗
          ║   PHP REST API   ║
          ║  localhost:8000  ║
          ╠══════════════════╣
          ║  index.php       ║  ← hand-rolled router
          ║  (route table)   ║
          ╠══════════════════╣
          ║  AuthMiddleware  ║  ← JWT validation
          ╠══════════════════╣
          ║   Controllers    ║
          ║  Auth · Event    ║
          ║  Order           ║
          ╠══════════════════╣
          ║    Services      ║
          ║  Auth · Event    ║
          ║  Order           ║  ← business logic
          ╠══════════════════╣
          ║  Repositories    ║
          ║  User · Event    ║
          ║  Ticket · Order  ║  ← SQL via PDO
          ╚════════╤═════════╝
                   │  PDO (prepared statements)
          ┌────────▼────────┐
          │    MySQL 8.x    │
          │                 │
          │  users          │
          │  events         │
          │  ticket_types   │
          │  orders         │
          │  order_items    │
          └─────────────────┘
```

### Database schema

```
users
  id PK · name · email UNIQUE · password_hash · created_at

events
  id PK · title · description · location · event_date · image_url
  INDEX (event_date)

ticket_types
  id PK · event_id FK → events · name · price DECIMAL
  quantity · available
  INDEX (event_id)

orders
  id PK · user_id FK → users · total_amount DECIMAL
  status ENUM(pending|paid|cancelled) · created_at
  INDEX (user_id)

order_items
  id PK · order_id FK → orders · ticket_type_id FK → ticket_types
  quantity · unit_price DECIMAL
  INDEX (order_id) · INDEX (ticket_type_id)
```

### Flutter navigation stack

```
MaterialApp
└── Navigator
    └── Route[0]: _AuthGate (home)
        │── [unauthenticated] → LoginScreen
        │       └── push → RegisterScreen
        └── [authenticated]  → EventsListScreen
                ├── push → EventDetailScreen
                │       └── push → CheckoutScreen
                │               └── pushReplacement → ConfirmationScreen
                │                       └── popUntil(isFirst) ──────────┐
                └── push → OrderHistoryScreen                            │
                                                          ◄──────────────┘
```

---

## 4. Implementation Details

### Authentication

JWT is generated entirely without a third-party PHP library. `JwtHelper::encode` builds the standard `base64url(header).base64url(payload).base64url(HMAC-SHA256)` format. `JwtHelper::decode` uses `hash_equals` for timing-safe signature comparison, then checks the `exp` claim. The secret is read from `.env` at runtime and never hard-coded.

On the Flutter side, the token is written to `FlutterSecureStorage` immediately after login or registration, and read back in `AuthProvider.initialize()` on every cold start. The app enters an `idle` splash state while this check is in flight, preventing a flash of the login screen for authenticated users.

### Race-condition-safe inventory

The order placement flow in `OrderService::createOrder`:

```
BEGIN TRANSACTION
  for each item:
    SELECT ... FROM ticket_types WHERE id = ? FOR UPDATE  ← row lock
    check available >= requested quantity
    accumulate unit price (from DB, not from client)
  INSERT INTO orders ...
  for each item:
    INSERT INTO order_items ...
    UPDATE ticket_types SET available = available - ?
COMMIT
```

`SELECT FOR UPDATE` blocks any concurrent transaction that tries to read or lock the same ticket row. If two users simultaneously attempt to purchase the last ticket, one blocks until the other commits; the second then sees `available = 0` and returns 409.

### Server-side price enforcement

The client sends only `ticket_type_id` and `quantity`. Unit prices are fetched inside the locked transaction from `ticket_types.price`. The total is computed server-side. A client that crafts a request with fake prices will always be billed at the correct database price.

### PHP router

The router in `index.php` is a flat array of `[method, pattern, handler, requiresAuth]` tuples. `{id}` placeholders are converted to `([^/]+)` regex capture groups at dispatch time. More specific patterns (e.g. `/events/{id}/tickets`) appear before less specific ones (`/events/{id}`) so the first match wins. This avoids any framework dependency while remaining readable.

### Flutter state pattern

All four providers follow the same shape:

```
enum XStatus { idle, loading, success, error }

class XProvider extends ChangeNotifier {
  XStatus _status = XStatus.idle;
  String? _errorMessage;

  Future<void> load() async {
    _status = XStatus.loading;
    notifyListeners();
    try {
      // ...
      _status = XStatus.success;
    } on ApiException catch (e) {
      _status = XStatus.error;
      _errorMessage = e.message;
    } catch (_) {
      _status = XStatus.error;
      _errorMessage = kServerError;
    }
    notifyListeners();
  }
}
```

Screens `switch` on the status enum in their `Consumer` builders. This keeps the UI code free of conditional chains and makes adding a new state trivial.

### Auth gate navigation

`_AuthGate` returns `EventsListScreen()` or `LoginScreen()` directly as its widget — neither is pushed as a route. When `AuthProvider` notifies after login or logout, the `Consumer` rebuilds in place and Flutter replaces the widget in `Route[0]` without touching the Navigator stack. This means:

- **Login** works automatically — `_AuthGate` rebuilds to `EventsListScreen`.
- **Logout** works automatically — `_AuthGate` rebuilds to `LoginScreen`.
- **Register** requires an explicit `popUntil(isFirst)` after `auth.register()` succeeds, because `RegisterScreen` is a pushed route and sits above `_AuthGate`.

---

## 5. Edge Cases

| # | Scenario | How it is handled |
|---|---|---|
| 1 | Duplicate email on register | `UserRepository` looks up by email before insert; returns 409 with "Email already in use" |
| 2 | Wrong password on login | `password_verify` fails silently; returns 401 "Invalid credentials" — no hint about which field is wrong |
| 3 | Expired JWT | `JwtHelper::decode` checks `exp` claim; `AuthMiddleware` returns 401 if null |
| 4 | Tampered JWT | `hash_equals` on the HMAC signature; any bit flip → signature mismatch → 401 |
| 5 | SQL injection in any field | All queries use PDO prepared statements with `?` placeholders; no string interpolation |
| 6 | Ticket sold out | `available <= 0` → `TicketType.isSoldOut = true` → Sold Out chip shown, controls hidden |
| 7 | Quantity exceeds available | `+` button disabled when `qty >= ticket.available`; server re-validates inside transaction |
| 8 | Empty cart checkout | Server returns 422 "Order must contain at least one item"; client also disables Proceed button when `!ticketProvider.hasSelections` |
| 9 | Concurrent last-ticket purchase | `SELECT FOR UPDATE` inside a transaction; the second concurrent buyer sees 409 with the exact inventory shortfall |
| 10 | Network timeout in checkout | `ApiService` enforces a 15 s `TimeoutException`; mapped to `ApiException(0, kNetworkError)`; checkout button re-enables, snackbar shown, no duplicate order created |
| 11 | Double-tap Confirm button | `_submitting` flag set to `true` on first tap; `onPressed` is set to `null` while submitting |
| 12 | Unauthenticated order attempt | `AuthMiddleware` validates Bearer token before the controller runs; returns 401 |
| 13 | Non-existent event or order | Repository `fetch()` returns `false` → service returns `null` → controller responds 404 |
| 14 | User accessing another user's order | `OrderService::getOrderById` compares `order.user_id` with the authenticated user id; returns null → 404 |
| 15 | Cold-start session restore failure | `AuthProvider.initialize` catches any storage exception and falls through to `unauthenticated`; stale partial keys are deleted |
| 16 | JWT stored but user fields missing | `initialize()` detects incomplete storage, calls `deleteAll()`, and goes to `unauthenticated` |
| 17 | Image load failure in event card | `Image.network` `errorBuilder` falls back to a placeholder icon; `imageUrl` empty string short-circuits to the same placeholder |
| 18 | Nav stack corruption after purchase | `ConfirmationScreen` uses `popUntil(isFirst)` (not `pushAndRemoveUntil`) so `_AuthGate` stays in the widget tree and logout continues to work |

---

## 6. Trade-offs & Design Decisions

### No PHP framework (hand-rolled router)

**Decision**: write a flat route table in `index.php` with regex matching.

**Reason**: keeps the backend dependency-free (no Composer runtime packages) — only a PSR-4 autoloader is needed. This simplifies deployment and makes the routing logic immediately readable in one file.

**Trade-off**: lacks middleware chaining, DI container, and automatic request/response objects that a framework like Laravel or Slim provides. Scaling to 50+ routes would require a more structured approach.

---

### Hand-rolled JWT (no library)

**Decision**: implement HS256 JWT encode/decode in `JwtHelper.php` (~50 lines).

**Reason**: avoids any runtime Composer dependency while remaining spec-compliant for the HS256 case. The implementation uses `hash_equals` for timing-safe comparison and validates `exp`.

**Trade-off**: does not support RS256/ES256, token revocation, or refresh tokens. A production system should use a battle-tested library (e.g. `firebase/php-jwt`) and implement refresh-token rotation.

---

### `ChangeNotifier` + `Provider` over Riverpod / Bloc

**Decision**: use the built-in `ChangeNotifier` with the `provider` package.

**Reason**: minimal boilerplate, no code generation, and sufficient for 4 providers at this scale. The `idle/loading/success/error` status pattern keeps each provider self-contained.

**Trade-off**: `ChangeNotifier` rebuilds all listeners on every `notifyListeners()` call. At larger scale (dozens of providers, deeply nested rebuilds) this can cause unnecessary renders. Riverpod or Bloc offer more granular rebuild control.

---

### Declarative auth gate vs. imperative navigation

**Decision**: `_AuthGate` returns `LoginScreen` or `EventsListScreen` directly rather than pushing named routes.

**Reason**: auth state changes (login/logout) reflect immediately without `Navigator.push`/`pop` bookkeeping. The single source of truth is `AuthProvider.status`.

**Trade-off**: any screen that lives as a pushed route on top of `_AuthGate` must explicitly `popUntil(isFirst)` on auth state change, otherwise it stays visible above the newly rendered screen. This was the cause of two bugs: `RegisterScreen` (fixed by `popUntil` after registration) and `ConfirmationScreen` (fixed by replacing `pushAndRemoveUntil` with `popUntil`).

---

### `SELECT FOR UPDATE` over application-level locking

**Decision**: use MySQL row-level locking inside a transaction for inventory decrement.

**Reason**: the database is the last line of defence against overselling. Application-level locking (e.g. a PHP mutex or Redis lock) can be bypassed if multiple server processes run concurrently, or if the lock fails silently.

**Trade-off**: `SELECT FOR UPDATE` holds the lock until commit, which can cause contention on high-throughput ticket sales (e.g. a popular event dropping). A queue-based approach (Kafka, SQS) with idempotency keys would scale better.

---

### Server-side price at purchase time vs. snapshot at listing time

**Decision**: unit prices are read from `ticket_types.price` inside the locked transaction at purchase time.

**Reason**: prevents a client-side price manipulation attack and ensures the charged price reflects any admin price changes made between listing and checkout.

**Trade-off**: if a price changes between when the user opens the checkout screen and when they confirm, the order is placed at the new price without the user being warned. A robust UX would compare the UI price to the DB price and surface a "price changed" dialog.

---

### `PDO::ATTR_EMULATE_PREPARES => false`

**Decision**: disable PDO emulated prepares so MySQL types are preserved natively.

**Reason**: avoids SQL injection via type coercion edge cases and gets correct PHP types for integer columns.

**Trade-off**: MySQL `DECIMAL` columns are returned as PHP strings (not floats), which then serialize to JSON strings. The Flutter models handle this with `double.parse(value.toString())` instead of `as num` casts.

---

### Mock payment (no real payment gateway)

**Decision**: orders are created with `status = 'paid'` immediately on submit.

**Reason**: integrating Stripe or PayPal requires API keys, webhooks, and test-mode credentials that are out of scope for a prototype submission.

**Trade-off**: there is no payment failure path, refund flow, or webhook-driven status update. Adding Stripe Checkout would require a `pending → paid` two-step with a server-side webhook to confirm payment before decrementing inventory.

---

## 7. Known Limitations

| Limitation | Suggested improvement |
|---|---|
| Mock payment | Integrate Stripe Payment Intents with a server-side webhook |
| No JWT refresh | Implement refresh-token rotation (short-lived access token + long-lived refresh token in secure storage) |
| No rate limiting on `/auth/*` | Add PHP middleware or nginx `limit_req` before deploying |
| Permissive CORS (`*`) | Restrict `Access-Control-Allow-Origin` to the production app domain |
| No push notifications | Add FCM for order status updates |
| No search / filter on events | Add full-text search with MySQL `MATCH … AGAINST` or Elasticsearch |
| Events list not reloaded after purchase | Call `EventProvider.loadEvents()` when returning from the confirmation screen so ticket availability reflects the just-completed purchase |
| Single-server database | Add read replicas and connection pooling (PgBouncer / ProxySQL) for production scale |
| No image upload | Add an admin dashboard with S3-backed image storage |
| No offline support | Add a local SQLite cache layer with background sync |
