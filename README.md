# SwiftDrop Flutter App

Customer app for the SwiftDrop hyper-local delivery platform. Firebase is the
default backend for authentication and the store catalog:

| Mode | How to start | Network | Data |
|---|---|---|---|
| **Firebase** (default) | `flutter run -d emulator-5554` | Firebase Authentication + Cloud Firestore | Real Firebase accounts (email/password or Gmail) and Firestore catalog |
| **Demo** (no backend) | `flutter run --dart-define=USE_MOCK=true` | **None** | Local sample data |
| **Legacy .NET API** (opt-in) | `flutter run --dart-define=USE_FIREBASE_AUTH=false --dart-define-from-file=env/dev.json` | Your .NET API | Login only, so far |

> ## Verified status
> Verified with **Flutter 3.47.8 / Dart 3.13.7** on an Android 17 emulator
> (Pixel 8 Pro image). The debug APK builds and launches, Firebase initializes,
> Firestore catalog data loads, the SwiftDrop launcher icon is visible on the
> home screen, and **Continue with Gmail** opens the native Google account
> picker. In Firebase mode, checkout skips the orders/payment API, saves the
> order locally and opens delivery tracking immediately. `flutter test` passes
> all 51 tests and `flutter analyze` reports no errors (only lint hints).
> Completing Gmail sign-in requires a Google account added to the emulator.

---

## 1. Quick start (acceptance test)

```powershell
# one-time, in the project folder (PowerShell)
.\scripts\setup_windows.ps1        # pub get, format, analyze, test

# start an Android emulator from Android Studio (Device Manager), then:
flutter devices
flutter run -d emulator-5554       # Firebase mode + Gmail sign-in
# or, for a completely local demo:
flutter run -d emulator-5554 --dart-define=USE_MOCK=true
```

Firebase mode: tap **Continue with Gmail**, choose a Google account, and the
app signs in through Firebase Authentication. Email/password accounts and the
Firestore-backed catalog work on the same build. Checkout does **not** call an
orders/payment API yet: the order is stored in memory and the app goes straight
to the tracking screen.

Demo mode: **Continue as Demo User** → home → pick a store → add products → cart
→ checkout → **Place demo order** → confirmation → **Order history** → **Track
order**. No backend needed.

The setup script just automates the manual commands in section 3.

## 2. Install Flutter on Windows

1. Install **Git for Windows**: https://git-scm.com/download/win
2. Install **Android Studio**: https://developer.android.com/studio (during setup keep *Android SDK*, *Android SDK Platform-Tools* and *Android Virtual Device* checked).
3. In Android Studio: *Settings → Languages & Frameworks → Android SDK → SDK Tools* and tick **Android SDK Command-line Tools (latest)**.
4. Download the Flutter SDK (stable) from https://docs.flutter.dev/get-started/install/windows and extract it to `C:\src\flutter` (not `C:\Program Files`).
5. Add `C:\src\flutter\bin` to your **PATH** (Start → "Edit environment variables for your account" → Path → New). Open a **new** terminal.
6. Accept Android licenses: `flutter doctor --android-licenses`
7. Create an emulator: Android Studio → *Device Manager → Create device* (e.g. Pixel 7, a recent API-level system image). Enable Windows hardware acceleration if Android Studio asks.
8. Verify: `flutter doctor` (everything needed for Android should be green).

## 3. Exact commands

From the project folder:

```powershell
# One time: generate the Android platform folder (does not touch lib/)
flutter create . --project-name swiftdrop_app --platforms=android
# Check lib\main.dart still contains SwiftDropApp. If the template replaced it, restore it from the ZIP.

flutter pub get
dart format .
flutter analyze
flutter test

flutter devices                                   # confirm the emulator is listed
flutter run --dart-define=USE_MOCK=true           # demo mode
flutter run -d emulator-5554 --dart-define=USE_MOCK=true   # pick a specific device if several
```

Debug APK for a physical phone (demo mode): `flutter build apk --debug --dart-define=USE_MOCK=true` → `build\app\outputs\flutter-apk\app-debug.apk`.

## 4. Demo mode

* Enabled **only** by `--dart-define=USE_MOCK=true` (or `env/demo.json`). Default is **off**.
* **Always off in release builds**, even if the flag is passed (`dart.vm.product`), so fake data cannot ship by accident. Use a debug build for demo APKs.
* No HTTP client is created in demo mode: `authRepositoryProvider` returns `MockAuthRepository` *before* any Dio is built, and every other repository is a mock. Tokens are fake and stay in memory (`InMemoryTokenStorage`), never in the keystore.
* **Continue as Demo User** logs in with no typing. You can also log in with `demo@swiftdrop.app` / `Demo@1234`, or register a new account (demo OTP code: `123456`).
* A fresh launch always starts logged out (session is in memory), so recordings are repeatable. Logout works normally (clears tokens and cart).
* **Reset**: Profile → Settings → *Reset demo data* restores seed orders (one delivered order `SD-1000`), clears cart/accounts/profile edits, logs out, and shows onboarding again.
* Payments (Cash on Delivery, "Card (demo)", "Wallet (demo)") and courier tracking are **simulations** and labelled as such in the UI. Card/wallet collect no card details.
* Sample data: 6 stores in 5 categories (one closed store, one out-of-stock product, one low-stock product to show those states): `lib/core/mock/demo_data.dart`.

### What the mock "server" enforces
The order repository recomputes prices/totals from the catalog (the client sends only product ids and quantities) and rejects: closed store, out-of-stock, quantity above stock, below minimum order, empty cart. Cancellation is allowed only while the order is *placed*. This mirrors the rules the real backend must own.

## 5. Firebase and Gmail sign-in

The project is already connected to the **swift-a3016** Firebase project.

* `android/app/google-services.json` contains the Android app registration for
  package `com.example.swiftdrop_app`, the debug SHA-1
  `B6:9B:1F:4E:7B:3E:E3:23:5C:E1:D3:B7:F9:7D:00:4F:12:18:76:99`, and the web
  OAuth client used by Google Sign-In.
* `lib/firebase_options.dart` contains the FlutterFire options for
  Android/iOS/web.
* `FirebaseBootstrap.initialize()` runs before the first frame. In real mode
  (the default) `FirebaseAuthRepository` and `FirestoreCatalogRepository` are
  used; in demo mode Firebase is not initialized.
* **Google (Gmail) sign-in** is implemented with `google_sign_in` 7.x
  (`lib/features/auth/data/google_sign_in_service.dart`) and exchanged for a
  Firebase credential with `GoogleAuthProvider.credential`.
* Firebase Authentication has the Google provider enabled. Completing sign-in
  needs a Google account added to the emulator (Settings → Passwords & accounts
  → Add account), or a physical device with a Google account.
* Firestore collections `categories`, `stores`, and `products` are readable by
  the app (`firestore.rules`). The existing six stores load on the home screen.

Full setup and troubleshooting: [`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md).

The launcher icon source lives in `assets/branding/`:
`swiftdrop_icon.svg` (1024px source), `app_icon.png` (1024px export),
`app_icon_foreground.png` (adaptive foreground), and `swiftdrop_mark.png`
(in-app mark). Generated Android resources are in
`android/app/src/main/res/mipmap-*` plus
`mipmap-anydpi-v26/ic_launcher*.xml`.

## 6. Recording a real emulator video

Pick one:

* **Emulator built-in recorder**: emulator side toolbar → **⋮ (Extended controls) → Screen record → Start recording … Stop & Save** (WebM).
* **adb**: `.\scripts\record_demo.ps1` (saves `swiftdrop_demo.mp4`; clips are limited to 3 minutes by Android).
* **Windows**: focus the emulator window and press **Win + Alt + R** (Xbox Game Bar).

A step-by-step script for a clean 2-minute take is in `docs/DEMO_GUIDE.md`.

## 7. Architecture

```
lib/
  main.dart                    ProviderScope + SwiftDropApp
  app/
    app.dart  providers.dart   <- mock/real switch for every repository
    config/app_config.dart     <- API_BASE_URL, USE_MOCK (single source of truth)
    router/                    go_router, redirects, bottom-nav shell
    theme/                     Material 3 theme + design tokens
  core/
    api/  auth/  errors/       Dio client, refresh-token interceptor, secure storage, error mapping
    mock/                      demo_data.dart, mock_backend.dart (DEMO ONLY)
    widgets/                   shared UI (cards, states, stepper, status chip)
  features/
    auth/ onboarding/ splash/
    home/ stores/ products/ catalog/
    cart/ checkout/ orders/ tracking/ profile/
      domain/        models + repository interfaces (pure Dart)
      data/          mock/api repositories, local_order_store.dart,
                     local_order_repository.dart, simulated tracking
      presentation/  screens + Riverpod providers
```

```mermaid
flowchart LR
  UI[Screens] --> P[Riverpod providers]
  P --> I[Repository interfaces]
  I -->|USE_MOCK=true| M[Mock repositories + MockBackend]
  I -->|default| F[Firebase Auth + Firestore catalog]
  I -->|checkout / tracking| L[Local order store + simulated tracking]
  I -->|legacy| A[API repositories + Dio]
  A --> D[Dio + AuthInterceptor] --> S[(SwiftDrop .NET API)]
```

```mermaid
sequenceDiagram
  participant U as Customer
  participant App
  participant Repo as Local order store
  U->>App: Place order (Firebase mode)
  App->>Repo: Save order in memory
  App-->>U: Tracking screen (no orders/payment API call)
  U->>App: Track order
  App->>Repo: Simulated status stream
  Repo-->>App: status + courier position
```

Demo mode still uses the mock order repository, shows a confirmation screen and
validates stock/minimum-order rules before tracking.

Motion and interaction patterns (shared tokens, reveals, press feedback, route
transitions, reduced-motion handling) are documented in
[`docs/MOTION.md`](docs/MOTION.md).

## 8. Connecting the real .NET API later

1. Set the base URL in `env/dev.json` (`10.0.2.2` = host PC from the Android emulator; iOS simulator `localhost`; physical device = your PC's LAN IP, API bound to `0.0.0.0`, firewall open). Never disable TLS validation.
2. Verify the auth contract in `lib/features/auth/data/auth_api.dart` (field names are **guesses**) and `lib/core/api/auth_interceptor.dart` (refresh payload).
3. Orders/payment and tracking are intentionally local for now: `orderRepositoryProvider` returns `LocalOrderRepository` in Firebase mode, checkout saves into `LocalOrderStore`, and `trackingRepositoryProvider` uses `SimulatedTrackingRepository`. To wire the real backend, implement `ApiOrderRepository`/`ApiTrackingRepository` and switch those providers. The legacy API repositories still **fail loudly** with "not integrated yet" and never fake data.
4. Run **without** `USE_MOCK`: `flutter run --dart-define-from-file=env/dev.json`. The UI does not change.

## 9. Tests (all passing)

`flutter test` runs **51 tests**: validators, cart rules, local/mock repositories (catalog, orders, auth), tracking simulation, order-status/route models, refresh-token coordination, login/register widget tests, shared state widgets, profile photo persistence, settings persistence, and `test/widget_test.dart` (full demo journey through the real router with mock repositories). Tests use `test/helpers/test_overrides.dart` because `AppConfig` is compile-time.

These use mock data only; none of them prove real-backend integration.

## 10. Known limitations

* Firebase-mode orders are stored in memory for the app session and are lost on restart. Persist them in Firestore or the real orders API when it is available.
* Onboarding "seen" and the demo session are in memory only.
* Tracking uses a locally drawn map-like view (no map SDK/keys) and a simulated status stream. Real maps and SignalR need the backend contract.
* Only the Customer role is implemented. Courier/Store role screens need backend contracts.
* Forgot/reset-password and change-password screens are not built (repository methods exist).
* No real payment processing: Card/Wallet are demo labels, and Firebase-mode checkout saves the order locally without charging.

## 11. Troubleshooting

* `flutter` not recognized → PATH not set / terminal not restarted.
* `No devices found` → start the emulator first; `flutter devices`.
* `flutter create` replaced `lib\main.dart` → restore it from the ZIP.
* Demo button missing → you forgot `--dart-define=USE_MOCK=true`, or you are running a release build.
* `Building with plugins requires symlink support` on Windows → enable **Developer Mode** (Start → "Developer settings") and reopen the terminal. If you cannot enable it, pre-create junctions for the plugins listed in `.flutter-plugins-dependencies` under `windows\flutter\ephemeral\.plugin_symlinks` (and `linux\...` if the Linux desktop feature is enabled). This is a Windows environment requirement, not a project error.
* Gradle/SDK errors → `flutter doctor -v`, re-accept licenses.
* Analyzer complaints after upgrading Flutter (deprecations) → send me the output.
