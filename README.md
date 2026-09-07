# NextGen AR/VR — Club Website (Flutter Web + Supabase)

Built exactly to your spec:
- **One shared admin login** (same username/password for all ~12 core team members) — no sign-up screen, no per-person accounts, no "users" database you manage.
- **Reset Password** button inside the admin panel.
- **Fully custom registration & volunteering forms per event** — admin adds whatever fields they want (text/number/dropdown/checkbox).
- **Duplicate-submission blocking** — same email + roll number for the same event/form is rejected automatically, enforced by the database itself.
- **Per-event lock switches** for registration, volunteering, and feedback.
- **Download registrations to Excel** straight from the admin panel.
- **Event & volunteering history lookup** by email + roll number.
- **Free, permanently** — Supabase's free tier (not a trial) covers this comfortably, and unlike the earlier Firebase version, it needs **no credit card at all**, even for the login-checking function.

## File structure

```
nextgen_arvr_web/
├── README.md, pubspec.yaml
├── schema.sql                 # run this once in Supabase — the whole database
├── web/index.html
└── lib/
    ├── main.dart, app.dart
    ├── core/
    │   ├── constants/  → app_constants.dart, supabase_config.dart (put your keys here)
    │   ├── theme/      → colors, text styles, ThemeData
    │   ├── router/     → app_router.dart (admin auth guard lives here)
    │   └── widgets/    → navbar, footer, buttons, cards, badges
    ├── models/         → Member, Application, ClubEvent, FormFieldDef,
    │                     Registration, SessionFeedback, EsportsTeam
    ├── services/
    │   ├── data_service.dart           # every database read/write
    │   ├── admin_auth_service.dart     # the one shared admin login
    │   └── excel_export_service.dart   # builds & downloads .xlsx files
    ├── utils/responsive.dart
    └── features/
        ├── home/, about/, members/, esports/, contact/, join/
        ├── events/
        │   ├── events_screen.dart              # public list, Register/Volunteer buttons
        │   └── event_registration_screen.dart  # the dynamic public form itself
        ├── feedback/
        └── admin/
            ├── admin_login_screen.dart
            ├── admin_shell.dart          # sidebar
            ├── admin_dashboard_screen.dart
            ├── admin_members_screen.dart      # applications + published members
            ├── admin_events_screen.dart       # create events, lock switches
            ├── admin_form_builder_screen.dart # design custom fields per event
            ├── admin_registrations_screen.dart # view + Excel export
            ├── admin_esports_screen.dart
            ├── admin_feedback_screen.dart
            └── admin_settings_screen.dart      # reset password + history lookup
```

## How the shared admin login works

You explicitly didn't want a "users" system — here's exactly what happens instead:

1. You create **one** login in Supabase (step 5 below) — e.g. `admin@nextgenarvr.club` / a password you choose.
2. That's it. Every one of your ~12 admins types that same email + password into the login screen.
3. `schema.sql`'s security rules only allow writes/deletes from whoever is signed in with that one login — enforced by the database itself, not just a hidden button. This is what makes deletes actually reliable, unlike the old site.
4. The **Reset Password** button in Admin Settings changes that one shared password for everyone at once — tell the team the new one afterward.

## How duplicate-submission blocking works

Every registration/volunteering row is required to be unique per `(event, form type, email, roll number)` — this is a database-level constraint (`schema.sql`, the `registrations` table). If someone submits the exact same email **and** roll number for an event they've already signed up for, the database itself refuses the insert, and the form shows "Already submitted." This can't be bypassed by clearing cookies or using a different device, since it's not based on any login or browser state — just the data itself.

## How the custom form builder works

For each event, you (the admin) open **Registration Form** or **Volunteering Form** from the Events tab and add fields one at a time — a label, a type (text / number / dropdown / checkbox), options if it's a dropdown, and whether it's required. The public sign-up page for that event then renders exactly those fields, in order, underneath the three fields every submission always collects (Name, Email, Roll Number).

## One-time setup

1. **Install Flutter** (with web support):
   ```
   flutter config --enable-web
   ```

2. **Get dependencies**:
   ```
   cd nextgen_arvr_web
   flutter pub get
   ```

3. **Create a free Supabase project**: https://supabase.com/dashboard → "New project". No credit card required.

4. **Run the database schema**: open your project → SQL Editor → New query → paste the entire contents of `schema.sql` → Run. This creates every table and every security rule in one shot.

5. **Create the one shared admin login**: in your project → Authentication → Users → "Add user" → enter an email (e.g. `admin@nextgenarvr.club`) and a password. This is the *only* account that will ever exist in this project — that's the "single shared login" you asked for.

6. **Get your API keys**: Project Settings → API. Copy the "Project URL" and the "anon public" key into `lib/core/constants/supabase_config.dart`.

7. **Run it locally**:
   ```
   flutter run -d chrome
   ```
   Log in at `/admin/login` with the email/password from step 5.

8. **Build for deployment**:
   ```
   flutter build web
   ```
   The output in `build/web` is a set of static files — deploy them to any free static host: **Firebase Hosting**, **Netlify**, **Vercel**, **Cloudflare Pages**, or **GitHub Pages** all have permanently free tiers with no card required and work identically for a Flutter web build. Netlify or Cloudflare Pages are the simplest: drag the `build/web` folder into their dashboard, done.

## A note on the "anon key" being public

The Supabase key in `supabase_config.dart` is meant to be public — it ships inside your compiled web app either way. It cannot do anything beyond what `schema.sql`'s security rules explicitly allow (read published data, submit forms, nothing more) unless someone is signed in as the one admin account. This is standard practice for this kind of app, the same way Google Maps or Stripe's publishable keys are also visible in browser code.

## Adding your first data

Log in, then: **Events** → create your first event → set up its Registration/Volunteering form fields → toggle it open. Nothing is pre-seeded — no dummy data, unlike the old site.