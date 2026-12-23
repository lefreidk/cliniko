# Cliniko — Doctor & Clinic Dashboard Specification

Status: Approved product specification. This document does not implement application screens or change the Supabase database.

## Product and technical constraints
- Android application: native Kotlin, Jetpack Compose, Material 3.
- Architecture: MVVM, Repository pattern, Coroutines and Flow.
- Responsive experience across phones and desktop/tablet layouts.
- Arabic RTL and French LTR.
- Permanent Light Glassmorphism; no dark mode.
- Preserve the existing Supabase project, tables, data, and relationships. Do not run migrations or make live database changes without a separate review and explicit approval.
- Keep the doctor dashboard separate from patient navigation. Admin remains a separate web dashboard.
- No paid services, billing, or services requiring a payment card.

## Doctor dashboard navigation
1. Dashboard overview and statistics
2. Booking requests
3. Appointments and calendar
4. Patient management
5. Professional profile
6. Clinic management
7. Availability and working hours
8. Reviews
9. Notifications
10. Settings and privacy

Use a desktop side navigation on wide screens and a compact, touch-friendly mobile navigation on phones. Avoid duplicate destinations and crowded headers. Each screen should have one visually dominant primary action, with secondary actions visually quieter.

## Dashboard overview
Show:
- Today's appointments
- New booking requests
- Confirmed appointments
- Completed appointments
- Cancelled appointments
- Today's schedule and next upcoming appointment
- Clinic availability/status
- Shortcuts to booking mode and working-hours settings

Statistics must be derived from authorized backend data, not hard-coded demo values.

## Booking management
The doctor chooses one of two modes in settings:
- Manual: each request remains pending until the doctor confirms or rejects it.
- Automatic: confirm only when the requested slot is eligible and available.

Requirements:
- The selected mode must be enforced server-side, not only in the UI.
- Prevent overlapping appointments atomically at database level.
- Respect doctor approval/active status and existing booking rules.
- Record status transitions and rejection/cancellation reasons where applicable.
- Never expose another patient's private information through slot availability.

## Patient management
Provide both:
1. Appointment-linked patient details, limited to information needed to manage the appointment.
2. A clinic-specific patient list for patients who have interacted with that clinic.

Requirements:
- Strict doctor/clinic ownership and role-based access.
- Search by permitted patient name or phone fields.
- Show appointment history and upcoming appointments only where authorized.
- Do not create or expose a medical-record/diagnosis system as part of this feature unless separately specified and reviewed.
- Do not allow one doctor to view another doctor's patient list.
- Apply data minimization and appropriate RLS/server-side authorization.

## One clinic per doctor
Each doctor can manage exactly one clinic profile. The clinic profile includes:
- Clinic name
- Clinic phone number
- Doctor phone number
- Independent visibility toggle for each phone number
- Optional clinic WhatsApp contact
- Address, wilaya, commune, and street
- Google Maps share URL and latitude/longitude when available
- Clinic photos/gallery
- Working hours and closure periods
- Consultation fee and optional service information

Phone visibility:
- The doctor may independently show or hide the clinic phone and doctor phone.
- Hidden numbers must not be returned in public profile responses, not merely hidden visually.
- Keep the stored number available to authorized owners while respecting privacy.
- Do not expose private contact information in logs or public APIs.

## Professional profile
Include doctor's display name, specialty, profile photo, professional biography, experience, languages, credentials and verification status. Credentials must be reviewed by an authorized administrator; a doctor cannot self-approve or self-verify.

## Clinic public profile
Patient-facing profile should clearly present:
- Doctor identity, specialty and verified status
- Clinic name and location
- Publicly enabled phone contacts and optional WhatsApp
- Google Maps directions action
- Working hours
- Consultation fee
- Clinic gallery
- Professional biography and languages
- Verified patient reviews, if the reviews feature is enabled
- A prominent booking action

## Responsive design and interaction
- Wide layouts: persistent sidebar, spacious content area, readable tables and calendar.
- Phone layouts: compact navigation, cards instead of dense tables, large touch targets (approximately 48–56dp), and bottom action areas that do not cover content.
- Maintain Light Glassmorphism palette: background #F8FAF9, primary #10B981, deep emerald #047857, text #17221D, secondary #718078, translucent white surfaces, subtle borders and soft shadows.
- Support RTL/LTR layout mirroring, not just translated strings.
- Provide loading, empty, error, offline and permission-denied states.
- Never display Supabase project URLs, API keys, database connection details, or developer diagnostics in ordinary user screens.

## Implementation sequence
1. Audit the current repository and existing Supabase schema/RLS before coding.
2. Present the Kotlin/Compose project structure and navigation shell.
3. Implement role-isolated dashboard navigation and responsive design system.
4. Implement dashboard, booking requests, appointments, patient management, clinic profile and settings.
5. Integrate repository interfaces with existing Supabase data after schema and security review.
6. Add tests for role access, privacy, booking-mode behavior, overlap prevention, RTL/LTR and responsive layouts.
7. Report exactly what was implemented and tested. Do not claim a feature is complete without a successful test.

## Explicitly out of scope for this specification
- Executing Supabase migrations.
- Deleting or destructively changing existing tables/data.
- Adding paid services or requiring billing/payment cards.
- Replacing the native Android application with a React web application.
