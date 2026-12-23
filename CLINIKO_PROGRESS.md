# Cliniko project status

## Included in this work package
- Flutter project based on the supplied starter repository.
- Current Cliniko UI entry point in `lib/main.dart` (Arabic/French presentation and sample doctor cards).
- Approved icon asset at `assets/brand/cliniko_app_icon.png`.
- Initial Supabase PostgreSQL schema in `supabase/migrations/001_initial_schema.sql`.
- Row Level Security policies for profiles, specialties, doctors, availability, and appointments.
- Starter specialties in Arabic and French.
- Backend setup notes in `supabase/README.md`.

## Not yet complete
- The Flutter UI still contains sample doctor data and placeholder login/booking actions.
- Supabase credentials have not been supplied/configured and the app is not yet wired to live Supabase Auth or database queries.
- Doctor/admin provisioning workflow, booking transaction/RPC, notifications, and end-to-end tests remain to be implemented.
- Android launcher icon generation and APK build have not been verified in this environment.

This is an intermediate development package, not a production-ready release.
