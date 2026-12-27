# Sibugay Booking — GitHub Pages + Supabase (clean version)

Walay Muse header/branding. Imo link, imo domain kung gusto nimo.
GitHub Pages = website (libre). Supabase Free = shared booking database ($0).

## A. Supabase setup (one time, ~10 minutes)
1. Sign up at supabase.com and create a new project (Free plan).
   - Pick the region closest to the Philippines (Singapore if offered).
   - Save the database password somewhere safe.
2. Open **SQL Editor**, paste all of `supabase/schema.sql`, and click **Run**.
3. Open **Authentication → Users → Add user**:
   - Email: the staff email (example: `staff@sibugay.example` — use a real email you control)
   - Password: a strong password only staff know
   - Turn ON **Auto Confirm User** if shown.
4. Open **Authentication → Sign In / Providers** (or Settings) and turn OFF
   **Allow new users to sign up**. Guests must not create accounts.
5. Open **SQL Editor** again, paste `supabase/staff-role.sql`,
   replace `staff@example.com` with your staff email, and click **Run**.
6. Open **Project Settings → API** and copy:
   - **Project URL**
   - **publishable** key (`sb_publishable_...`; legacy `anon` public key also works)
   - ⚠ NEVER copy or share the secret key (`sb_secret_...`) or `service_role` key. Never put it in GitHub.
7. Paste the URL and anon key into `config.js` (replace the two PASTE_... values).
   Or send the URL + publishable key to Markos and he will fill it in for you.

## B. GitHub Pages publish
1. Create a new public GitHub repository, example name: `sibugay-booking`.
2. Upload the **contents** of this folder to the repository root:
   `index.html`, `config.js`, `.nojekyll`, `README.md`, `supabase/` folder.
3. Repository **Settings → Pages → Build and deployment**:
   Deploy from a branch → `main` → `/ (root)` → Save.
4. Your link will look like:
   `https://YOUR-USERNAME.github.io/sibugay-booking/`
5. Optional custom domain: **Settings → Pages → Custom domain**,
   then follow GitHub's DNS instructions at your domain registrar.

## C. Test
1. Open your GitHub Pages link and send a test booking.
2. Scroll to **Staff Admin**, sign in with the staff email/password.
3. The test booking should appear as Pending. Change its status, then delete it.
4. Export CSV to check the Excel file.

## Notes
- Guests do not need an account. They can only create a Pending request;
  they cannot see other guests' names or phone numbers.
- Supabase Free projects pause after about 1 week with no activity.
  If bookings stop saving, open the Supabase dashboard and click Resume.
  Regular bookings/staff sign-ins keep it active.
- Free plan has no automatic backups: export CSV regularly.
- Rates, phone number, and Facebook links are edited inside `index.html`
  near the top of the script (`EDIT HERE` section).
