# Supabase Setup Guide — Class

1. Create a new Supabase project in the Supabase Dashboard.
2. Open the **SQL Editor** and run the migrations in order:
   1. `supabase/migrations/0001_initial_schema.sql`
   2. `supabase/migrations/0002_rls_and_triggers.sql`
   3. `supabase/migrations/0003_storage_buckets.sql`
3. Seed approved 2nd-year students in `public.class_allowlist`:
   ```sql
   INSERT INTO public.class_allowlist (class_id, email, roll_number, role)
   SELECT id, 'student@college.edu', '24CS001', 'student'
   FROM public.classes
   WHERE name = '2nd Year CSE';
   ```
4. Copy `.env.example` to `.env` and fill in `SUPABASE_URL` and `SUPABASE_ANON_KEY`.
5. Run or build the Android app with:
   ```bash
   flutter run --dart-define-from-file=.env
   ```
