# Cliniko Supabase backend

This folder contains the initial PostgreSQL schema and Row Level Security policies.

## Setup
1. Create a Supabase project in your own account.
2. Open **SQL Editor** in the Supabase dashboard.
3. Run `migrations/001_initial_schema.sql`.
4. In Authentication settings, enable Email + Password. Configure email confirmation and password reset for your launch policy.
5. In the Flutter app, use only the project URL and the publishable/anon key. Never put the `service_role` key in a mobile app or commit it to source control.

## Important deployment notes
- New users are always created as `patient`. Do not allow a client to assign itself `doctor` or `admin`.
- Doctor verification and privileged role changes must be done by a trusted admin workflow.
- The unique constraint on `(doctor_id, starts_at)` prevents two appointments from occupying the same start time. The booking UI must still show a useful conflict error if the database rejects a duplicate.
- Before production, review cancellation/update policies and implement a server-side booking RPC that validates availability, duration, business hours, and appointment status in one transaction. Do not treat this initial schema alone as production approval.
- Add real privacy policy, terms, backups, monitoring, and testing before public launch.
