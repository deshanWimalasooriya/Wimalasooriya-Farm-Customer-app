<div align="center">

<!-- Animated Wave Header -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0B3D2E,50:198754,100:D4AF37&height=210&section=header&text=Wimalasooriya%20Farms%20Customer%20App&fontSize=34&fontColor=FFFFFF&fontAlignY=38&desc=Commercial%20Egg%20Ordering%2C%20Loyalty%20Rewards%20%26%20Support%20Portal&descSize=16&descAlignY=60&animation=fadeIn" width="100%" alt="Wimalasooriya Farms Customer App Header" />

<!-- Animated Typing Taglines -->
<a href="#core-features">
  <img src="https://readme-typing-svg.demolab.com?font=Inter&weight=600&size=18&duration=3200&pause=900&color=198754&center=true&vCenter=true&multiline=false&width=760&height=42&lines=Direct+Wholesale+%26+Commercial+Egg+Ordering+for+Shops;Live+Farm+Stock%2C+Rates+%26+Instant+Order+Tracking;Earn+Loyalty+Points%2C+Metallic+Badges+%26+Free+Eggs+in+My+Egg+Bag;Real-Time+Support+Chat+%26+One-Tap+Farm+Assistance" alt="Wimalasooriya Farms Customer Benefits" />
</a>

<br/>

<!-- Shields.io Tech & Release Badges -->
<p>
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-%5E3.11.3-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase Auth & Firestore" />
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
  <img src="https://img.shields.io/badge/Release-v1.0.0%2B1-0B3D2E?style=for-the-badge&labelColor=D4AF37" alt="Release v1.0.0+1" />
</p>

<img src="assets/logo/Corporate_logo_design_for_farm_9c195630.jpg" width="110" alt="Wimalasooriya Farms Crest Logo" style="border-radius: 50%;" />

</div>

---

## 1. Project Overview & 3-App Ecosystem

The **Wimalasooriya Farms Customer App** (`Wimalasooriya-Farm-Customerx-app`, Android package `com.wimalasooriya.customer_app`) is the dedicated B2B/wholesale mobile portal for partner retail shops, bakeries, and commercial egg buyers. Built with **Flutter**, **Riverpod**, and **Cloud Firestore**, it connects directly to live farm pricing, GPS delivery pinning, order tracking, executive loyalty rewards, **My Egg Bag** free-egg claims, and real-time support messaging.

It operates as one unified member of the **Wimalasooriya Farms 3-App Firebase Ecosystem**:

| Application | Repository | Primary Users | Core Responsibilities |
| :--- | :--- | :--- | :--- |
| **Customer App** *(This Repo)* | `Wimalasooriya-Farm-Customerx-app` | Retail Shops & Commercial Buyers | Commercial egg ordering, GPS shop pinning, Loyalty tiers, My Egg Bag claims, order history & live support chat |
| **Admin App** | `Wimalasooriya-Farm-Mobile-app` | Farm Management & Operations | Flock & inventory tracking, order acceptance/dispatch, loyalty crediting, egg bag fulfillment, support inbox & master `firestore.rules` |
| **Shareholder App** | `Wimalasooriya-Farm-Shareholder-s-app` | Farm Investors & Partners | Investor equity overview, monthly farm financial performance & dividend distribution portal |

---

## 2. Customer Order & Loyalty Flowchart

```mermaid
flowchart TD
    A["Shop Launches Customer App"] --> B{"Authenticated Customer?"}
    B -- "No" --> C["GetStartedScreen / LoginScreen / CustomerRegistrationScreen"]
    C --> D["FirebaseAuth + users/{uid} Profile & GPS Pin"]
    B -- "Yes" --> E["CustomerHomeScreen"]

    E --> F["UpdateCheckerService reads farm_settings/main_settings"]
    E --> G["Live Unit Egg Price & Place Commercial Order Card"]
    G --> H["Submit Order -> orders/{orderId} & Admin Notification"]

    H --> I["Admin App Accepts & Delivers Order"]
    I --> J["Loyalty Engine Credits Customer Account"]
    J --> K["1 Loyalty Point per Egg -> Bronze / Silver / Gold / Platinum"]
    J --> L["1 Free Egg per 100 Eggs + Carry-Over -> My Egg Bag"]

    L --> M["UserProfileScreen -> LoyaltyAndEggBagSection"]
    M --> N["Tap Claim Eggs -> Atomic runTransaction"]
    N --> O["Update users/{uid} eggBagBalance & totalEggBagClaimed"]
    N --> P["Create egg_bag_claims/{claimId} status: pending"]
    P --> Q["Admin Fulfills Claim -> Live Status Pill: Fulfilled"]

    E --> R["SupportChatScreen -> support_chats/customer_{uid}"]
    E --> S["PhoneCallHelper -> Dial contactNumber from farm_settings/main_settings"]
```

---

## 3. Core Features

Verified directly against `lib/screens/`, `lib/widgets/`, `lib/services/`, and `lib/utils/`:

- **🏠 Home Screen & Commercial Egg Order Card (`CustomerHomeScreen` & `LoyaltyQuickRewardsStrip`)**
  - Displays a single-row **Quick Rewards Strip** at the top showing the customer's metallic tier crest and live **My Egg Bag** count (tapping opens `UserProfileScreen`).
  - Streams live `unitEggPrice` from `farm_settings/main_settings`, provides `-100` / `-10` / `+10` / `+100` steppers plus quick-select presets (`100` to `5,000` eggs), calculates estimated LKR totals in real time, and integrates OpenStreetMap GPS shop pinning via `CustomerMapScreen` (with North-Lock compass toggle).
  - Submits new commercial orders (`min. 50 eggs`) to `orders/{orderId}` and writes an admin notification to `notifications`.

- **🏅 Tiered Loyalty Program & Custom Metallic Badges (`LoyaltyBadgeIcon`, `LoyaltyHelper`, `LoyaltyBadgeGuideSheet`)**
  - Pure-Flutter `CustomPainter` brushed metallic crests (no external icon/emoji packages) across 5 prestige tiers based on `lifetimeEggsPurchased`:
    - **Starter (`"None"`):** `0` eggs
    - **Bronze:** `1 – 999` eggs (*Valued Member*)
    - **Silver:** `1,000 – 4,999` eggs (*Regular Buyer*)
    - **Gold:** `5,000 – 14,999` eggs (*Trusted Partner*)
    - **Platinum:** `15,000+` eggs (*Elite Farm VIP*)
  - Interactive **Loyalty & Badge Guide** modal bottom sheet (`LoyaltyBadgeGuideSheet`) explains point earning (`1 pt/egg`), tier progression with live personal unlock status (`Unlocked ✓`, `Current Tier`, `Locked • X eggs to go`), and the Egg Bag carry-over mechanic.

- **🥚 My Egg Bag & Atomic Claim System (`LoyaltyAndEggBagSection` & `DatabaseService.claimEggBag`)**
  - Tracks claimable free eggs (`eggBagBalance`), carry-over progress (`eggBagCarryOver / 100 eggs`), and lifetime claimed totals (`totalEggBagClaimed`) inside `UserProfileScreen`.
  - Fixed-width **Claim Free Eggs** dialog (`ConstrainedBox` + `Claim All` shortcut) executes an atomic Firestore `runTransaction`: verifies `FirebaseAuth.instance.currentUser`, ensures `claimCount > 0 && claimCount <= latestEggBagBalance`, updates **only** `eggBagBalance` and `totalEggBagClaimed` on `users/{uid}`, and creates a `"pending"` request in `egg_bag_claims`.

- **📦 Order & Claim History (`CustomerHistoryScreen` & `_ClaimHistoryTile`)**
  - Filterable order history (`All Orders`, `Pending`, `Accepted`, `Rejected`, `Cancelled`) with pending order cancellation, one-tap **Re-order** at current farm pricing, and compact reward chips (`+X Loyalty Pts`, `+Y Bag Eggs`) on orders where `loyaltyCredited == true`.
  - Live **Recent Egg Bag Claims** list displaying `Pending` (*"Waiting for farm confirmation"*) and `Fulfilled` (*"Handed over on [date]"*) status pills.

- **💬 Real-Time Support Chat & One-Tap Call (`SupportChatScreen` & `PhoneCallHelper`)**
  - Resolves the customer's support thread (`participantIds` `arrayContains` `uid`, falling back to `support_chats/customer_{uid}`) and streams `support_chats/{chatId}/messages` in real time using `reverse: true` newest-first Dart sorting and explicit error/retry handling.
  - Sending a message creates/merges the parent thread (`status: 'open'`, `unreadByAdmin` increment) and appends the message atomically; resolved threads automatically re-open on reply.
  - One-tap **Call Farm** (`PhoneCallHelper.callFarm`) fetches and sanitizes `contactNumber` from `farm_settings/main_settings` and opens the native dialer (`ACTION_DIAL` via `url_launcher`, configured in `AndroidManifest.xml` `<queries>`).

- **🔄 In-App Remote Update Checker (`UpdateCheckerService`)**
  - Compares installed version (`package_info_plus`) against `latestCustomerVersion` in `farm_settings/main_settings` on Home startup, presenting optional or mandatory (`forceCustomerUpdate`) APK update prompts linking to `customerUpdateUrl`.

---

## 4. Animated UI Walkthrough & Mobile Screens Gallery

> Add your captured `.gif` and `.png` files inside [`docs/media/`](docs/media/README.md) to populate this gallery.

<div align="center">

### End-to-End Customer Flow Walkthrough
<img src="docs/media/customer_walkthrough.gif" width="280" alt="Wimalasooriya Farms Customer App Walkthrough" />

<br/><br/>

### Core Mobile Screens

<table>
  <tr>
    <td align="center" width="25%">
      <b>Home &amp; Order Card</b><br/>
      <img src="docs/media/home_order_card.png" width="210" alt="Home &amp; Commercial Order Card" />
    </td>
    <td align="center" width="25%">
      <b>Loyalty Badge &amp; Egg Bag</b><br/>
      <img src="docs/media/loyalty_egg_bag.png" width="210" alt="Loyalty Badge &amp; My Egg Bag" />
    </td>
    <td align="center" width="25%">
      <b>Orders &amp; Claim History</b><br/>
      <img src="docs/media/order_history.png" width="210" alt="Orders &amp; Claim History" />
    </td>
    <td align="center" width="25%">
      <b>Live Support Chat</b><br/>
      <img src="docs/media/support_chat.png" width="210" alt="Live Support Chat" />
    </td>
  </tr>
</table>

</div>

---

## 5. Firestore Collections & Security Boundaries

All security rules are centrally authored and deployed from the Admin repository (`firestore.rules`). The Customer App interacts strictly within the following boundaries:

| Firestore Path | Customer Access | Purpose & Security Boundaries |
| :--- | :---: | :--- |
| `users/{uid}` | Read own doc · Update safe profile fields · Atomic Egg Bag claim update | Customers read `loyaltyPoints`, `lifetimeEggsPurchased`, `loyaltyTier`, `eggBagBalance`, `eggBagCarryOver`, and `totalEggBagClaimed`. `AppUser.toMap()` excludes all Admin-managed loyalty fields. During a claim transaction, customers may **only** decrement `eggBagBalance` (`>= 0`) and increment `totalEggBagClaimed` by the exact same `diff > 0`, while writes to `loyaltyPoints`, `lifetimeEggsPurchased`, `loyaltyTier`, and `eggBagCarryOver` are strictly blocked. |
| `orders/{orderId}` | Create own · Read own (`customerId == uid`) · Cancel pending | Stores commercial egg orders, GPS delivery coordinates, pricing snapshots, and Admin-credited `loyaltyCredited`, `earnedLoyaltyPoints`, and `earnedBagEggs`. |
| `egg_bag_claims/{claimId}` | Create `"pending"` · Read own (`customerId == uid`) | Records anytime free-egg claims with `customerId == request.auth.uid`, `claimedCount > 0`, and `status == 'pending'`. Only Admins may mark claims `'fulfilled'`. |
| `support_chats/{chatId}` & `/messages` | Read/Write where `uid in participantIds` | Uses deterministic `customer_{uid}` (or existing Admin-initiated customer thread). Parent doc is merged before message creation; queries sort in Dart without requiring composite indexes. |
| `notifications/{notifId}` | Read own (`recipientId == uid`) · Mark `isRead` | Delivers real-time order acceptance, dispatch, delivery, and rejection alerts. |
| `farm_settings/main_settings` | Read-only (authenticated) | Provides live `unitEggPrice`, `contactNumber` for Call Farm, and OTA version metadata (`latestCustomerVersion`, `customerUpdateUrl`, `forceCustomerUpdate`, `customerUpdateNotes`). |

---

## 6. Tech Stack, Directory Structure & Release Build Guide

### Key Packages (from `pubspec.yaml`)

| Package | Version | Role in App |
| :--- | :--- | :--- |
| `firebase_core` | `^5.1.0` | Firebase initialization |
| `firebase_auth` | `^7.0.1` | Customer login, registration & UID verification |
| `cloud_firestore` | `^7.1.0` | Real-time streams & atomic transactions (`claimEggBag`, `support_chats`) |
| `flutter_riverpod` | `^2.6.1` | Reactive `StreamProvider` state management & theme mode provider |
| `flutter_map` & `latlong2` | `^7.0.2` / `^0.9.1` | Interactive OpenStreetMap shop pin picker with North-Lock compass |
| `url_launcher` | `^6.3.1` | Native Phone Dialer (`tel:`) & external OTA APK download links |
| `package_info_plus` | `^8.2.1` | Reads installed app version for `UpdateCheckerService` |
| `google_fonts` & `intl` | `^8.2.1` / `^0.20.3` | Inter typography & LKR / date formatting |
| `shared_preferences` | `^2.5.6` | Persists session flags, onboarding state & theme preference |
| `connectivity_plus` | `^6.1.3` | Network connectivity awareness |

### Directory Structure

```text
Wimalasooriya-Farm-Customerx-app/
├── android/                        # Android Gradle config (com.wimalasooriya.customer_app) & Manifest
├── assets/
│   └── logo/                       # Corporate crest logo & launcher icon source
├── docs/
│   └── media/                      # UI walkthrough GIF & mobile screenshot gallery assets
├── lib/
│   ├── core/
│   │   ├── constants/              # AppAssets paths
│   │   ├── theme/                  # AppColors, AppTheme (dark/light), ThemeModeNotifier
│   │   └── widgets/                # AppDrawer & CustomNavigationDrawer
│   ├── models/                     # farm_models.dart (AppUser, CustomerOrder, EggBagClaim, SupportChat*)
│   ├── providers/                  # Riverpod StreamProviders & StateProviders
│   ├── screens/                    # Auth, Home, History, Map, Profile, SupportChat, Registration
│   ├── services/                   # DatabaseService, AuthService, UpdateCheckerService, DatabaseSeeder
│   ├── utils/                      # LoyaltyHelper, PhoneCallHelper, AppSnackBar
│   ├── widgets/                    # LoyaltyBadgeIcon, LoyaltyQuickRewardsStrip, LoyaltyAndEggBagSection, GuideSheet
│   ├── firebase_options.dart
│   └── main.dart
├── test/                           # Unit & 720x1600 narrow-screen widget tests
└── pubspec.yaml                    # App version 1.0.0+1 & dependencies
```

### Local Setup & Release Build (Windows PowerShell)

1. **Clone & install dependencies:**
   ```powershell
   git clone <your-repo-url> Wimalasooriya-Farm-Customerx-app
   cd Wimalasooriya-Farm-Customerx-app
   flutter pub get
   ```

2. **Run in debug mode:**
   ```powershell
   flutter run
   ```

3. **Run static analysis & automated tests:**
   ```powershell
   flutter analyze --no-pub
   flutter test --no-pub
   ```

4. **Build a signed universal release APK (`v1.0.0+1`):**
   *(Requires `android/key.properties` and `android/app/upload-keystore.jks`, already referenced in `android/app/build.gradle.kts`.)*
   ```powershell
   flutter build apk --release
   ```
   Output APK: `build\app\outputs\flutter-apk\app-release.apk`

   Or build a Google Play App Bundle:
   ```powershell
   flutter build appbundle --release
   ```

---

<div align="center">

<!-- Animated Wave Footer -->
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:D4AF37,50:198754,100:0B3D2E&height=120&section=footer&text=Wimalasooriya%20Farms%20%E2%80%A2%20Direct%20Commercial%20Egg%20Portal&fontSize=15&fontColor=FFFFFF&fontAlignY=72" width="100%" alt="Wimalasooriya Farms Footer" />

</div>
