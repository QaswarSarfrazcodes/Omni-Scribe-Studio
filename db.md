# db.md — OmniScribe Studio
### Database Schema (Supabase / PostgreSQL)

---

## 1. Entity Relationship Summary

```
profiles (1) ──< projects (many) ──< generated_assets (many, 1 active per project)
                       │
                       └──< refiner_messages (many)
profiles (1) ──< notifications_log (many)
```

---

## 2. Full Schema DDL

```sql
-- ============================================
-- 1. PROFILES
-- ============================================
create table public.profiles (
  id uuid references auth.users not null primary key,
  email text not null,
  full_name text,
  avatar_url text,
  is_admin boolean not null default false,
  default_tone text not null default 'developer', -- 'developer' | 'casual' | 'executive'
  fcm_token text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

create policy "Admins can view all profiles"
  on public.profiles for select
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

-- ============================================
-- 2. PROJECTS
-- ============================================
create table public.projects (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  title text not null,
  video_source_type text not null check (video_source_type in ('camera','upload','youtube_url','tiktok_url')),
  video_url text,
  video_duration_seconds integer,
  status text not null default 'pending' check (status in ('pending','processing','completed','failed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_projects_user_id on public.projects(user_id);
create index idx_projects_status on public.projects(status);

alter table public.projects enable row level security;

create policy "Users manage own projects"
  on public.projects for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Admins view all projects"
  on public.projects for select
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_admin = true));

-- ============================================
-- 3. GENERATED_ASSETS
-- ============================================
create table public.generated_assets (
  id uuid default gen_random_uuid() primary key,
  project_id uuid references public.projects(id) on delete cascade not null,
  blog_markdown text,
  linkedin_post text,
  twitter_thread jsonb,        -- array of strings
  timestamps jsonb,            -- array of {time, title}
  image_prompt text,
  cover_image_url text,
  version integer not null default 1,   -- bumped on each refiner "Accept"
  created_at timestamptz not null default now()
);

create index idx_assets_project_id on public.generated_assets(project_id);

alter table public.generated_assets enable row level security;

create policy "Users manage own assets"
  on public.generated_assets for all
  using (exists (select 1 from public.projects pr where pr.id = project_id and pr.user_id = auth.uid()))
  with check (exists (select 1 from public.projects pr where pr.id = project_id and pr.user_id = auth.uid()));

-- ============================================
-- 4. REFINER_MESSAGES
-- ============================================
create table public.refiner_messages (
  id uuid default gen_random_uuid() primary key,
  project_id uuid references public.projects(id) on delete cascade not null,
  role text not null check (role in ('user','critic','updater')),
  content text not null,
  target_field text check (target_field in ('blog_markdown','linkedin_post','twitter_thread')),
  created_at timestamptz not null default now()
);

create index idx_refiner_project_id on public.refiner_messages(project_id, created_at desc);

alter table public.refiner_messages enable row level security;

create policy "Users manage own refiner history"
  on public.refiner_messages for all
  using (exists (select 1 from public.projects pr where pr.id = project_id and pr.user_id = auth.uid()))
  with check (exists (select 1 from public.projects pr where pr.id = project_id and pr.user_id = auth.uid()));

-- ============================================
-- 5. NOTIFICATIONS_LOG
-- ============================================
create table public.notifications_log (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references public.profiles(id) on delete cascade not null,
  project_id uuid references public.projects(id) on delete set null,
  title text not null,
  body text not null,
  is_read boolean not null default false,
  sent_at timestamptz not null default now()
);

create index idx_notifications_user_id on public.notifications_log(user_id, sent_at desc);

alter table public.notifications_log enable row level security;

create policy "Users manage own notifications"
  on public.notifications_log for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ============================================
-- 6. ADMIN AGGREGATE VIEW (for Admin Dashboard KPIs)
-- ============================================
create view public.admin_daily_stats as
select
  count(distinct p.id) filter (where p.created_at::date = current_date) as generations_today,
  count(distinct p.id) filter (where p.status = 'failed' and p.created_at::date = current_date) as failed_today,
  (select count(*) from public.profiles) as total_users
from public.projects p;

-- ============================================
-- 7. STORAGE BUCKETS
-- ============================================
insert into storage.buckets (id, name, public) values ('videos', 'videos', false);
insert into storage.buckets (id, name, public) values ('covers', 'covers', true);

create policy "Users upload own videos"
  on storage.objects for insert
  with check (bucket_id = 'videos' and auth.uid()::text = (storage.foldername(name))[1]);

create policy "Users read own videos"
  on storage.objects for select
  using (bucket_id = 'videos' and auth.uid()::text = (storage.foldername(name))[1]);

create policy "Public read cover art"
  on storage.objects for select
  using (bucket_id = 'covers');
```

---

## 3. Table Field Reference

### `profiles`
| Field | Type | Notes |
|---|---|---|
| id | uuid PK | = `auth.users.id` |
| email | text | synced from auth on signup trigger |
| is_admin | boolean | gates `/admin/*` routes |
| default_tone | text | applied to future generation prompts |
| fcm_token | text | updated on app launch / token refresh |

### `projects`
| Field | Type | Notes |
|---|---|---|
| status | text | drives Studio/History screen badges |
| video_source_type | text | camera / upload / youtube_url / tiktok_url |

### `generated_assets`
| Field | Type | Notes |
|---|---|---|
| twitter_thread | jsonb | `["tweet 1", "tweet 2", ...]` |
| timestamps | jsonb | `[{"time":"00:00","title":"Intro"}]` |
| version | integer | incremented each time refiner output is accepted, old row kept for history (query `max(version)` for current) |

### `refiner_messages`
| Field | Type | Notes |
|---|---|---|
| role | text | `user` (the request) / `critic` (evaluation) / `updater` (rewritten text) |
| target_field | text | which asset field this refinement targets |

---

## 4. Signup Trigger (auto-create profile row)

```sql
create function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, full_name, avatar_url)
  values (new.id, new.email, new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'avatar_url');
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
```
