# Supabase database setup

Run the migration file below in the Supabase Dashboard SQL Editor:

- `migrations/20261215160000_initial_schema.sql`

The migration creates:

- `profiles` — profile data linked to `auth.users`.
- `categories` — global default categories and user-owned custom categories.
- `transactions` — income and expense records.
- `receipt_scans` — OCR scan metadata and processing status.
- `transaction_items` — itemized receipt lines.
- `split_assignments` — local split-bill labels and amounts owned by the same user.

## Important

- Run the SQL while logged into the intended Supabase project.
- Do not put a `service_role` key in Flutter or GitHub.
- The Flutter publishable key is only used by the client application.
- RLS is enabled for every application table.
- Split bill is local to the authenticated user; it does not reference other user accounts.

## Manual verification

After running the migration, verify in **Table Editor** that all six tables exist and in **Authentication → Policies** that RLS policies are enabled. Create a test account through the app and confirm that one row is created in `profiles`.
