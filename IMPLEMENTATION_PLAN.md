# Greenora — Detailed Implementation Plan

> **Status:** Draft — awaiting approval before writing any application code.
> **Application Root:** `source-code/greenora/`
> **Platform Targets:** Android (`com.greenora.greenora`) and Web (Chrome preview), with iOS/Desktop-compatible Flutter code where practical.
> **Flutter / Dart Baseline:** Flutter `3.50.3` (stable) · Dart `3.14.3` · Version `1.0.0+1`

---

## 1. Goal & Scope

**Vision:** Greenora is an **offline-first eco-living and sustainable local marketplace** Flutter application that helps environmentally conscious users:

1. Discover and shop eco-friendly products (reusables, zero-waste home goods, indoor plants, personal care, and composting essentials).
2. Locate nearby **Eco Hubs** (zero-waste refill stations, plant nurseries, recycling drop-offs, and local Greenora pickup points) on an interactive map with full list-view fallback.
3. Manage a persistent shopping bag, choose plastic-free packaging or Eco Hub pickup, complete local orders, and track personal sustainability impact (estimated CO₂ saved and plastic items avoided).
4. Personalize their experience with light/dark/system Material 3 theming, favorites, notifications, and optional local account sign-in — **without forcing login to browse**.

**Definition of Done (v1.0.0):**
- All 5 primary tabs (Home, Catalog, Eco Map, Cart, Profile) plus secondary flows (Onboarding, Auth, Product Detail, Hub Detail, Checkout, Order History, Notifications, Settings) work end-to-end offline.
- Data persists across app restarts via local storage, seeded cleanly on first launch.
- Images (bundled assets, SVG illustrations, cached remote photos with offline fallbacks, optional profile photo picker) and interactive maps (OpenStreetMap via `flutter_map` with list-view & offline fallbacks) work smoothly on Android and Chrome.
- Light and dark Material 3 themes render cleanly with zero overflow errors on phone and wide web viewports.
- `flutter analyze` reports **0 issues**, `flutter test` passes all unit, widget, and navigation tests, and release builds (`apk`, `appbundle`, `web`) succeed.

---

## 2. Existing Repository Audit (Baseline)

What is already scaffolded in `source-code/greenora/`:

- **Packages already in `pubspec.yaml`:** `material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8`, `go_router: ^18.2.1`, `flutter_riverpod: ^3.5.0`, `dio: ^5.11.1`, `shared_preferences: ^2.5.6`, `flutter_svg: ^2.6.0`, `cached_network_image: ^4.1.2`, `intl: ^0.20.3`, `flutter_lints: ^6.0.0`.
- **Import convention:** Existing UI files import `package:material_ui/material_ui.dart` (keep consistent across new UI files; verify interop with any new package added).
- **Theme foundation:** `lib/app/theme/` already defines Material 3 light & dark themes (`AppColors` forest green `#1B5E3A`, secondary sage `#6B9E5C`, accent `#D4A34A`, backgrounds `#F6F9F6` / `#0E1712`, `AppSpacing`, `AppTextStyles`, `AppTheme`).
- **Router & Constants:** `route_names.dart` already declares `home`, `onboarding`, `signIn`, `signUp`, `catalog`, `cart`, `profile`, `notifications`. `app_constants.dart` declares `onboarding_complete`, `theme_mode`, `auth_token`.
- **Core utilities:** `AppConfig`, `AppException` hierarchy, `ApiClient` (Dio), `StorageService` / `SharedPrefsStorageService`, `Validators`, `AppScaffoldShell`.
- **Empty scaffold folders:** `lib/data/{datasources,models,repositories}/` and `lib/features/{auth,cart,catalog,home,notifications,onboarding,profile}/`.
- **Assets declared in `pubspec.yaml`:** `assets/images/`, `assets/icons/`, `assets/illustrations/`, `assets/animations/` (note: `assets/fonts/` exists on disk and should only be declared if custom font files are added).
- **Lint rules (`analysis_options.yaml`):** `prefer_single_quotes`, `prefer_const_constructors`, `prefer_const_declarations`, `avoid_print`, `always_declare_return_types`, `sort_child_properties_last`, `use_super_parameters`.
- **Git remote:** `origin` → `https://github.com/saivarsh03/greenora.git` (branch `main`).
- **Android manifest:** Needs `INTERNET` permission added for release builds (remote images & map tiles), and optional location permissions if live GPS is enabled.
- **Note on `Common-Template/`:** Present as a template reference folder. Its commit-checkpoint, screenshot (`assets/screenshots/NN-short-name.png`), and verification conventions can be followed during implementation once approved.

### New Dependencies to Add (Proposed)

| Package | Purpose | Milestone | API Key Needed? |
|---|---|---|---|
| `flutter_map` | Cross-platform interactive map (Android + Web + Desktop) using OpenStreetMap tiles | M7 | No |
| `latlong2` | Lightweight latitude/longitude coordinates and distance calculations for `flutter_map` | M7 | No |
| `geolocator` *(optional)* | Read user's current position for distance-to-hub sorting with graceful fallback | M7 | No |
| `url_launcher` *(optional)* | Open selected Eco Hub coordinates in the device's external maps app | M7 | No |
| `image_picker` *(optional)* | Allow user to select a local avatar image in Profile | M9 | No |

> `mocktail` (or manual fakes — zero extra deps) may be considered as a `dev_dependency` if richer mock verification is desired in tests.

---

## 3. Target Folder Structure (`source-code/greenora/lib/`)

Building directly on the existing clean feature-first architecture:

```text
lib/
├── main.dart                          # Bootstraps SharedPreferences, ProviderScope overrides
├── app/
│   ├── app.dart                       # MaterialApp.router, themeModeProvider watch
│   ├── config/
│   │   ├── app_config.dart            # Existing env/API config
│   │   └── app_assets.dart            # Typed asset paths (images, SVGs, illustrations)
│   ├── router/
│   │   ├── app_router.dart            # GoRouter + StatefulShellRoute + redirects
│   │   └── route_names.dart           # All typed route names and paths
│   └── theme/                         # Existing AppColors, AppSpacing, AppTextStyles, AppTheme
├── core/
│   ├── constants/app_constants.dart   # Storage keys, defaults, eco impact factors, promo codes
│   ├── errors/app_exception.dart      # Existing sealed exception hierarchy
│   ├── network/api_client.dart        # Existing Dio client (future remote sync hook)
│   ├── services/
│   │   ├── storage_service.dart       # Extended interface + SharedPrefsStorageService
│   │   ├── storage_providers.dart     # Riverpod provider for initialized StorageService
│   │   └── location_service.dart      # Abstraction over Geolocator with fake/fallback support
│   ├── utils/
│   │   ├── validators.dart            # Existing + phone/name/promo validators
│   │   ├── formatters.dart            # Currency, CO2, distance, date formatting (intl)
│   │   └── geo_utils.dart             # Haversine distance calculations
│   └── widgets/
│       ├── app_scaffold_shell.dart    # Bottom NavigationBar shell (5 tabs + cart badge)
│       ├── eco_image.dart             # Unified Asset / CachedNetwork / SVG / fallback widget
│       ├── eco_state_views.dart       # Loading, empty, error, offline banner widgets
│       ├── impact_chip.dart           # Reusable CO2 / plastic-saved / eco-score pill
│       ├── product_card.dart          # Grid & list variants with Hero image & favorite toggle
│       └── rating_badge.dart          # Star rating + review count badge
├── data/
│   ├── datasources/
│   │   ├── seed_data.dart             # Curated offline products, eco hubs, tips, notifications
│   │   └── local_database.dart        # Versioned JSON-collection read/write helpers
│   ├── models/
│   │   ├── eco_category.dart          # Product categories
│   │   ├── product.dart               # Eco product + sustainability metadata
│   │   ├── cart_item.dart             # Cart line item + subtotal/impact helpers
│   │   ├── eco_order.dart             # Placed order + fulfillment details
│   │   ├── eco_hub.dart               # Map location (refill, nursery, recycling, pickup)
│   │   ├── eco_notification.dart      # Local alerts & deep-link payloads
│   │   ├── user_profile.dart          # Local/guest user profile & impact stats
│   │   ├── eco_preferences.dart       # Theme mode, onboarding, favorites, selected hub
│   │   └── daily_eco_tip.dart         # Daily green living tip
│   └── repositories/
│       ├── catalog_repository.dart    # Interface + LocalCatalogRepository
│       ├── cart_repository.dart       # Interface + LocalCartRepository
│       ├── order_repository.dart      # Interface + LocalOrderRepository
│       ├── eco_hub_repository.dart    # Interface + LocalEcoHubRepository
│       ├── notification_repository.dart # Interface + LocalNotificationRepository
│       └── user_repository.dart       # Interface + LocalUserRepository
└── features/
    ├── onboarding/
    │   ├── onboarding_screen.dart
    │   └── onboarding_controller.dart
    ├── auth/
    │   ├── sign_in_screen.dart
    │   ├── sign_up_screen.dart
    │   └── auth_controller.dart
    ├── home/
    │   ├── home_screen.dart
    │   └── home_providers.dart
    ├── catalog/
    │   ├── catalog_screen.dart
    │   ├── product_detail_screen.dart
    │   └── catalog_providers.dart
    ├── eco_map/                       # NEW feature folder for maps
    │   ├── eco_map_screen.dart
    │   ├── eco_hub_detail_screen.dart
    │   ├── eco_map_providers.dart
    │   └── widgets/
    │       ├── hub_marker_layer.dart
    │       ├── hub_preview_sheet.dart
    │       └── hub_list_view.dart
    ├── cart/
    │   ├── cart_screen.dart
    │   ├── checkout_screen.dart
    │   └── cart_providers.dart
    ├── notifications/
    │   ├── notifications_screen.dart
    │   └── notification_providers.dart
    └── profile/
        ├── profile_screen.dart
        ├── order_history_screen.dart
        ├── settings_screen.dart
        └── profile_providers.dart
```

---

## 4. Screens Inventory

| # | Screen | Route | Inside Shell? | Feature Folder | Core Purpose & Key UI | Milestone |
|---|---|---|---|---|---|---|
| 1 | Onboarding | `/onboarding` | No | `onboarding/` | 3-slide intro with SVG illustrations, progress dots, Skip/Next/Get Started, persists `onboarding_complete` | M3 |
| 2 | Sign In | `/auth/sign-in` | No | `auth/` | Optional local email/password login with validation & "Continue as Guest" action | M3 |
| 3 | Sign Up | `/auth/sign-up` | No | `auth/` | Local account creation (name, email, password, confirm) persisted offline | M3 |
| 4 | Home | `/` | Yes (Tab 1) | `home/` | Greeting, Eco Impact card (CO₂ & plastic saved), daily eco tip, category shortcuts, featured products, nearby Eco Hub map preview card, notifications bell with unread badge | M5 |
| 5 | Catalog | `/catalog` | Yes (Tab 2) | `catalog/` | Debounced search, category filter chips, sort modal (Price, Eco Score, Rating), grid/list toggle, favorites toggle | M6 |
| 6 | Product Detail | `/catalog/:productId` | No | `catalog/` | Swipeable image gallery + Hero animation, eco-score & impact breakdown, price/unit/stock, care/usage notes, favorite button, sticky Add to Cart bar | M6 |
| 7 | Eco Map | `/eco-map` | Yes (Tab 3) | `eco_map/` | Interactive OSM map with custom category pins (`refill`, `nursery`, `recycling`, `pickup`), filter chips, search, recenter button, Map/List toggle, offline tile banner, bottom preview card | M7 |
| 8 | Eco Hub Detail | `/eco-map/:hubId` | No | `eco_map/` | Hub hero image, address, hours, services chips, sustainability rating, distance, favorite toggle, "Set as Pickup Hub" button, external directions handoff | M7 |
| 9 | Cart | `/cart` | Yes (Tab 4) | `cart/` | Line items, quantity steppers, swipe-to-delete with Undo, plastic-free packaging toggle, delivery vs Eco Hub pickup selector, promo code field (`GREEN10`), totals & CO₂ summary | M8 |
| 10 | Checkout | `/cart/checkout` | No | `cart/` | Shipping/pickup summary, mock payment method selector (clearly marked local demo), Confirm Order action, order confirmation state with receipt summary | M8 |
| 11 | Profile | `/profile` | Yes (Tab 5) | `profile/` | Avatar (bundled default or picked image), guest/signed-in header, cumulative impact metrics, quick links (Favorites, Pickup Hub, Orders, Notifications, Settings), Sign In/Out | M9 |
| 12 | Order History | `/profile/orders` | No | `profile/` | List of locally stored orders with status badge, date, fulfillment method, item count, total, CO₂ saved, expandable details / Reorder action | M9 |
| 13 | Settings | `/profile/settings` | No | `profile/` | Theme selector (System / Light / Dark), default map/unit preference (km/mi), replay onboarding, reset local demo data (with confirmation dialog), app version | M9 |
| 14 | Notifications | `/notifications` | No | `notifications/` | Unread/read feed (order updates, refill reminders, eco tips), swipe-to-dismiss, mark read / mark all read, deep link to Product / Hub / Orders | M9 |

> **Wide-screen / Web Layout Rule:** On viewports > 840px (e.g., Chrome preview), constrain central content to a max width of `1100px` or adapt grid column counts dynamically (`2` columns on phone, `3–4` columns on web) and keep bottom `NavigationBar` readable (or switch cleanly to a `NavigationRail` at ≥ 900px if approved in M1/M10).

---

## 5. Navigation Architecture (`go_router`)

### Bottom Navigation Bar (5 Tabs — Material 3 `NavigationBar`)

| Index | Label | Route Path | Active Icon | Inactive Icon | Badge |
|---|---|---|---|---|---|
| 0 | Home | `/` | `Icons.eco` | `Icons.eco_outlined` | — |
| 1 | Catalog | `/catalog` | `Icons.storefront` | `Icons.storefront_outlined` | — |
| 2 | Eco Map | `/eco-map` | `Icons.map` | `Icons.map_outlined` | — |
| 3 | Cart | `/cart` | `Icons.shopping_bag` | `Icons.shopping_bag_outlined` | Live item count |
| 4 | Profile | `/profile` | `Icons.person` | `Icons.person_outlined` | Unread dot *(optional)* |

### Route Graph

```mermaid
flowchart TD
    Root["GoRouter (initial: /)"] --> Redirect{"onboarding_complete?"}
    Redirect -->|false| Onboarding["/onboarding"]
    Redirect -->|true| Shell["StatefulShellRoute.indexedStack"]

    Onboarding -->|Finish / Skip| Shell
    Onboarding -->|Sign In| SignIn["/auth/sign-in"]

    Shell --> Home["/ (Home Tab)"]
    Shell --> Catalog["/catalog (Catalog Tab)"]
    Shell --> EcoMap["/eco-map (Eco Map Tab)"]
    Shell --> Cart["/cart (Cart Tab)"]
    Shell --> Profile["/profile (Profile Tab)"]

    Catalog --> ProductDetail["/catalog/:productId"]
    EcoMap --> HubDetail["/eco-map/:hubId"]
    Cart --> Checkout["/cart/checkout"]
    Profile --> Orders["/profile/orders"]
    Profile --> Settings["/profile/settings"]
    Home --> Notifications["/notifications"]
    Profile --> Notifications
    Profile --> SignIn
    SignIn --> SignUp["/auth/sign-up"]
```

### Navigation Rules
- **`StatefulShellRoute.indexedStack`** preserves scroll position, search queries, filters, and map viewport when switching tabs.
- **Detail & form routes** use `parentNavigatorKey: rootNavigatorKey` so they push full-screen cleanly over the bottom navigation bar.
- **Typed route names & paths** live exclusively in `lib/app/router/route_names.dart` (no hardcoded path strings in widgets).
- **Query parameters supported:**
  - `/catalog?category=plants&favorites=true` (used by Home category chips and Profile Favorites shortcut).
  - `/eco-map?hubId=hub_01&filter=refill` (used by Home nearby-hub card and Product pickup preview).
- **Redirect guard:**
  - Only enforces first-run onboarding (`/onboarding` when `onboarding_complete == false`).
  - **No forced auth redirect** — guest users can browse, map-explore, favorite, and check out locally.
- **Fallback route:** `errorBuilder` shows a friendly "Page not found" view with a "Back to Home" button (never a blank screen).
- **Deep-link safety:** Missing `:productId` or `:hubId` renders an inline not-found state instead of crashing.

---

## 6. Data Models

All models are **immutable Dart `final class` types** with `const` constructors, `copyWith`, value equality (`==` / `hashCode`), and strict `toJson()` / `fromJson()` methods (no code-gen build step required, keeping builds fast and dependencies minimal).

```mermaid
erDiagram
    EcoCategory ||--o{ Product : categorizes
    Product ||--o{ CartItem : added_as
    Product ||--o{ EcoOrderItem : ordered_as
    EcoOrder ||--|{ EcoOrderItem : contains
    EcoHub ||--o{ EcoOrder : pickup_point
    UserProfile ||--o{ EcoOrder : places
    UserProfile ||--o{ EcoNotification : receives
```

### Model Definitions

1. **`EcoCategory`**
   - `id: String` (e.g., `'reusables'`, `'home'`, `'plants'`, `'care'`, `'compost'`)
   - `name: String`
   - `iconName: String` (maps to Material icon / SVG asset)
   - `description: String`

2. **`Product`**
   - `id: String`
   - `name: String`
   - `subtitle: String`
   - `description: String`
   - `categoryId: String`
   - `price: double` (store numeric USD or INR — confirm currency in Open Questions; default `USD` formatted via `intl`)
   - `unitLabel: String` (e.g., `'500 ml'`, `'Pack of 4'`, `'6-inch pot'`)
   - `imageUrls: List<String>` (supports `asset://...` or `https://...`)
   - `ecoScore: int` (`1..100`)
   - `co2SavedKg: double` (estimated CO₂ saved vs conventional alternative)
   - `plasticAvoidedCount: int` (estimated single-use plastics avoided)
   - `rating: double` (`0.0..5.0`)
   - `reviewCount: int`
   - `stockCount: int`
   - `materials: List<String>`
   - `careNotes: String`
   - `badges: List<String>` (e.g., `'Vegan'`, `'Biodegradable'`, `'Local'`)
   - `isFeatured: bool`

3. **`CartItem`**
   - `productId: String`
   - `productName: String` (snapshot for resilient offline display)
   - `thumbnailUrl: String`
   - `unitPrice: double`
   - `unitLabel: String`
   - `quantity: int` (≥ 1)
   - `co2SavedKgPerUnit: double`
   - `plasticAvoidedPerUnit: int`
   - Computed getters: `lineTotal`, `lineCo2SavedKg`, `linePlasticAvoided`.

4. **`EcoHub`** (Map Locations)
   - `id: String`
   - `name: String`
   - `type: EcoHubType` (`enum: refill, nursery, recycling, pickup`)
   - `description: String`
   - `address: String`
   - `city: String`
   - `latitude: double`
   - `longitude: double`
   - `openingHours: String`
   - `phone: String?`
   - `imageUrl: String`
   - `services: List<String>` (e.g., `'Bulk Soap'`, `'E-Waste Drop'`, `'Compost Bin'`, `'Order Pickup'`)
   - `rating: double`
   - `supportsPickup: bool`

5. **`EcoOrder` & `EcoOrderItem`**
   - `id: String` (e.g., `'GRN-1001'`)
   - `createdAt: DateTime` (ISO-8601 UTC in JSON)
   - `status: EcoOrderStatus` (`enum: confirmed, preparing, readyForPickup, delivered, cancelled`)
   - `fulfillmentType: FulfillmentType` (`enum: ecoDelivery, hubPickup`)
   - `pickupHubId: String?` / `pickupHubName: String?`
   - `deliveryAddress: String?`
   - `plasticFreePackaging: bool`
   - `promoCode: String?`
   - `subtotal: double`
   - `discount: double`
   - `deliveryFee: double`
   - `total: double`
   - `totalCo2SavedKg: double`
   - `totalPlasticAvoided: int`
   - `items: List<EcoOrderItem>`

6. **`UserProfile`**
   - `id: String`
   - `name: String`
   - `email: String?`
   - `avatarPath: String?` (bundled asset path or picked local image path)
   - `isGuest: bool`
   - `joinedAt: DateTime`
   - `defaultAddress: String?`
   - `favoriteProductIds: List<String>` *(stored either here or in `EcoPreferences` — single source of truth: `EcoPreferences`)*

7. **`EcoPreferences`**
   - `onboardingComplete: bool`
   - `themeMode: ThemeMode` (`system`, `light`, `dark`)
   - `useMetricUnits: bool` (`true` = km, `false` = mi)
   - `favoriteProductIds: Set<String>`
   - `favoriteHubIds: Set<String>`
   - `selectedPickupHubId: String?`

8. **`EcoNotification`**
   - `id: String`
   - `title: String`
   - `body: String`
   - `type: NotificationType` (`enum: order, ecoTip, hubAlert, promo`)
   - `createdAt: DateTime`
   - `isRead: bool`
   - `targetRoute: String?` (validated internal route path for deep linking)

9. **`DailyEcoTip`**
   - `id: String`
   - `title: String`
   - `body: String`
   - `estimatedImpactLabel: String`
   - `categoryId: String`

---

## 7. Local Storage & Offline-First Strategy

### Architecture

- **Primary engine (v1):** `shared_preferences` behind the existing `StorageService` interface (already installed, works identically on Android, iOS, Web `localStorage`, and Desktop without native SQLite setup headaches).
- **Bootstrap:** `main()` initializes `SharedPreferences.getInstance()` before `runApp` and passes `SharedPrefsStorageService(prefs)` via Riverpod `ProviderScope` override — guaranteeing synchronous reads on first frame and effortless in-memory fake injection in tests.
- **Repository pattern:** UI and Riverpod controllers **never** read `StorageService` directly; they talk strictly to typed repositories (`CatalogRepository`, `CartRepository`, etc.).

### Storage Service Extensions

Add to `StorageService`:
- `Future<void> setInt(String key, int value);` / `int? getInt(String key);`
- `Future<void> setStringList(String key, List<String> value);` / `List<String>? getStringList(String key);`
- `Future<void> clearAll();` (used by "Reset Demo Data" in Settings)
- Plus `LocalDatabase` helper methods: `readJsonObject(key)`, `writeJsonObject(key, map)`, `readJsonList(key)`, `writeJsonList(key, list)` with corruption recovery.

### Complete Storage Key Registry

| Key Constant | Storage Key String | Value Type | Purpose |
|---|---|---|---|
| `keySchemaVersion` | `greenora_schema_version` | `int` | Data migration version (starts at `1`) |
| `keyOnboardingComplete` | `onboarding_complete` *(existing)* | `bool` | Whether onboarding has been completed |
| `keyThemeMode` | `theme_mode` *(existing)* | `String` | `'system'`, `'light'`, or `'dark'` |
| `keyAuthToken` | `auth_token` *(existing)* | `String` | Local demo session marker (never commit real tokens) |
| `keyUseMetricUnits` | `greenora_use_metric` | `bool` | Distance unit (`km` vs `mi`) |
| `keyUserProfile` | `greenora_user_profile` | JSON Object | Active guest or local user profile |
| `keyLocalAccounts` | `greenora_local_accounts` | JSON List | Demo local accounts *(salted hash or clearly demo-only — no plaintext secret storage)* |
| `keyFavoriteProducts` | `greenora_favorite_products` | `List<String>` | Favorited product IDs |
| `keyFavoriteHubs` | `greenora_favorite_hubs` | `List<String>` | Favorited Eco Hub IDs |
| `keySelectedPickupHub` | `greenora_selected_pickup_hub` | `String` | Preferred Eco Hub ID for cart pickup |
| `keyCartItems` | `greenora_cart_items` | JSON List | Persisted shopping bag items |
| `keyCartOptions` | `greenora_cart_options` | JSON Object | Plastic-free toggle, fulfillment type, promo code |
| `keyOrders` | `greenora_orders` | JSON List | Locally completed order history |
| `keyNotifications` | `greenora_notifications` | JSON List | Local notifications & read states |
| `keyCatalogCache` | `greenora_catalog_cache` | JSON List | Optional cached catalog (falls back to `SeedData`) |

### Safety, Migration & Future Scaling
- **First-run seeding:** When keys are missing, repositories populate from `SeedData` and persist initial notifications/profile lazily.
- **Corruption resilience:** Every JSON decode wraps `FormatException` / `TypeError` into a safe fallback (logs via debug guard, resets only the corrupted key, never crashes the app).
- **Schema migrations:** On startup, compare `greenora_schema_version` against `AppConstants.currentSchemaVersion` and run sequential migrator functions (`v1 → v2`, etc.).
- **Future backend swap:** Because `ApiClient` (Dio) already exists and repositories are interface-based, remote sync can be layered in later without rewriting UI.
- **Scale trigger:** If the catalog/orders exceed ~1,000 records or require complex relational queries/full-text SQL indexing, swap `LocalDatabase` internals to `drift` (SQLite) or `sqflite` while keeping repository interfaces unchanged.
- **Security note:** If real authentication is added later, move `auth_token` out of `shared_preferences` into `flutter_secure_storage` (Android Keystore / iOS Keychain).

---

## 8. Images & Media Strategy

### Asset Directory Layout (already declared in `pubspec.yaml`)

```text
source-code/greenora/assets/
├── images/            # Raster product, Eco Hub, and hero banner images (WebP/PNG/JPG, optimized < 250 KB each)
│   ├── prod_bottle.png / .webp
│   ├── prod_tote.png / .webp
│   ├── ...
│   ├── hub_refill.png / .webp
│   ├── hub_nursery.png / .webp
│   └── avatar_default.png
├── illustrations/     # Clean SVG illustrations for onboarding & empty states
│   ├── onboarding_shop.svg
│   ├── onboarding_map.svg
│   ├── onboarding_impact.svg
│   ├── empty_cart.svg
│   ├── empty_search.svg
│   └── empty_notifications.svg
├── icons/             # Brand mark & custom map marker SVGs
│   ├── greenora_logo.svg
│   ├── marker_refill.svg
│   ├── marker_nursery.svg
│   ├── marker_recycling.svg
│   └── marker_pickup.svg
└── animations/        # Reserved for lightweight animated assets (optional)
```

### Unified `EcoImage` Widget (`lib/core/widgets/eco_image.dart`)
Single reusable widget used everywhere an image renders:
- Accepts `source: String`, `width`, `height`, `fit` (default `BoxFit.cover`), `borderRadius`, `semanticLabel`, `memCacheWidth`, and optional `fallbackAsset`.
- **Source routing:**
  1. Ends with `.svg` → `SvgPicture.asset(...)` (via `flutter_svg`).
  2. Starts with `assets/` → `Image.asset(...)` with `cacheWidth` sizing and graceful `errorBuilder`.
  3. Starts with `http://` or `https://` → `CachedNetworkImage(...)` with theme-aware shimmer/surface placeholder and offline error fallback icon/asset.
  4. Local file path (picked avatar on Android/mobile) → conditional platform helper (`Image.file` on IO, memory/blob bytes on Web).
- **Offline guarantee:** Every product and Eco Hub in `SeedData` resolves to a **local bundled asset** by default (or a remote image paired with a bundled fallback asset), so **no broken image placeholders** appear offline or in screenshot captures.
- **Performance & Accessibility:**
  - Provide `cacheWidth` / `cacheHeight` proportional to device pixel ratio to avoid oversized bitmaps in scrolling lists.
  - Wrap images in consistent `AspectRatio` widgets (`1:1` cards, `16:10` detail/hub banners) to prevent layout shift.
  - Supply descriptive `semanticLabel` on meaningful images and exclude decorative illustrations from screen readers.
  - On dark mode, apply a subtle surface scrim (`Colors.black.withValues(alpha: 0.18)`) over bright image overlays so text maintains ≥ 4.5:1 contrast.
- **Web note:** On Flutter Web, `cached_network_image` relies on browser HTTP caching and is subject to CORS headers for remote images — local bundled assets avoid CORS issues completely during Chrome testing.
- **Optional User Avatar (`image_picker`, M9):** Store chosen avatar bytes/path locally with size capping (`maxWidth: 512`, `imageQuality: 80`); on Web store base64 data URL (size-bounded) or keep ephemeral fallback with clear UX feedback.

---

## 9. Maps & Location Strategy

### Mapping Stack Choice

- **Recommended:** **`flutter_map` + `latlong2` + OpenStreetMap raster tiles** (`https://tile.openstreetmap.org/{z}/{x}/{y}.png`).
  - **Why:** Works out of the box on **Android, Web (Chrome), iOS, and Desktop** with **zero API keys**, zero billing accounts, full widget-level customization for Eco Hub pins, and easy mocking in tests.
  - **Usage policy note:** Always set a descriptive `userAgentPackageName: 'com.greenora.greenora'` and display OpenStreetMap attribution cleanly in the bottom corner (`© OpenStreetMap contributors`).
- **Alternative (if required later):** `google_maps_flutter` (requires platform-specific Google Cloud API keys and billing; listed under Open Questions).

### Eco Hub Map Features (M7)
- **Default viewport:** Centered on a curated demo metro area with 8–10 realistic Eco Hubs across 4 types (`refill`, `nursery`, `recycling`, `pickup`).
- **Custom Marker Pins:** Color- and icon-coded pins (`AppColors` palette: forest green for refill, sage for nursery, amber for pickup, teal/info for recycling), highlighted/scaled when selected.
- **Filter Chips:** `All`, `Refill`, `Nursery`, `Recycling`, `Pickup`, plus `Open for Pickup` shortcut.
- **Search bar:** Filter Eco Hubs by name, neighborhood, or service (e.g., `'compost'`, `'soap'`).
- **Interactive Preview Sheet:** Tapping a pin smoothly animates the map camera and raises a bottom preview card with hub thumbnail (`EcoImage`), type badge, distance, hours, `View Details`, and `Set as Pickup` actions.
- **Map / List Toggle:** First-class segmented toggle so users who are offline, prefer keyboard/screen-reader navigation, or want fast sorting by distance can switch to `HubListView` with full parity.
- **Location Handling (`LocationService`):**
  - Abstracted interface (`getCurrentPosition()`, `checkPermission()`).
  - Requests runtime location permission **only** when the user taps the "Near Me" / recenter GPS button (never on cold app launch).
  - If permission is denied, unavailable, or times out, falls back gracefully to the default city center and surfaces a subtle non-blocking snackbar.
  - Calculates Haversine distance (`geo_utils.dart`) in km or mi based on `EcoPreferences.useMetricUnits`.
- **Offline Tile Resilience:**
  - Detect tile load errors via `flutter_map` `errorTileCallback` and show a clean, compact **"Map tiles unavailable offline — switch to List view for full details"** banner while keeping pins, coordinates, and the List view 100% functional.
- **Directions Handoff:** On `EcoHubDetailScreen`, offer "Copy Coordinates" (always works offline) and optional "Open in Maps" via `url_launcher` (`geo:` / Google Maps URL).

### Platform Configuration Required (M7)
- **Android (`android/app/src/main/AndroidManifest.xml`):**
  - `<uses-permission android:name="android.permission.INTERNET" />`
  - *(Only if live GPS enabled)* `<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />` and `<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />`
- **Web (`web/index.html`):** No map API key required; browser geolocation requires HTTPS or `localhost`.

---

## 10. Small Commit-Ready Milestones

Each milestone is sized to be **one working, compilable, testable, commit-ready increment** (or two small commits if following a changelog workflow). At the end of every milestone:
1. Run `flutter analyze` → **0 errors / 0 lints**
2. Run `flutter test` → **all tests passing**
3. Capture one verification screenshot in `assets/screenshots/` (Chrome preview or emulator)

### Summary Table

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| **M1** | Storage bootstrap, Riverpod providers, `AppAssets`, 5-tab `StatefulShellRoute` navigation shell | `01-shell-navigation.png` | Analyze + router/shell widget test |
| **M2** | All immutable data models, JSON serialization, `SeedData`, local repositories | — *(data layer)* | Analyze + full model & repo unit tests |
| **M3** | 3-slide Onboarding + optional local Sign In / Sign Up flows & first-run redirect | `02-onboarding-auth.png` | Analyze + onboarding & auth widget tests |
| **M4** | Bundled SVG/image assets, `EcoImage`, `ProductCard`, `ImpactChip`, empty/error/offline widgets | — *(UI kit)* | Analyze + media fallback & card widget tests |
| **M5** | Home dashboard (impact stats, daily tip, categories, featured products, hub preview, bell badge) | `03-home-dashboard.png` | Analyze + Home widget tests |
| **M6** | Catalog (search, filters, sort, grid/list, favorites) + Product Detail screen | `04-catalog-and-detail.png` | Analyze + search/filter/detail tests |
| **M7** | Interactive `flutter_map` Eco Map, hub pins, filters, preview sheet, list toggle, Hub Detail | `05-eco-map.png` | Analyze + map/list/filter/geo unit & widget tests |
| **M8** | Cart (qty, swipe-undo, eco packaging, pickup hub link, promo code), Checkout & Order creation | `06-cart-checkout.png` | Analyze + pricing/promo/order flow tests |
| **M9** | Profile (avatar picker, stats), Order History, Settings (theme toggle, reset), Notifications | `07-profile-notifications-dark.png` | Analyze + persistence/theme/notifications tests |
| **M10** | Light/dark & responsive polish, accessibility audit, full test suite, release APK/AAB/Web builds | `08-final-release.png` | Analyze + full test suite + release builds |

### Detailed Milestone Breakdown

#### M1 — Foundation, Storage Bootstrap & Navigation Shell
- **Tasks:** Extend `StorageService` (`setInt`/`getInt`, `setStringList`/`getStringList`, `clearAll`). Add `storage_providers.dart`, `app_assets.dart`, and `themeModeProvider`. Update `main.dart` to initialize `SharedPreferences` before `runApp` with `ProviderScope` overrides. Extend `route_names.dart` and `app_router.dart` with `StatefulShellRoute.indexedStack` (5 tabs: Home, Catalog, Eco Map, Cart, Profile) plus placeholder screens and `errorBuilder`. Upgrade `app_scaffold_shell.dart` to Material 3 `NavigationBar` with placeholder cart badge hook.
- **Exit Criteria:** All 5 tabs switch smoothly and preserve state; dark/light themes apply cleanly; existing smoke test updated and passing.

#### M2 — Data Models, Seed Dataset & Local Repositories
- **Tasks:** Implement `local_database.dart`, `seed_data.dart` (5 categories, 12–16 eco products, 8–10 Eco Hubs, 6 daily tips, 4 starter notifications), all models under `lib/data/models/`, and repository interfaces + local implementations under `lib/data/repositories/`. Add `formatters.dart` and `geo_utils.dart`. Add schema version key & corruption-safe JSON parsing.
- **Exit Criteria:** 100% of models round-trip through `toJson`/`fromJson`; repositories pass CRUD & error-recovery unit tests using in-memory fake `StorageService`.

#### M3 — Onboarding & Local Authentication Flow
- **Tasks:** Build `onboarding_screen.dart` (3 slides, Skip/Next/Get Started, persists `onboarding_complete`), `sign_in_screen.dart`, and `sign_up_screen.dart` using `Validators`. Wire optional local auth session (with "Continue as Guest"). Add first-run redirect logic in `app_router.dart`.
- **Exit Criteria:** Cold launch redirects to Onboarding when `onboarding_complete` is `false`; finishing persists flag and routes to Home; invalid emails/short passwords display inline errors.

#### M4 — Images Pipeline & Shared UI Kit
- **Tasks:** Add curated local assets to `assets/images/`, `assets/illustrations/`, and `assets/icons/`. Build `eco_image.dart` (SVG / Asset / CachedNetwork / local file + offline fallbacks + semantics), `eco_state_views.dart`, `impact_chip.dart`, `rating_badge.dart`, and `product_card.dart` (grid & list variants).
- **Exit Criteria:** `EcoImage` gracefully renders fallback UI for missing/invalid assets and broken network URLs; cards render without overflow in light & dark modes at 360px width.

#### M5 — Home Dashboard
- **Tasks:** Implement `home_providers.dart` and `home_screen.dart` with greeting header, notification bell + unread badge, Eco Impact summary card (computed live from local orders), Daily Eco Tip card, horizontal category chips routing to `/catalog?category=...`, featured products horizontal strip, and nearby Eco Hub preview card routing to `/eco-map`.
- **Exit Criteria:** Home renders seeded data cleanly, updates live when orders/notifications change, and all CTAs navigate to exact targets.

#### M6 — Eco Catalog, Search, Filters & Product Detail
- **Tasks:** Implement `catalog_providers.dart`, `catalog_screen.dart` (debounced search via `AppConstants.searchDebounceMs`, category filter chips, favorites-only mode, sort bottom sheet, grid/list toggle), and `product_detail_screen.dart` (image carousel, Hero transition, eco-score breakdown, impact chips, materials/care notes, favorite toggle, sticky Add to Cart).
- **Exit Criteria:** Search/filter/sort combinations return accurate results; empty search shows reset action; favorites persist across restarts; Add to Cart updates badge count immediately.

#### M7 — Interactive Eco Map & Eco Hub Locator
- **Tasks:** Add `flutter_map`, `latlong2`, and optional `geolocator` + `url_launcher` to `pubspec.yaml`. Add `INTERNET` (and optional location) permissions to `AndroidManifest.xml`. Create `location_service.dart` (with fallback). Build `eco_map_providers.dart`, `eco_map_screen.dart` (OSM tile layer, custom category pins, filters, search, recenter button, offline tile error banner, Map/List toggle), `hub_marker_layer.dart`, `hub_preview_sheet.dart`, `hub_list_view.dart`, and `eco_hub_detail_screen.dart` (copy coords, optional external maps link, favorite toggle, "Set as Pickup Hub").
- **Exit Criteria:** Pins filter cleanly; tapping pin opens preview sheet; Map/List toggle has full parity; denied GPS falls back gracefully; offline tile error shows banner without crashing.

#### M8 — Cart, Eco Checkout & Order History Saving
- **Tasks:** Implement `cart_providers.dart`, `cart_screen.dart` (quantity steppers, swipe-to-remove with Undo snackbar, plastic-free packaging toggle, delivery vs Eco Hub pickup selector using the hub selected from Map, promo code `GREEN10` validation, subtotal/discount/fee/total/CO₂ summary), and `checkout_screen.dart` (address or pickup hub summary, demo payment selector, confirm order → persists `EcoOrder`, increments impact totals, clears cart, creates local confirmation notification).
- **Exit Criteria:** Pricing math (subtotal, discount, fee, total, CO₂) verified by unit tests; cart survives restart; completing checkout saves order and updates Home impact card + notification badge.

#### M9 — Profile, Order History, Settings & Notifications
- **Tasks:** Implement `profile_providers.dart`, `profile_screen.dart` (avatar with bundled default + optional `image_picker`, guest/account info, impact stats, quick links, Sign In/Out), `order_history_screen.dart` (order list, status badges, reorder action), `settings_screen.dart` (persisted System/Light/Dark theme switcher, km/mi unit toggle, replay onboarding, reset local demo data with confirmation dialog), and `notifications_screen.dart` (read/unread, mark all read, swipe dismiss, deep links).
- **Exit Criteria:** Theme switching updates app immediately and persists on restart; reset clears & re-seeds cleanly; notification deep links navigate properly.

#### M10 — Polish, Accessibility, Full Test Suite & Release Verification
- **Tasks:** Audit light/dark contrast, touch targets (≥ 48dp), text scaling (up to 1.5x), and responsive layouts (360px phone to 1280px web). Add end-to-end widget/navigation tests. Run `flutter analyze`, `flutter test --coverage`, `flutter build apk --release`, `flutter build appbundle --release`, and `flutter build web --release`. Document run/build instructions in root `README.md`.
- **Exit Criteria:** Zero analyzer warnings/errors, all tests green, release artifacts verified, ready for handoff.

---

## 11. Testing Strategy

### Test Layout (`source-code/greenora/test/`)

```text
test/
├── helpers/
│   ├── fake_storage_service.dart      # In-memory StorageService for deterministic tests
│   ├── fake_location_service.dart     # Stub GPS responses (granted / denied / error)
│   └── test_app.dart                  # Reusable ProviderScope + GoRouter + Theme harness
├── unit/
│   ├── models_serialization_test.dart # toJson/fromJson round-trips for all 9 models
│   ├── repositories_test.dart         # CRUD, favorites, corruption recovery, schema migration
│   ├── cart_calculator_test.dart      # Subtotal, promo codes, delivery fee, CO2/plastic totals
│   ├── validators_and_formatters_test.dart
│   └── geo_utils_test.dart            # Haversine distance (km & mi)
├── widget/
│   ├── eco_image_test.dart            # Asset, SVG, broken URL fallback, semantics
│   ├── product_card_test.dart         # Grid/list rendering, favorite tap, overflow check
│   ├── onboarding_and_auth_test.dart  # Slide flow, persistence, form validation
│   ├── home_screen_test.dart          # Dashboard sections, live impact & badge updates
│   ├── catalog_screen_test.dart       # Debounced search, category filters, sort, empty state
│   ├── eco_map_screen_test.dart       # Marker filtering, Map/List toggle, preview sheet, offline banner
│   ├── cart_checkout_test.dart        # Qty stepper, Undo delete, promo code, order creation
│   └── profile_settings_test.dart     # Theme toggle persistence, order history, reset dialog
└── navigation/
    └── app_router_test.dart           # Redirect guard, 5-tab state retention, deep links, 404 fallback
```

### Testing Guidelines for Maps & Images
- **Maps in widget tests:** Inject a fake/transparent `TileProvider` in `flutter_map` (so tests make **zero real HTTP calls** and never flake in offline CI). Verify pin counts, category filtering, selection preview sheet, and List-view toggle deterministically.
- **Images in widget tests:** Test bundled assets & SVGs directly and assert `EcoImage` renders fallback widgets cleanly on nonexistent asset paths or failing network sources.
- **Time & Locale:** Use deterministic `DateTime` values and `intl` locale setup in tests.
- **Responsiveness:** Pump key screens at both `Size(360, 740)` (compact Android phone) and `Size(1280, 800)` (Chrome desktop preview) to catch `RenderFlex overflow` issues early.
- **Dark mode:** Include at least one dark-theme pump check for Home, Catalog, Eco Map, Cart, and Profile.

### Verification Commands (per milestone)

```powershell
cd source-code/greenora
flutter analyze
flutter test
```

Final milestone (M10) adds:
```powershell
flutter test --coverage
flutter build web --release
flutter build apk --release
flutter build appbundle --release
```

---

## 12. Risks, Trade-offs & Open Questions

Please confirm your preferences on these items before M1 begins:

1. **Product Domain & Currency:** Plan assumes **eco-friendly green living & sustainable local marketplace** priced in **USD (`$`)**. Should we switch to **INR (`₹`)** or a different currency/locale?
2. **Eco Hub Map Area:** Plan uses a curated demo city dataset (8–10 hubs) centered on a default city. Do you have a preferred city/region (e.g., Bengaluru, Hyderabad, Austin, London)?
3. **Map Engine:** Plan recommends **`flutter_map` + OpenStreetMap** (free, no API key, works on Android + Web). Confirm if you want `google_maps_flutter` instead (requires platform API keys & billing).
4. **Authentication Mode:** Plan uses **guest-first local demo auth** (no forced login wall). Should Sign In instead be mandatory on first launch?
5. **Visual Assets:** Should we generate crisp placeholder SVG illustrations/icons locally (zero external copyrights) for v1, or do you already have brand images/photos to supply?
6. **Optional Dependencies:** Confirm whether you want `geolocator`, `url_launcher`, and `image_picker` included in M7/M9, or keep dependencies minimal (e.g., skip GPS/camera initially)?
7. **Known Technical Risk:** `cached_network_image` on Flutter Web depends on browser cache and CORS; mitigated by bundling default local assets for all seeded items and using `EcoImage` fallbacks.
8. **Known Technical Risk:** OpenStreetMap public tile servers apply rate limits and require a valid `userAgentPackageName` and visible attribution; for high-traffic production use, migrate tile URL to a dedicated provider (e.g., MapTiler / Stadia / Carto).
