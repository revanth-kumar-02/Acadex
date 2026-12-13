# Class (Acadex)

A focused Android academic productivity hub for a single 2nd-year class, built with **Flutter**, **Riverpod**, **go_router**, **Material 3**, and **Supabase**.

## Features
- **Authentication & Allowlist Access Control**: Email/password sign-in, registration validated against `public.class_allowlist` (college email + roll number), and password reset.
- **Home Feed**: Combined chronological feed of class assignments, notes, and announcements with pull-to-refresh.
- **Assignments**: Browse, search, filter by subject/status, create with optional PDF/DOCX attachment, and view details.
- **Notes Library**: Browse, search, filter by subject, and upload PDF/DOCX/PPTX study materials to private Supabase Storage.
- **Announcements**: Publish class-level announcements (`General Notice`, `Schedule Change`, `Training Session`, `Room Change`, `Important Update`).
- **Event-Driven Notifications**: PostgreSQL triggers fan out notifications to approved classmates with independent per-user read states and Supabase Realtime updates.
- **Profile & Settings**: View class profile, edit name, and switch Light / Dark / System theme with local persistence.

## Setup
1. See [docs/supabase_setup.md](docs/supabase_setup.md) to apply the SQL migrations in `supabase/migrations/`.
2. Copy `.env.example` to `.env` with your `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
3. Run:
   ```bash
   flutter pub get
   flutter run --dart-define-from-file=.env
   ```
