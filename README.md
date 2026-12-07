# Mitra Care

Mitra Care is a mobile and web application built with **Flutter** and **Supabase** that books verified, non-clinical companions for elderly people in India. Working adult children (families) book and monitor visits, companions carry out shifts and post live updates, and admins manage verifications and bookings.

---

## Tech Stack
- **Frontend & Cross-Platform App**: Flutter & Dart (Android, iOS, Web)
- **State Management**: Flutter Riverpod
- **Routing**: GoRouter with auth & role-based redirection
- **Backend & Database**: Supabase (Auth, Postgres RLS, Realtime, Storage, RPC functions)

---

## Project Setup

1. **Clone the repository and ensure Flutter SDK (v3.14+) is installed.**
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Environment File (`env.json`):**
   Create an `env.json` file in the project root (this file is git-ignored):
   ```json
   {
     "SUPABASE_URL": "https://your-supabase-project.supabase.co",
     "SUPABASE_ANON_KEY": "your-supabase-anon-key"
   }
   ```

---

## How to Run

Run the app using the configured environment file:
```bash
flutter run -d chrome --dart-define-from-file=env.json
```

---

## Database & Migrations

Database migrations are located in `supabase/migrations/`.
To push migrations to your remote Supabase project:
```bash
npx supabase db push --remote
```

*(Note: Never modify existing migration files; always create new ones with `npx supabase migration new <name>`).*

---

## Creating Test Users (Admin & Companion)

1. **Sign Up** a new user via the app registration screen (`/register`). By default, new sign-ups are created with the `family` role via the Postgres trigger.
2. To assign the `admin` or `companion` role for testing, open your Supabase SQL Editor and run:
   ```sql
   -- Promote user to Admin
   update public.profiles set role = 'admin' where id = 'YOUR_USER_UUID';

   -- Promote user to Companion
   update public.profiles set role = 'companion' where id = 'YOUR_USER_UUID';
   ```

---

## Folder Structure

```text
lib/
  main.dart, app.dart
  core/
    constants/
    providers/
    router/
    supabase/
    theme/
    utils/
  features/
    admin/
    auth/
    booking/
    companion_app/
    companions/
    home/
    notifications/
    payments/
    profile/
    tracking/
  services/
    auth_service.dart
    admin_service.dart
    booking_service.dart
    companion_service.dart
    companion_app_service.dart
  widgets/
    app_scaffold.dart
    custom_button.dart
    custom_text_field.dart
    logo_widget.dart
    section_card.dart
    status_chip.dart
    support_floating_buttons.dart
supabase/
  migrations/
  seed_demo.sql
test/
  validators_test.dart
  widget_test.dart
```

---

## Security Checklist

- [x] No service_role or secret keys hardcoded in Flutter client code.
- [x] Publishable anon key read exclusively via `String.fromEnvironment`.
- [x] Row Level Security (RLS) enabled on all Postgres tables.
- [x] Privileged operations executed exclusively via SECURITY DEFINER Postgres RPC functions.
- [x] Secure local storage (`flutter_secure_storage`) used for sensitive data.
- [x] Private Supabase storage buckets (`companion-docs` and `visit-photos`) protected by user-isolated policies.
