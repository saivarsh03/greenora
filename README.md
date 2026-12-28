# GREENORA

> **Grow Smarter. Live Greener.**

[![Flutter](https://img.shields.io/badge/Flutter-3.50.3%20(stable)-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14.3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Material 3](https://img.shields.io/badge/Material%203-Light%20%26%20Dark-1E4D35)](#11-useful-ui-layouts)
[![Persistence](https://img.shields.io/badge/Storage-Hive%20CE%20Offline--First-6F9272)](#12-technical-architecture)
[![Tests](https://img.shields.io/badge/Tests-91%20Passed-2E7D32)](#19-testing-and-validation)
[![Version](https://img.shields.io/badge/Version-1.0.0%2B1-1E4D35)](#2-app-name-and-apk-file-name)

---

## Table of Contents

1. [Project Title](#1-project-title)
2. [App Name and APK File Name](#2-app-name-and-apk-file-name)
3. [Tagline](#3-tagline)
4. [Project Overview](#4-project-overview)
5. [Problem Statement](#5-problem-statement)
6. [Proposed Solution](#6-proposed-solution)
7. [Objectives](#7-objectives)
8. [Key Features](#8-key-features)
9. [Target End Users](#9-target-end-users)
10. [User Roles and Use Cases](#10-user-roles-and-use-cases)
11. [Useful UI Layouts](#11-useful-ui-layouts)
12. [Technical Architecture](#12-technical-architecture)
13. [Technical Flow](#13-technical-flow)
14. [Technologies Used](#14-technologies-used)
15. [Project Folder Structure](#15-project-folder-structure)
16. [Installation and Setup Instructions](#16-installation-and-setup-instructions)
17. [How to Run the Application](#17-how-to-run-the-application)
18. [APK Build and Installation Instructions](#18-apk-build-and-installation-instructions)
19. [Testing and Validation](#19-testing-and-validation)
20. [Future Enhancements](#20-future-enhancements)
21. [Project Benefits](#21-project-benefits)
22. [Conclusion](#22-conclusion)

---

## 1. Project Title

**GREENORA**

An offline-first community gardening, urban sustainability learning, and green-living companion built with **Flutter**, **Riverpod**, **GoRouter**, **flutter_map (OpenStreetMap)**, and **Hive CE**.

---

## 2. App Name and APK File Name

| Attribute | Value |
| :--- | :--- |
| **App Name** | **Greenora** |
| **Flutter Package Name** | `greenora` |
| **Android Package ID / Namespace** | `com.greenora.greenora` |
| **Version** | `1.0.0+1` (`versionName: 1.0.0`, `versionCode: 1`) |
| **Release APK File** | [`apk/greenora-1.0.0.apk`](apk/greenora-1.0.0.apk) (`67,775,909` bytes / **64.64 MB**) |
| **Release AAB File** | [`apk/greenora-1.0.0.aab`](apk/greenora-1.0.0.aab) (`66,283,590` bytes / **63.21 MB**) |
| **Supported Platforms** | Android, Web (Chrome / Wasm dry run verified) |
| **Signing Config** | Debug signing (`signingConfigs.getByName("debug")`) — configure a production upload keystore before Google Play publishing |

---

## 3. Tagline

> **"Grow Smarter. Live Greener."**

---

## 4. Project Overview

**Greenora** helps urban and neighborhood gardeners discover local community gardens, navigate them on an interactive OpenStreetMap map, learn practical gardening skills through step-by-step guides, register for planting and composting events, share updates in a social community feed, manage personal gardening tasks, and track their overall sustainability progress — all backed by **offline-first local persistence** using **Hive CE**.

Designed with a nature-inspired **Material 3** visual system (forest green `#1E4D35`, sage green `#6F9272`/`#94B497`, cream `#FAF6EE`, white `#FFFFFF`, and dark evergreen `#0D1510`), Greenora supports both **light and dark themes** and adapts smoothly from `360px` mobile screens to `1280px+` wide web layouts.

---

## 5. Problem Statement

Urban residents and aspiring gardeners face several everyday barriers to sustainable living:

- **Fragmented local resources:** Neighborhood nurseries, composting hubs, rooftop terraces, and community gardens are hard to discover and compare in one place.
- **Lack of structured, beginner-friendly guidance:** New gardeners struggle to find concise, actionable step-by-step lessons with real progress tracking.
- **Scattered participation tools:** Event RSVPs, community discussions, personal watering/pruning checklists, and saved favorites are often split across unrelated apps.
- **Unreliable connectivity:** Community gardens, balconies, and rooftops frequently have poor mobile reception, making cloud-only apps frustrating to use on site.

---

## 6. Proposed Solution

Greenora brings discovery, mapping, community engagement, learning, events, task management, and progress analytics into **one unified, offline-first Flutter application**:

- **Five-tab persistent navigation shell** (`Home`, `Explore`, `Community`, `Learn`, `Profile`) that preserves tab state and scroll offsets across switches.
- **Interactive OpenStreetMap integration** with custom category markers, zoom/fit controls, filtering, preview cards, and permission-aware GPS location lookup.
- **Local-first Hive CE persistence** across 7 isolated domain boxes with automatic one-time migration from legacy `SharedPreferences`, ensuring zero data loss after restarts.
- **Bundled royalty-free photography** (10 curated local garden images with loading states and graceful fallbacks) so cards render reliably even offline.
- **Polished Material 3 UX** with shared `EcoFeedback` SnackBars/confirmation dialogs, `EcoEmptyState` / `EcoErrorState` / `EcoLoadingView` components, and smooth `CustomTransitionPage` fade-and-rise route transitions.

---

## 7. Objectives

1. Provide a single, responsive hub for exploring and joining neighborhood community gardens.
2. Deliver interactive mapping with sample coordinates, filtering, and permission-safe geolocation.
3. Offer a social community feed where members can publish posts with device photos, like, comment, and bookmark updates.
4. Build a structured Learning Hub with 6 categories, 12 step-by-step guides, and real-time completion tracking.
5. Enable event discovery, registration, registered-event management, and confirmation-guarded cancellation.
6. Support personal gardening task management (full CRUD, due dates, overdue detection, pending/completed sections).
7. Visualize user impact via a dedicated **My Progress** dashboard with radial/bar charts, estimated CO₂ savings, and unlockable badges.
8. Guarantee reliable **offline-first persistence** across app restarts via isolated Hive CE boxes.
9. Maintain high code quality with zero analyzer warnings and comprehensive unit, widget, and navigation test coverage.

---

## 8. Key Features

| Module | Implemented Features |
| :--- | :--- |
| **Material 3 Theme & Polish** | Forest green, sage, cream, and white palette; full 15-style `TextTheme`; `GreenoraColors` `ThemeExtension` with `lerp`, `copyWith`, and `==`/`hashCode`; light & dark themes; `EcoFeedback` floating SnackBars & confirmation dialogs; `EcoEmptyState`, `EcoErrorState`, `EcoLoadingView`, `EcoSectionHeader`; smooth `240ms`/`190ms` fade-and-rise route transitions. |
| **5-Tab Bottom Navigation** | Persistent `StatefulShellRoute.indexedStack` shell (`Home`, `Explore`, `Community`, `Learn`, `Profile`) with distinct selected/unselected icons and preserved tab state. |
| **Home Dashboard** | Time-of-day greeting, search bar, gardening hero carousel, statistics grid, quick actions (including Quick Garden Log modal), featured gardens, upcoming events with RSVP toggle, recent announcements, and AppBar shortcuts to Unified Search and Notifications (live unread badge). |
| **Explore Gardens** | Displays 7 seeded gardens with photography, name, location, distance, rating, description, and member counts; live search, category filter chips (`Nurseries`, `Vegetables`, `Flowers`, `Composting`, `Community`), Favorites filter, sorting (`Recommended`, `Highest Rated`, `Most Members`, `Nearest`), favorite toggling with SnackBars, and `View Details` navigation. |
| **Garden Details** | Parallax cover header, swipeable image gallery, open plot & member metrics, facilities chips, available activities list, community members modal sheet, embedded map preview with `Get Directions` sheet (`Copy Maps Link`), and persistent `Join Garden` / `Leave Garden` confirmation flow. |
| **Interactive Garden Map** | Built with `flutter_map` + OpenStreetMap tiles (offline fallback notice if tiles fail), custom category-colored markers, sample coordinates banner, marker selection with animated preview card, category filter chips, zoom in/out & fit-all controls, and GPS current-location lookup with `granted` / `denied` / `serviceDisabled` handling. |
| **Community Feed & Create Post** | Social-style feed with 6 seeded items (posts, announcements, experiences) and 8 seeded comments; filter chips (`All`, `Posts`, `Announcements`, `Experiences`, `Saved`), fullscreen zoomable image preview, like/unlike with live counts, bookmarking, share-to-clipboard, comments bottom sheet with live posting, and `Create Post` sheet featuring form validation, gallery/camera photo picker (`image_picker`), sample photo strip, live image preview, remove-photo button, discard-draft confirmation, and local persistence. |
| **Learning Hub & Progress Tracking** | 6 categories (`Beginner Gardening`, `Organic Gardening`, `Composting`, `Plant Care`, `Water Management`, `Sustainable Gardening`) and 12 step-by-step guides; live completion percentage ring, search, category cards, Saved filter, topic details with key takeaways, pro tips, related guides, interactive step checkboxes that auto-complete the topic when all steps are done, and `Mark as Completed` / reset controls. |
| **Activities & Events** | 7 events (`4` upcoming, `3` completed with recap notes); segmented switch (`All`, `Upcoming`, `Registered`, `Completed`), category filter chips, registered-events badge & banner, event detail modal sheet with `What to bring`, local registration with live attendee/spot counts, and destructive confirmation dialog for cancelling registrations (from both card and detail sheet). |
| **My Progress Dashboard** | Overall radial `ProgressRingChart`, estimated CO₂ saved, 4 stat cards (Joined Gardens, Topics Completed, Registered Events, Gardening Tasks), 7-day `WeeklyActivityChart`, labeled breakdown bars, interactive gardening tasks checklist (`6` seeded tasks), summary cards for joined gardens/topics/events, and unlockable `AchievementBadgeCard` grid. |
| **Personal Gardening Task Manager** | Add, edit, delete (with confirmation dialog), and toggle completion of personal tasks with title, description, category, and optional due date (highlights `Due today`, `Due tomorrow`, and `Overdue`); filter segmented control (`All`, `Pending`, `Completed`), separate Pending/Completed sections, and live completion bar. |
| **Profile Screen** | Hero garden banner, editable profile details (`name`, `bio`, `location`, `email`, `phone`, growing focus) with form validation, profile photo selection via gallery/camera with remove confirmation, quick stats row, live Joined Gardens list, Learning History, Activity History, and shortcuts to Progress, Tasks, and Events. |
| **Unified Search** | Simultaneously searches Gardens, Learning Topics, and Community Posts; scope filter chips (`All`, `Gardens`, `Topics`, `Posts`), persisted recent searches with `Clear`, popular topic chips, direct navigation to matching detail screens, and `EcoEmptyState` on zero matches. |
| **In-App Notification Center** | 6 seeded notifications across `Announcements`, `Events`, and `Reminders`; category & `Unread` filters, synced AppBar badge count on Home, per-item `Mark read` / `Mark unread`, `Mark all read`, swipe-to-dismiss with `Undo` SnackBar, restore dismissed notifications, and deep-link navigation to target screens. |
| **Offline-First Persistence** | Powered by **Hive CE** with 7 isolated domain boxes (`profile`, `gardens`, `community`, `learning`, `tasks`, `events`, `meta`), schema versioning (`v1`), automatic one-time migration from `SharedPreferences`, safe recovery from corrupted JSON, and synchronous in-memory reads after startup. |
| **Curated Offline Media** | 10 bundled high-resolution garden photos in `assets/images/` (4 bespoke generated + 6 Wikimedia Commons CC/Public Domain, attributed in [`CREDITS.md`](source-code/greenora/assets/images/CREDITS.md)) rendered via `EcoImage` with rounded clipping, `CachedNetworkImage` support for remote URLs, and icon fallbacks. |

---

## 9. Target End Users

- **Urban & Balcony Gardeners** growing herbs, vegetables, and flowers in compact spaces who need care guides and task reminders.
- **Neighborhood Citizens & Newcomers** looking to discover, compare, and join nearby community gardens, nurseries, and compost hubs.
- **Community Volunteers & Event Attendees** registering for planting drives, seed swaps, and composting workshops.
- **Beginner Learners** who want structured, visual gardening lessons with step-by-step checklists and progress percentages.
- **Garden Stewards & Organizers** sharing announcements, schedules, and growing tips with local members.

---

## 10. User Roles and Use Cases

| Role | Primary Use Cases |
| :--- | :--- |
| **Greenora Member (Everyday Gardener)** | Browse Home dashboard, explore and favorite gardens, join/leave gardens, inspect map markers, use current location, publish posts with photos, like/comment/bookmark, complete lessons, register/cancel events, manage personal tasks, edit profile, search across content, manage notifications. |
| **Community Volunteer / Attendee** | Filter upcoming planting drives and workshops, check `What to bring` checklists, register and track spots, revisit completed event recaps, log care activities, earn progress badges. |
| **Beginner Learner** | Browse the 6 learning categories, save guides, follow step-by-step instructions, check off individual steps, and monitor overall completion percentage. |
| **Community Steward *(Seeded Content Role)*** | Represented in seeded community posts, announcements, event hosts, and garden leads (e.g., watering schedule updates, compost pickup hours, seed swap announcements). |

> **Note:** Greenora is currently an offline-first single-device app with no mandatory login flow (`features/auth/` is scaffolded for future expansion).

---

## 11. Useful UI Layouts

| Screen | Route | Layout Highlights |
| :--- | :--- | :--- |
| **Home Dashboard** | `/` | Greeting, search bar, hero carousel, stat grid, quick actions, horizontal/grid featured gardens, upcoming events, announcements, AppBar search & notification badge. |
| **Explore Gardens** | `/explore` | Search bar, horizontal filter chips (All, Favorites, 5 categories), animated result count & sort sheet, responsive 1-col mobile / 2-col wide cards. |
| **Garden Details** | `/explore/:gardenId` | Collapsible cover `SliverAppBar`, quick metrics cards, image gallery, facilities chips, activity cards, member avatars sheet, embedded map preview, pinned Join/Leave bottom bar. |
| **Community Garden Map** | `/explore/map` | Full-screen `FlutterMap` with custom markers, OSM attribution pill, top category filter & sample coordinates banner, floating zoom/GPS buttons, animated selected-garden preview card. |
| **Community Feed** | `/community` | Quick-compose bar, filter chips, social post cards (avatar, verified badge, type pill, body, tags, zoomable image, like/comment/share bar, inline comment preview), extended FAB. |
| **Create Post Sheet** | Modal | Type choice chips, validated title & description inputs, Gallery/Camera buttons, inline loading indicator, image preview with remove button, sample photo selector, Cancel/Publish row. |
| **Comments Sheet** | Modal | Scrollable thread of author avatars, timestamps, and live comment composer. |
| **Learning Hub** | `/learn` | Search bar, radial progress banner (`%`, done count, linear bar), 2-col/3-col category image cards, Saved chip, responsive topic cards with progress bars. |
| **Topic Details** | `/learn/:topicId` | Cover `SliverAppBar`, duration/difficulty/author chips, Key Takeaways card, interactive step-by-step checklist with live progress bar, Pro Tip card, related guides, pinned Mark as Completed bar. |
| **Activities & Events** | `/events` | Registered summary banner, 4-segment filter bar, category chips, upcoming & completed event cards with status pills and recap notes, detail modal sheet. |
| **My Progress** | `/progress` | Radial overall ring chart, CO₂ estimate, 4 metric cards, 7-day bar chart, progress breakdown bars, interactive task checklist, joined/completed/registered summaries, badge grid. |
| **Task Manager** | `/tasks` | Completion bar card, 3-segment filter (`All`/`Pending`/`Completed`), separate Pending & Completed sections, due/overdue badges, edit/delete actions, task editor modal sheet, extended FAB. |
| **Profile** | `/profile` | Banner hero card with editable avatar & growing focus pill, quick stats row, Personal Details list, Joined Gardens, Learning History, Activity History, Tools shortcuts. |
| **Unified Search** | `/search` | Autofocused search field, persisted recent searches, popular topic chips, scope chips, grouped Gardens/Topics/Posts results with count badges. |
| **Notifications** | `/notifications` | Category & Unread chips, swipe-to-dismiss cards with `Undo`, unread dots, mark read/unread toggles, `Mark all read`, deep-link actions, restore button. |

### Screenshots

> **Status:** App screenshots have **not** yet been captured into `assets/screenshots/` (only `Common-Template/assets/screenshots/.gitkeep` exists). Bundled photography used inside the app lives in [`source-code/greenora/assets/images/`](source-code/greenora/assets/images/).

---

## 12. Technical Architecture

Greenora follows a clean **feature-first, layered architecture** separating UI, state management, domain models, seed/repository data sources, and platform services:

```mermaid
flowchart TB
    subgraph UI["Presentation Layer (lib/features/*/screens & widgets)"]
        S1["Shell Tabs: Home | Explore | Community | Learn | Profile"]
        S2["Pushed Routes: Detail | Map | Topic | Events | Progress | Tasks | Search | Notifications"]
        CW["Shared Core Widgets: AppScaffoldShell | EcoImage | EcoFeedback | EcoStateViews"]
    end

    subgraph State["State Management (Riverpod Notifiers & Providers)"]
        P1["explore_providers & map_providers"]
        P2["community_providers"]
        P3["learn_providers"]
        P4["events_providers"]
        P5["progress_providers & tasks_providers"]
        P6["profile_providers | search_providers | notification_providers"]
    end

    subgraph Data["Data & Services Layer"]
        R1["CommunityRepository & Seed Datasources"]
        M1["Immutable Models (toJson / fromJson)"]
        SVC["Services: HiveStorageService | LocationService | ImagePickerService"]
    end

    subgraph Local["On-Device Persistence (Hive CE — 7 Isolated Boxes)"]
        B1["profile | gardens | community | learning | tasks | events | meta"]
    end

    UI --> State
    State --> Data
    SVC --> Local
```

### Architecture Highlights

- **Routing (`lib/app/router/`):** `GoRouter` with `StatefulShellRoute.indexedStack` for the 5 tabs and scoped `GlobalKey<NavigatorState>` keys inside `appRouterProvider` for test isolation. All pushed routes use a smooth `CustomTransitionPage` fade-and-rise transition.
- **State (`Riverpod`):** Reactive `Notifier` / `Provider` state per feature, with clean `storageServiceProvider`, `locationServiceProvider`, `imagePickerServiceProvider`, and `mapTileProviderProvider` overrides for deterministic unit/widget testing.
- **Offline-First Storage (`HiveStorageService`):** Maps every key in `AppConstants` to its dedicated Hive box (`greenora_profile_box`, `greenora_gardens_box`, `greenora_community_box`, `greenora_learning_box`, `greenora_tasks_box`, `greenora_events_box`, `greenora_meta_box`), stamps `schemaVersion = 1`, supports Web IndexedDB automatically via `hive_ce_flutter`, and runs a one-time idempotent migration from `SharedPreferences`.
- **Resilience:** Malformed JSON in any persisted key gracefully falls back to clean defaults without crashing.

---

## 13. Technical Flow

The diagram below traces a complete end-to-end user flow — from interaction and validation, through state update and local persistence, to UI feedback and restart restoration:

```mermaid
sequenceDiagram
    actor User
    participant UI as Flutter Screen / Sheet
    participant RP as Riverpod Notifier
    participant Hive as HiveStorageService
    participant FB as EcoFeedback / UI State

    User->>UI: Interact (filter, join garden, publish post, check step, register event, edit task/profile)
    UI->>UI: Validate input / show confirmation dialog if destructive
    UI->>RP: Invoke notifier action (e.g., createPost, toggleStep, register)
    RP->>RP: Compute immutable next state & derived metrics (counts, %, CO₂, badges)
    RP->>Hive: Persist serialized JSON / flags to isolated domain box
    Hive-->>RP: Stored (Web IndexedDB / Android Hive box)
    RP-->>UI: Emit updated state to watching widgets
    UI-->>FB: Animate changes & show EcoFeedback SnackBar
    Note over User,Hive: On Cold Restart: main() opens HiveStorageService & overrides storageServiceProvider — all notifiers hydrate synchronously from disk
```

### Example Feature Flows

```mermaid
flowchart LR
    A["Explore / Map"] --> B["Filter & Sort / Select Marker"] --> C["Garden Details"] --> D["Join / Leave + Confirmation"] --> E["Persisted in greenora_gardens_box"]
    F["Learn Hub"] --> G["Open Topic Guide"] --> H["Toggle Steps 1..N"] --> I["Auto-Complete & % Ring Update"] --> J["Persisted in greenora_learning_box"]
    K["Community"] --> L["Create Post + Pick Photo"] --> M["Validate & Preview"] --> N["Publish to Feed / Like / Comment"] --> O["Persisted in greenora_community_box"]
```

---

## 14. Technologies Used

Exact versions from [`source-code/greenora/pubspec.yaml`](source-code/greenora/pubspec.yaml) and `pubspec.lock`:

| Category | Technology / Package | Version | Purpose |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter (stable) | `3.50.3` | Cross-platform UI toolkit (Android & Web) |
| **Language** | Dart | `3.14.3` | Strongly typed app language |
| **Design System** | `material_ui` | `^1.1.0` | Material 3 components & theme foundation |
| **Navigation** | `go_router` | `^18.2.1` | Declarative routing, indexed-stack shell, custom transitions |
| **State Management** | `flutter_riverpod` | `^3.5.0` | Reactive providers, notifiers & DI overrides |
| **Local Storage** | `hive_ce` / `hive_ce_flutter` | `^2.26.7` / `^2.6.4` | Offline-first domain-isolated local persistence |
| **Legacy Migration** | `shared_preferences` | `^2.5.6` | One-time migration source & unit test helper |
| **Maps & Coordinates** | `flutter_map` / `latlong2` | `^8.4.0` / `0.10.1` | Interactive OpenStreetMap tiles, markers & bounds |
| **Location / GPS** | `geolocator` | `^14.2.0` | Current-location lookup & permission handling |
| **Media Picking** | `image_picker` | `^1.2.4` | Gallery & camera photo picking (`Uint8List` bytes) |
| **Images & SVG** | `cached_network_image` / `flutter_svg` | `^4.1.2` / `^2.6.0` | Cached network images & SVG asset rendering |
| **HTTP Client** | `dio` | `^5.11.1` | Preconfigured client wrapper for future backend sync |
| **Formatting** | `intl` | `^0.20.3` | Date formatting for tasks & event registrations |
| **Icons** | `cupertino_icons` + Material Icons | `^1.0.8` | UI iconography (tree-shaken in release builds) |
| **Linting & Testing** | `flutter_lints` / `flutter_test` | `^6.0.0` / SDK | Static analysis, unit, widget & navigation tests |
| **Android Build** | Temurin JDK 21 + Gradle / Kotlin JVM 17 | `21.0.11` | Android APK/AAB release compilation (`compileSdk` / `targetSdk` via Flutter 3.50.3) |

---

## 15. Project Folder Structure

Actual repository layout (excluding generated `build/`, `.dart_tool/`, and `.gitkeep` placeholders):

```text
test-app/
├── apk/
│   ├── greenora-1.0.0.apk                    # Release Android APK (64.64 MB)
│   └── greenora-1.0.0.aab                    # Release Android App Bundle (63.21 MB)
├── Common-Template/                          # Original project template & setup helpers
├── IMPLEMENTATION_PLAN.md                    # Initial milestone implementation plan
├── README.md                                 # Project documentation (this file)
└── source-code/
    └── greenora/                             # Flutter application root
        ├── android/
        │   └── app/
        │       ├── build.gradle.kts          # com.greenora.greenora, JVM 17
        │       └── src/main/
        │           ├── AndroidManifest.xml   # Label "Greenora", INTERNET + LOCATION permissions
        │           └── res/
        │               ├── drawable/launch_background.xml
        │               ├── drawable-v21/launch_background.xml
        │               ├── mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png
        │               ├── values/{colors,styles}.xml
        │               └── values-night/{colors,styles}.xml
        ├── assets/
        │   └── images/
        │       ├── CREDITS.md
        │       ├── community_activity.jpg
        │       ├── garden_botanical.jpg
        │       ├── garden_community.jpg
        │       ├── garden_composting.jpg
        │       ├── garden_flowers.jpg
        │       ├── garden_planting.jpg
        │       ├── garden_rooftop.jpg
        │       ├── garden_vegetables.jpg
        │       ├── garden_watering.jpg
        │       └── hero_garden.jpg
        ├── lib/
        │   ├── main.dart                     # Hive initialization & ProviderScope entry
        │   ├── README.md
        │   ├── app/
        │   │   ├── app.dart
        │   │   ├── config/app_config.dart
        │   │   ├── router/{app_router.dart,route_names.dart}
        │   │   └── theme/{app_colors,app_spacing,app_text_styles,app_theme,greenora_theme_extension,theme}.dart
        │   ├── core/
        │   │   ├── constants/{app_assets,app_constants,app_strings,constants}.dart
        │   │   ├── errors/app_exception.dart
        │   │   ├── network/api_client.dart
        │   │   ├── services/{hive_storage_service,image_picker_service,location_service,services,storage_providers,storage_service}.dart
        │   │   ├── utils/validators.dart
        │   │   └── widgets/{app_scaffold_shell,eco_feedback,eco_image,eco_state_views,widgets}.dart
        │   ├── data/
        │   │   ├── datasources/{community,events,gardens,home,learning,notifications}_seed_data.dart
        │   │   ├── models/{activity_event,app_notification,community_post,garden,garden_dashboard_models,gardening_task,learning_topic,personal_task,user_profile}.dart
        │   │   └── repositories/community_repository.dart
        │   └── features/
        │       ├── community/{providers,screens,widgets}/
        │       ├── events/{providers,screens,widgets}/
        │       ├── explore/{providers,screens,widgets}/
        │       ├── home/{screens,widgets}/
        │       ├── learn/{providers,screens,widgets}/
        │       ├── notifications/{providers,screens}/
        │       ├── profile/{providers,screens,widgets}/
        │       ├── progress/{providers,screens,widgets}/
        │       ├── search/{providers,screens}/
        │       └── tasks/{providers,screens,widgets}/
        ├── test/
        │   ├── helpers/fake_map_services.dart
        │   ├── navigation/bottom_nav_test.dart
        │   ├── unit/{app_theme,community_persistence,hive_persistence}_test.dart
        │   ├── widget/{community_screen,eco_feedback_and_states,eco_image,events_screen,explore_screen,garden_detail_screen,garden_map_screen,home_screen,learn_screen,my_progress_screen,profile_screen,search_and_notifications,task_manager_screen}_test.dart
        │   └── widget_test.dart
        ├── web/
        ├── analysis_options.yaml
        └── pubspec.yaml
```

> **Note:** Empty placeholder folders (`features/auth/`, `features/cart/`, `features/catalog/`, `features/eco_map/`, `features/onboarding/`) contain only `.gitkeep` files reserved for future modules.

---

## 16. Installation and Setup Instructions

### Prerequisites

- **Flutter SDK** `3.50.3` (stable) with **Dart** `3.14.3`
- **Git**
- **Google Chrome** (for Web preview)
- **Android SDK** (`platform android-36`, `build-tools 36.0.0`) + **JDK 17 or 21** (e.g., Eclipse Temurin 21) for Android builds

### Setup Steps

```powershell
# 1. Clone the repository
git clone https://github.com/saivarsh03/greenora.git
cd greenora\source-code\greenora

# 2. Fetch Flutter dependencies
flutter pub get

# 3. Verify toolchain health
flutter doctor -v
```

> **Windows Tip:** If your system `JAVA_HOME` points to an older JDK (such as JDK 9), set `JAVA_HOME` to a JDK 17/21 installation (e.g., Temurin 21) before running Android builds.

---

## 17. How to Run the Application

All `flutter` commands run from `source-code/greenora/`:

```powershell
# Run on Web (Chrome)
flutter run -d chrome --web-port=8080

# Run on a connected Android device or emulator
flutter run

# Build optimized Web release (Wasm dry run supported)
flutter build web --release
```

> **Note on Windows Desktop:** Native Windows builds with plugins require enabling Windows Developer Mode for symlink support. Android and Web are the primary verified targets.

---

## 18. APK Build and Installation Instructions

### Build Release APK and AAB

```powershell
# (Optional on Windows if global JAVA_HOME is outdated)
$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-21.0.11.10-hotspot"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"

cd source-code\greenora

# Build Android Release APK
flutter build apk --release

# Build Android Release App Bundle (AAB)
flutter build appbundle --release

# Copy artifacts to root apk/ folder
New-Item -ItemType Directory -Force -Path ..\..\apk | Out-Null
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\..\apk\greenora-1.0.0.apk -Force
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\..\apk\greenora-1.0.0.aab -Force
```

### Install APK on an Android Device

```powershell
# Using ADB
adb install -r apk\greenora-1.0.0.apk

# Or directly from source-code/greenora/
flutter install
```

### Current Release Artifact Summary

| Artifact | Path | Size |
| :--- | :--- | ---: |
| **APK** | [`apk/greenora-1.0.0.apk`](apk/greenora-1.0.0.apk) | **64.64 MB** (`67,775,909` bytes) |
| **AAB** | [`apk/greenora-1.0.0.aab`](apk/greenora-1.0.0.aab) | **63.21 MB** (`66,283,590` bytes) |

> **Signing Notice:** Current release builds use Flutter's debug signing config (`signingConfigs.getByName("debug")`). Configure a dedicated release keystore and `key.properties` before submitting to Google Play.

---

## 19. Testing and Validation

### Latest Verification Results

| Command | Exit Code | Result |
| :--- | :---: | :--- |
| `flutter pub get` | `0` | Dependencies resolved cleanly (`10` transitive/constrained updates available) |
| `flutter analyze` | `0` | **`No issues found!`** (`1.7s`) |
| `flutter test` | `0` | **`91 passed, 0 failed`** (`17s`), zero overflow or hit-test warnings |
| `flutter build web --release` | `0` | **`Built build\web`** (`76.8s`, Wasm dry run succeeded) |
| `flutter build apk --release` | `0` | **`Built build\app\outputs\flutter-apk\app-release.apk (64.6MB)`** |
| `flutter build appbundle --release` | `0` | **`Built build\app\outputs\bundle\release\app-release.aab (63.2MB)`** |

### Test Suite Coverage (`18` test files)

| Category | Test Files | What Is Verified |
| :--- | :--- | :--- |
| **Navigation** | `bottom_nav_test.dart` | 5-tab bar switching, selected/unselected icons, preserved tab state (Explore filter, Community like, Learn bookmark), `360×740` dark mode. |
| **Theme** | `app_theme_test.dart` | Light/dark Material 3 `ColorScheme`, `GreenoraColors` `lerp` & equality. |
| **Persistence** | `hive_persistence_test.dart`, `community_persistence_test.dart` | Cold close/reopen Hive persistence across all domains, legacy `SharedPreferences` migration, corrupted-JSON recovery. |
| **Shared UI & Media** | `eco_image_test.dart`, `eco_feedback_and_states_test.dart` | Valid bundled assets, empty/missing image fallbacks, rounded clipping, `EcoEmptyState`, `EcoErrorState`, `EcoLoadingView`, `EcoFeedback` SnackBars & dialogs. |
| **Explore & Map** | `explore_screen_test.dart`, `garden_detail_screen_test.dart`, `garden_map_screen_test.dart` | Search, category/favorites filtering, sorting, Join/Leave confirmation, directions & members sheets, OSM map, zoom controls, marker selection, GPS permission flows. |
| **Community & Events** | `community_screen_test.dart`, `events_screen_test.dart` | Social feed, likes, comments, bookmarks, draft validation/discard, gallery photo selection/preview/removal, event registration, cancellation confirmation. |
| **Learn, Progress, Tasks & Profile** | `learn_screen_test.dart`, `my_progress_screen_test.dart`, `task_manager_screen_test.dart`, `profile_screen_test.dart` | 6 categories, step-by-step tracking, auto-completion, charts/achievements, task CRUD & due dates, editable profile & avatar picker. |
| **Home, Search & Notifications** | `home_screen_test.dart`, `search_and_notifications_test.dart`, `widget_test.dart` | Home dashboard widgets, unified cross-feature search, recent searches, notification filters, read/unread & dismiss persistence. |

### Known Limitations

- **Native hardware verification:** Camera/gallery pickers, live GPS hardware, and real OpenStreetMap tile downloads are mocked in widget tests and were not exercised on a physical Android device or emulator in this environment.
- **HomeScreen preview toggles:** Quick-preview favorites, RSVPs, and announcement read toggles on `HomeScreen` use local widget state rather than sharing the Hive-persisted Riverpod providers used by Explore, Events, and Notifications.
- **Web manifest defaults:** `source-code/greenora/web/manifest.json` still holds default template metadata (`"name": "greenora"`, `"theme_color": "#0175C2"`).
- **OSM test notice:** `flutter_map` prints its standard public tile-server policy notice (`https://docs.fleaflet.dev/osm-warn`) during map widget tests.

---

## 20. Future Enhancements

- Configure a **production Android upload keystore** and Play Store release pipeline.
- Unify `HomeScreen` preview favorites, RSVPs, and announcement states with the shared Hive-persisted Riverpod providers.
- Connect the pre-scaffolded `Dio` `api_client.dart` and `features/auth/` folders to a real backend for cloud sync, accounts, and live community posts.
- Add **push/local scheduled reminders** for watering, composting, and registered upcoming events.
- Update `web/manifest.json` and web icons to match Greenora's Material 3 branding.
- Capture and publish real device/browser screenshots in `assets/screenshots/` and embed them in this README.
- Perform physical Android device/emulator QA for GPS, camera, gallery, and offline tile caching.
- Expand **dark/light theme toggle** directly in the Profile settings screen with persisted preference (`AppConstants.keyThemeMode`).

---

## 21. Project Benefits

- **All-in-One Green Companion:** Eliminates switching between maps, social apps, notes, and guides for everyday gardening.
- **Works Offline Anywhere:** Bundled photography and isolated Hive CE boxes keep the app fast and usable on balconies, rooftops, and community plots without mobile data.
- **Encourages Consistent Habits:** Progress rings, weekly charts, CO₂ estimates, task due-date alerts, and unlockable badges motivate regular eco-friendly actions.
- **Maintainable & Scalable Codebase:** Clean feature-first folders, typed routing, Riverpod dependency injection, and `91` automated tests make future backend integration straightforward.
- **Accessible & Responsive Design:** High-contrast Material 3 light/dark themes, semantic labels, confirmation dialogs, and adaptive layouts (`360px`–`1280px+`) ensure a smooth experience across screen sizes.

---

## 22. Conclusion

**Greenora (`1.0.0+1`)** delivers a polished, tested, and release-built **offline-first community gardening application** combining interactive OpenStreetMap discovery, social community sharing, step-by-step learning, event registration, personal task management, unified search, notifications, and Hive CE persistence inside a cohesive Material 3 design.

With `flutter analyze` reporting **zero issues**, **91/91 automated tests passing**, and verified **Android APK (`64.64 MB`)**, **Android AAB (`63.21 MB`)**, and **Web release** builds, Greenora provides a solid foundation for neighborhood green living and future cloud-connected expansion.

---

*Built with Flutter, Riverpod, GoRouter, flutter_map, and Hive CE.*
