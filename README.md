# CMS — Clinic Queue Management System

A Flutter mobile application that digitises day-to-day clinic operations.
Four user roles — **Admin**, **Doctor**, **Receptionist**, and **Patient** — each get a tailored interface with only the features they need.

---

## Features

| Role | Capabilities |
|---|---|
| **Admin** | Manage clinic info, create users (doctors / receptionists / patients), sync doctor list |
| **Patient** | Book appointments, view appointment history and status |
| **Doctor** | View today's patient queue, add prescriptions and medical reports |
| **Receptionist** | View and update queue status by date |

- JWT-based authentication with automatic session restore on app launch
- Local doctor cache (SharedPreferences) so patients can book without hitting admin-only endpoints
- Role-based routing — each login lands on the correct dashboard automatically
- Consistent error handling with user-friendly messages for all API responses

---

## Tech Stack

| Layer | Technology |
|---|---|
| UI | Flutter 3 (Dart) |
| HTTP client | Dio 5 with auth interceptor |
| State management | Provider (ChangeNotifier) |
| Local storage | SharedPreferences |
| Date formatting | intl |

---

## Folder Structure

```
lib/
├── main.dart                    # App entry point, splash router
├── models/                      # Data classes (fromJson / toJson)
│   ├── user_model.dart
│   ├── appointment_model.dart
│   ├── queue_model.dart
│   ├── prescription_model.dart
│   ├── report_model.dart
│   └── clinic_model.dart
├── services/                    # API and local storage layer
│   ├── api_service.dart         # Dio singleton + auth interceptor
│   ├── auth_service.dart        # Login, logout, session restore
│   ├── appointment_service.dart
│   ├── queue_service.dart
│   ├── doctor_service.dart
│   ├── admin_service.dart
│   └── doctor_storage_service.dart   # Local doctor cache
├── providers/
│   └── auth_provider.dart       # Global auth state (ChangeNotifier)
├── screens/
│   ├── login_screen.dart
│   ├── dashboard/               # Role-specific home screens
│   ├── appointment/             # Booking, list, detail
│   ├── queue/                   # Receptionist + doctor queue views
│   ├── admin/                   # User management, clinic info
│   ├── prescription/
│   └── report/
├── widgets/                     # Reusable UI components
│   ├── custom_button.dart
│   ├── custom_text_field.dart
│   ├── loading_overlay.dart
│   ├── error_card.dart
│   └── info_card.dart
└── utils/
    ├── constants.dart           # Colours, spacing, text styles
    ├── helpers.dart             # Date/time formatters, snackbar, status colours
    └── validators.dart          # Form field validation logic
```

---

## Getting Started

### Prerequisites
- Flutter SDK 3.x installed — [Install Flutter](https://docs.flutter.dev/get-started/install)
- An Android emulator or physical device

### Run Locally

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/CMS.git
cd CMS

# 2. Install dependencies
flutter pub get

# 3. Run on connected device / emulator
flutter run
```

The app connects to the backend at `https://cmsback.sampaarsh.cloud`.
No additional environment setup is required — the base URL is configured in `lib/utils/constants.dart`.

---

## Screenshots

> _Add screenshots here after running the app._

| Login | Patient Dashboard | Book Appointment |
|---|---|---|
| _(screenshot)_ | _(screenshot)_ | _(screenshot)_ |

| Admin — User List | Queue Management | Add Prescription |
|---|---|---|
| _(screenshot)_ | _(screenshot)_ | _(screenshot)_ |

---

## Academic Note

This project was built as part of a **6th Semester practical submission** for the subject *Mobile Application Development*.
All code was written and debugged manually. Third-party packages are limited to essential utilities (HTTP client, local storage, date formatting).
=======
