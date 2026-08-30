-- ============================================================
-- NextGen AR/VR Club — Supabase schema
-- Run this once in your Supabase project's SQL Editor
-- (Dashboard → SQL Editor → New query → paste this whole file → Run)
-- ============================================================

-- ---------- MEMBERS (public directory) ----------
create table members (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text,
  roll_number text,
  role text,
  rank text default 'active',            -- faculty | core | active | alumni
  domain text,
  branch text,
  year text,
  bio text,
  photo_url text,
  linkedin_url text,
  github_url text,
  website_url text,
  created_at timestamptz default now()
);

-- ---------- APPLICATIONS (Join Club form) ----------
create table applications (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  roll_number text not null,
  branch text,
  year text,
  email text not null,
  phone text,
  domains text[] default '{}',
  motivation text,
  prior_experience text,
  portfolio_url text,
  status text default 'pending',         -- pending | approved | rejected
  submitted_at timestamptz default now()
);

-- ---------- EVENTS ----------
create table events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  type text default 'workshop',          -- workshop | hackathon | esports
  description text,
  event_date timestamptz,
  location text,
  image_url text,
  total_spots int default 0,
  registration_locked boolean default false,
  volunteering_locked boolean default false,
  feedback_locked boolean default false,
  created_at timestamptz default now()
);

-- ---------- FORM FIELDS (admin's custom form builder) ----------
-- One row per custom field, per event, per form type.
create table form_fields (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events(id) on delete cascade,
  form_type text not null,               -- 'registration' | 'volunteering'
  label text not null,
  field_type text not null default 'text', -- text | number | dropdown | checkbox
  options text[] default '{}',           -- used when field_type = 'dropdown'
  required boolean default true,
  sort_order int default 0
);

-- ---------- REGISTRATIONS / VOLUNTEERING SIGN-UPS ----------
-- full_name, email, roll_number are always collected (used for the
-- duplicate-submission check). Anything the admin added via the form
-- builder is stored in `responses` as {"Field Label": "answer"}.
create table registrations (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references events(id) on delete cascade,
  form_type text not null default 'registration', -- 'registration' | 'volunteering'
  full_name text not null,
  email text not null,
  roll_number text not null,
  responses jsonb not null default '{}',
  submitted_at timestamptz default now(),
  -- Same email AND roll number for the same event+form = blocked at the database level.
  unique (event_id, form_type, email, roll_number)
);

-- ---------- FEEDBACK ----------
create table feedback (
  id uuid primary key default gen_random_uuid(),
  event_id uuid references events(id) on delete cascade,
  event_name text,
  content_rating int,
  organization_rating int,
  mentor_rating int,
  enjoyed text,
  improvements text,
  topic_requests text,
  anonymous boolean default false,
  name text,
  email text,
  submitted_at timestamptz default now()
);

-- ---------- E-SPORTS TEAMS ----------
create table esports_teams (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  tag text,
  captain text,
  matches int default 0,
  wins int default 0,
  kills int default 0,
  placement_pts int default 0,
  kill_pts int default 0
);

-- ---------- CONTACT MESSAGES ----------
create table contact_messages (
  id uuid primary key default gen_random_uuid(),
  name text,
  email text,
  subject text,
  message text,
  submitted_at timestamptz default now()
);

-- ============================================================
-- ROW LEVEL SECURITY
--
-- "authenticated" below means: the ONE shared admin login you'll
-- create in Authentication → Users (see README). There is no other
-- way to become "authenticated" in this project — no sign-up screen
-- exists anywhere in the app. Everyone else (any site visitor) is
-- "anon" and only gets the narrow permissions explicitly granted
-- below (read published data, submit forms).
-- ============================================================

alter table members enable row level security;
alter table applications enable row level security;
alter table events enable row level security;
alter table form_fields enable row level security;
alter table registrations enable row level security;
alter table feedback enable row level security;
alter table esports_teams enable row level security;
alter table contact_messages enable row level security;

-- Members: public read, admin-only write
create policy "members_public_read" on members for select using (true);
create policy "members_admin_write" on members for all
  using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');

-- Events: public read, admin-only write
create policy "events_public_read" on events for select using (true);
create policy "events_admin_write" on events for all
  using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');

-- Form fields: public read (needed to render the public form), admin-only write
create policy "form_fields_public_read" on form_fields for select using (true);
create policy "form_fields_admin_write" on form_fields for all
  using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');

-- Applications: anyone can submit, only admin can read/manage
create policy "applications_public_insert" on applications for insert with check (true);
create policy "applications_admin_manage" on applications for select
  using (auth.role() = 'authenticated');
create policy "applications_admin_update" on applications for update
  using (auth.role() = 'authenticated');
create policy "applications_admin_delete" on applications for delete
  using (auth.role() = 'authenticated');

-- Registrations: anyone can submit, only admin can read/manage
create policy "registrations_public_insert" on registrations for insert with check (true);
create policy "registrations_admin_manage" on registrations for select
  using (auth.role() = 'authenticated');
create policy "registrations_admin_delete" on registrations for delete
  using (auth.role() = 'authenticated');

-- Feedback: anyone can submit, only admin can read/manage
create policy "feedback_public_insert" on feedback for insert with check (true);
create policy "feedback_admin_manage" on feedback for select
  using (auth.role() = 'authenticated');
create policy "feedback_admin_delete" on feedback for delete
  using (auth.role() = 'authenticated');

-- E-sports: public read, admin-only write
create policy "esports_public_read" on esports_teams for select using (true);
create policy "esports_admin_write" on esports_teams for all
  using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');

-- Contact messages: anyone can submit, only admin can read/manage
create policy "contact_public_insert" on contact_messages for insert with check (true);
create policy "contact_admin_manage" on contact_messages for select
  using (auth.role() = 'authenticated');
create policy "contact_admin_delete" on contact_messages for delete
  using (auth.role() = 'authenticated');