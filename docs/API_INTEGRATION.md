# API Integration

**Backend source was not available. Nothing below is verified against the real API.** Verified = confirmed from the .NET code. Right now: nothing.

## Current wiring

| Feature | Interface | Demo implementation | Firebase-mode implementation | Real API |
|---|---|---|---|---|
| Login, register, OTP, refresh | `AuthRepository` | `MockAuthRepository` | `FirebaseAuthRepository` + Google Sign-In | `AuthApi` (contract unverified) |
| Categories, stores, products | `CatalogRepository` | `MockCatalogRepository` | `FirestoreCatalogRepository` | `ApiCatalogRepository` (stub) |
| Orders (place, list, detail, cancel) | `OrderRepository` | `LocalOrderRepository` + `MockBackend` | `LocalOrderRepository` + `LocalOrderStore` | `ApiOrderRepository` (stub) |
| Live tracking | `TrackingRepository` | `SimulatedTrackingRepository` | `SimulatedTrackingRepository` | `ApiTrackingRepository` (SignalR, stub) |
| Profile | `ProfileRepository` | `MockProfileRepository` | `FirebaseProfileRepository` | `ApiProfileRepository` (stub) |
| Cart | `CartNotifier` (local) | - | Local only | Replace with server cart (Redis) if the API has one |

The switch is `lib/app/providers.dart` (and `authRepositoryProvider` in `auth_state.dart`). Firebase is the default real backend for auth and catalog.

## Checkout and tracking are local by design

The orders/payment API is not integrated. In Firebase mode:

1. Checkout builds an `Order` from the cart snapshot.
2. It saves the order in `LocalOrderStore` (in memory, session-scoped).
3. It clears the cart and navigates to `/tracking/{id}`.
4. `SimulatedTrackingRepository` advances the order through the status timeline.

No HTTP request is made to place an order or process a payment, for any payment
method. Demo mode uses the same local repository with seeded `MockBackend` data
and keeps the confirmation screen.

## Endpoint table (candidates, all UNVERIFIED)

| Feature | Method | Endpoint | Request (guess) | Response (guess) | Auth | Role | Status | Missing contract |
|---|---|---|---|---|---|---|---|---|
| Register | POST? | /auth/register | fullName,email,password | ? | No | - | Candidate | method, fields, OTP behaviour |
| Confirm email | POST? | /auth/confirm-email | email,otp | ? | No | - | Candidate | verify |
| Resend OTP | POST? | /auth/resend-otp | email | ? | No | - | Candidate | cooldown rules |
| Login | POST? | /auth/login | email,password | accessToken,refreshToken | No | - | Candidate | unconfirmed-email response |
| Forgot / reset password | POST? | /auth/forgot-password, /auth/reset-password | email / email,otp,newPassword | ? | No | - | Candidate (no UI yet) | verify |
| Change password | POST? | /auth/change-password | - | ? | Yes | Any | Not started | verify |
| Refresh token | POST? | /auth/refresh-token | refreshToken | accessToken,refreshToken | No | - | Candidate | verify |
| Stores / categories | GET | ? | - | - | ? | Customer | **Unknown** | everything |
| Products | GET | ? | - | - | ? | Customer | **Unknown** | everything |
| Create order | POST | ? | storeId, lines[{productId,quantity}], paymentMethod, address | order | Yes | Customer | **Unknown** | validation errors, status enum, payment flow |
| Orders list / detail / cancel | GET/POST | ? | - | - | Yes | Customer | **Unknown** | allowed transitions |
| Tracking | SignalR | ? | - | status + courier location events | Yes | Customer | **Unknown** | hub URL, auth, event names, payloads |
| Profile | GET/PUT | ? | - | - | Yes | Customer | **Unknown** | everything |

The app assumes ProblemDetails-style errors (`title`, `detail`, `errors{}`) in `AppException.fromDio`. Confirm.

## Switching to the real orders/tracking API

1. Implement `ApiOrderRepository` and `ApiTrackingRepository` against the real
   contracts.
2. In `lib/app/providers.dart`, return those implementations from
   `orderRepositoryProvider` / `trackingRepositoryProvider` when the API is
   enabled.
3. In `checkout_screen.dart`, use `orderRepositoryProvider.placeOrder` for the
   API path instead of `_placeLocally`, and navigate to the confirmation or
   tracking screen as appropriate.
4. Persist orders server-side; the current `LocalOrderStore` is only a session
   placeholder.

## Rules the real API must enforce (the demo/local implementation mirrors them)

* Prices, stock and totals are computed server-side (client sends product ids + quantities only).
* Closed store / out of stock / minimum order / empty cart are rejected with clear messages.
* Order status transitions and cancellation rules belong to the server.
* A returned payment screen never counts as a successful payment.
