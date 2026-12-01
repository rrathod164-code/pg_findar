# 🏠 PG Finder (`pg_findar`)

A full-featured, production-ready **Paying Guest (PG) & Hostel Discovery, Booking, and Management Platform** built with **Flutter** and **Firebase (Authentication & Cloud Firestore)**.

Designed with a clean **3-Panel Role-Based Architecture**, PG Finder connects **Students / Tenants**, **PG Owners**, and **Platform Administrators** in real time.

---

## 📖 Brief About the Project

Finding a safe, verified, and affordable PG accommodation in a new city is challenging for students and working professionals, while PG owners struggle with managing room inventory, booking requests, and monthly earnings manually.

**PG Finder (`pg_findar`)** solves this with a unified mobile application:
- **Students / Tenants (User Panel):** Search and filter PGs by city, category (*Boys PG, Girls PG, Hostels, Flats*), price range, and amenities (*Wi-Fi, AC, Food, Parking, Laundry, Geyser*), inspect room-level bed availability, save favorites, book rooms/visits, and submit verified reviews.
- **PG Owners (Owner Panel):** Publish new properties, manage rooms & sharing types (*Single, Double, Triple Sharing*), approve or decline tenant booking requests in real time, and track live monthly earnings.
- **Platform Admins (Admin Panel):** Monitor platform-wide metrics (total users, bookings, properties, revenue), moderate/verify properties, manage bookings, view user reviews, and activate or suspend user accounts.

---

## 🛠️ Tech Stack

| Layer | Technology |
| :--- | :--- |
| **Framework** | Flutter (Material 3, Dart SDK `^3.12.2`) |
| **Authentication** | Firebase Authentication (`firebase_auth`) |
| **Database** | Cloud Firestore (`cloud_firestore`) with offline persistence |
| **Core SDK** | `firebase_core` |
| **Security** | Role-Based Firestore Security Rules ([`firestore.rules`](firestore.rules)) |
| **Testing** | Flutter Widget & Unit Tests (`flutter_test`) |

---

## 🔐 Role-Wise Login Credentials (ID & Password)

The app enforces strong password validation (**minimum 8 characters, at least 1 uppercase letter, 1 number, and 1 special character**).

Built-in demo accounts auto-provision in Firebase Auth & Cloud Firestore on first login if they do not exist yet:

| Role | Login ID / Username | Mapped Email | Password |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin` or `admin13` | `admin@pgfindar.com` | `Admin@123` *(or password set on first login)* |
| **Owner** | `owner`, `owner13`, or `organizer13` | `owner@pgfindar.com` | `Owner@123` *(or password set on first login)* |
| **User (Tenant)** | `user` | `user@gmail.com` or `user@pgfindar.com` | `User@1234` *(or register via Sign Up)* |

> **Note:** You can also register brand-new **Student / Tenant** or **PG Owner** accounts directly from the **Sign Up** screen using the role selector.

---

## ⚙️ Functional Requirements

### 1. Authentication & Role-Based Access Control (RBAC)
- **FR-01:** Users can register using Full Name, Email, Password, and Role (*Student / Tenant* or *PG Owner*).
- **FR-02:** Users can log in using Email or Username shortcuts and are automatically routed to their role-specific dashboard (`BottomNavScreen`, `OwnerDashboardPage`, or `AdminPage`) via `AuthGate`.
- **FR-03:** Users can reset forgotten passwords via Firebase email reset links (`ForgotPasswordPage`).
- **FR-04:** Blocked/suspended users are prevented from logging in and shown an informative error message.

### 2. User (Student / Tenant) Module
- **FR-05:** Browse Popular and Nearby PGs dynamically streamed from Cloud Firestore.
- **FR-06:** Switch cities dynamically (*Rajkot, Ahmedabad, Surat, Vadodara, Gandhinagar, All Cities*) via the City Picker.
- **FR-07:** Filter PGs by category (*Boys PG, Girls PG, Hostels, Flats*), search query, price range, gender, and facilities.
- **FR-08:** View complete PG details, dynamic facility availability badges, and room-by-room bed availability.
- **FR-09:** Toggle favorite/saved PGs (`SavedScreen`) synced in real time with Firestore.
- **FR-10:** Book a PG room with check-in date, member count, duration, and visit time, and track booking status (*All, Active, Pending, Completed, Cancelled*) in **My Bookings**.
- **FR-11:** Submit and update star ratings and text reviews (`WriteReviewDialog`), automatically recalculating the PG's average rating.
- **FR-12:** View and edit personal profile details (`EditProfileScreen`).

### 3. Owner (PG Landlord) Module
- **FR-13:** View live owner dashboard metrics (Properties count, Total Bookings, Pending Requests, Total Earnings) and time-aware greeting.
- **FR-14:** Add new PG properties and delete existing properties in Firestore (`OwnerPropertiesScreen`).
- **FR-15:** Add, edit, and delete individual rooms (room number, floor, sharing type, beds, rent, amenities) inside each property.
- **FR-16:** Approve or decline pending tenant booking requests in real time (`OwnerBookingsScreen`).
- **FR-17:** View live net earnings and monthly revenue breakdown computed from confirmed/completed bookings (`OwnerEarningsScreen`).
- **FR-18:** Edit owner personal details, business name, and payout bank account details (`OwnerProfileScreen`).

### 4. Admin Module
- **FR-19:** View platform-wide KPIs (Total Users, Total Bookings, Total PGs, Total Revenue) and latest booking activity (`AdminHomeTab`).
- **FR-20:** Search users and toggle account status between `Active` and `Blocked` (`AdminUsersTab`).
- **FR-21:** Search, filter, and update booking statuses across the platform (`AdminBookingTab`).
- **FR-22:** Search properties, add new properties, and toggle property status between `Active` and `Pending` (`AdminPropertiesTab`).
- **FR-23:** View all submitted user reviews across properties (`AdminMoreTab`).

---

## 🛡️ Non-Functional Requirements

- **NFR-01 Performance:** Real-time Firestore `StreamBuilder` updates with minimal payload nesting (`rooms` embedded in `properties`, `savedPgIds` in `users`), keeping UI rendering smooth at 60 fps.
- **NFR-02 Security:** Password complexity enforcement on client & Firebase Auth, role-based access rules defined in [`firestore.rules`](firestore.rules), and automatic session validation on startup (`AuthGate`).
- **NFR-03 Usability & UI/UX:** Consistent mint-teal design system (`AppColors` / `OwnerColors`), edge-to-edge transparent Android system and bottom navigation bars, responsive layouts with scroll padding to prevent nav-bar overlap, and clear empty-state views.
- **NFR-04 Reliability & Offline Support:** Cloud Firestore local persistence enabled; graceful fallback handling when network is unavailable.
- **NFR-05 Maintainability:** Modular separation across `models/`, `services/` (`AuthService`, `DatabaseService`, `FirebaseService`), `screens/`, and `widgets/`, verified with `dart analyze` (0 issues) and automated widget/unit tests.

---

## 🗄️ Firestore Database Collections

| Collection | Purpose |
| :--- | :--- |
| `users` | User, Owner, and Admin profiles, `role`, `status`, `savedPgIds`, `businessName`, `bankAccount` |
| `properties` | PG listings, pricing, city, facilities, `status`, `organizerId`, and embedded `rooms` list |
| `bookings` | Tenant reservations, `userId`, `ownerId`, `pgId`, `roomType`, `totalPaid`, and `status` |
| `reviews` | User ratings and comments linked to `pgId` and `userId` |

---

## 📁 Project Structure

```text
lib/
├── main.dart                     # App entry point, Edge-to-Edge UI, AuthGate
├── models/
│   └── app_user.dart             # AppUser model & Firestore serialization
├── resources/                    # App themes, colors, image assets & placeholders
├── services/
│   ├── firebase_service.dart     # Firebase initialization & instances
│   ├── auth_service.dart         # Firebase Auth, RBAC, profile updates
│   └── database_service.dart     # Firestore CRUD, streams & initial data seeding
├── screens/
│   ├── auth/                     # Intro, Login, SignUp, Forgot Password
│   ├── user/                     # Home, Saved, Bookings, Reviews, Profile
│   ├── owner/                    # Owner Home, Properties, Bookings, Earnings, Profile
│   ├── admin/                    # Admin Home, Users, Bookings, Properties, More
│   ├── pg_details/               # PG List/Search & PG Detail screens
│   └── booking/                  # Book Visit, Payment & Payment Success screens
└── widgets/                      # Reusable UI cards, nav bars, dialogs & filters
```

---

## 🚀 Getting Started

### 1. Prerequisites
- Flutter SDK installed (`flutter doctor` passing)
- Android Studio / VS Code with an Android device or emulator
- Firebase project configured (`android/app/google-services.json`)

### 2. Firebase Console Setup
1. Open **Firebase Console** (`pgfindar`) -> **Authentication** -> **Sign-in method** -> Enable **Email/Password**.
2. Open **Project Settings** -> Add your Android debug **SHA-1** and **SHA-256** fingerprints.
3. Open **Firestore Database** -> **Rules** -> Deploy [`firestore.rules`](firestore.rules) (or enable read/write rules for testing).

### 3. Install Dependencies & Run
```bash
flutter pub get
flutter run
```

### 4. Run Analysis & Tests
```bash
dart analyze lib test
flutter test
```
