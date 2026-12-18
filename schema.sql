-- O/L STUDY HUB schema. Run in Supabase SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', school_name text, grade int check (grade in (10,11)), exam_year int,
 preferred_language text default 'si', timezone text default 'Asia/Colombo', onboarding jsonb not null default '{}'::jsonb,
 avatar_url text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.subjects (
 id uuid primary key default gen_random_uuid(), grade int check(grade in (10,11)), name_si text not null, name_en text,
 icon text, sort_order int default 0, is_published boolean default false, created_at timestamptz default now()
);
create table if not exists public.lessons (
 id uuid primary key default gen_random_uuid(), subject_id uuid not null references public.subjects(id) on delete cascade,
 term int check(term between 1 and 3), lesson_number int, title_si text not null, title_en text, description text,
 language text default 'si', sort_order int default 0, is_published boolean default false, created_at timestamptz default now()
);
create table if not exists public.lesson_resources (
 id uuid primary key default gen_random_uuid(), lesson_id uuid not null references public.lessons(id) on delete cascade,
 resource_type text not null check(resource_type in ('video','note','past_paper','model_paper','practice','other')),
 title text not null, url text, storage_path text, language text default 'si', created_at timestamptz default now()
);
create table if not exists public.student_timetables (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 title text default 'My timetable', active boolean default true, settings jsonb default '{}'::jsonb, created_at timestamptz default now(), updated_at timestamptz default now()
);
create table if not exists public.timetable_activities (
 id uuid primary key default gen_random_uuid(), timetable_id uuid not null references public.student_timetables(id) on delete cascade,
 user_id uuid not null references auth.users(id) on delete cascade, subject_id uuid references public.subjects(id) on delete set null,
 title text not null, activity_date date, day_of_week int check(day_of_week between 0 and 6), start_time time not null, end_time time not null,
 activity_type text default 'study', completed boolean default false, created_at timestamptz default now(), check(end_time>start_time)
);
create table if not exists public.daily_tasks (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 subject_id uuid references public.subjects(id) on delete set null, lesson_id uuid references public.lessons(id) on delete set null,
 title text not null, task_date date not null default current_date, start_time time, end_time time, expected_minutes int,
 status text not null default 'pending' check(status in ('pending','completed','rescheduled','skipped')),
 completed_at timestamptz, created_at timestamptz default now(), updated_at timestamptz default now()
);
create table if not exists public.task_completions (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 task_id uuid not null references public.daily_tasks(id) on delete cascade, xp_awarded int default 10, stars_awarded int default 1, completed_at timestamptz default now(), unique(task_id)
);
create table if not exists public.study_sessions (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 subject_id uuid references public.subjects(id) on delete set null, lesson_id uuid references public.lessons(id) on delete set null,
 started_at timestamptz not null, ended_at timestamptz, duration_seconds int default 0, session_type text default 'focus', created_at timestamptz default now()
);
create table if not exists public.study_goals (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 period text check(period in ('daily','weekly')), target_minutes int not null, start_date date not null, end_date date, created_at timestamptz default now()
);
create table if not exists public.student_progress (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 subject_id uuid references public.subjects(id) on delete cascade, lessons_completed int default 0, study_minutes int default 0,
 updated_at timestamptz default now(), unique(user_id,subject_id)
);
create table if not exists public.student_rewards (
 user_id uuid primary key references auth.users(id) on delete cascade, xp int not null default 0, stars int not null default 0,
 current_streak int not null default 0, longest_streak int not null default 0, updated_at timestamptz default now()
);
create table if not exists public.achievements (
 id uuid primary key default gen_random_uuid(), code text unique not null, title text not null, description text, icon text, xp_reward int default 0
);
create table if not exists public.student_achievements (
 user_id uuid not null references auth.users(id) on delete cascade, achievement_id uuid not null references public.achievements(id) on delete cascade,
 earned_at timestamptz default now(), primary key(user_id,achievement_id)
);
create table if not exists public.calendar_events (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 title text not null, description text, starts_at timestamptz not null, ends_at timestamptz, event_type text default 'personal', created_at timestamptz default now()
);
create table if not exists public.bookmarks (
 user_id uuid not null references auth.users(id) on delete cascade, lesson_id uuid not null references public.lessons(id) on delete cascade,
 created_at timestamptz default now(), primary key(user_id,lesson_id)
);
create table if not exists public.personal_notes (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 lesson_id uuid references public.lessons(id) on delete set null, title text not null, content text default '', created_at timestamptz default now(), updated_at timestamptz default now()
);
create table if not exists public.announcements (
 id uuid primary key default gen_random_uuid(), title text not null, body text not null, published boolean default false,
 created_by uuid references auth.users(id) on delete set null, created_at timestamptz default now()
);
create table if not exists public.admin_roles (
 user_id uuid primary key references auth.users(id) on delete cascade, role text not null check(role in ('admin','editor')), created_at timestamptz default now()
);
create index if not exists idx_lessons_subject on public.lessons(subject_id,term,sort_order);
create index if not exists idx_tasks_user_date on public.daily_tasks(user_id,task_date);
create index if not exists idx_activities_user_date on public.timetable_activities(user_id,activity_date);
create index if not exists idx_sessions_user_started on public.study_sessions(user_id,started_at desc);
create index if not exists idx_events_user_start on public.calendar_events(user_id,starts_at);

-- RLS: private student rows are visible only to their owner.
do $$ declare t text; begin
 foreach t in array array['student_timetables','timetable_activities','daily_tasks','task_completions','study_sessions','study_goals','student_progress','student_rewards','student_achievements','calendar_events','bookmarks','personal_notes'] loop
  execute format('alter table public.%I enable row level security',t);
  execute format('drop policy if exists owner_select on public.%I',t);
  execute format('create policy owner_select on public.%I for select to authenticated using (user_id = auth.uid())',t);
  execute format('drop policy if exists owner_insert on public.%I',t);
  execute format('create policy owner_insert on public.%I for insert to authenticated with check (user_id = auth.uid())',t);
  execute format('drop policy if exists owner_update on public.%I',t);
  execute format('create policy owner_update on public.%I for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid())',t);
  execute format('drop policy if exists owner_delete on public.%I',t);
  execute format('create policy owner_delete on public.%I for delete to authenticated using (user_id = auth.uid())',t);
 end loop;
end $$;
alter table public.profiles enable row level security;
create policy profile_owner_select on public.profiles for select to authenticated using (id=auth.uid());
create policy profile_owner_insert on public.profiles for insert to authenticated with check (id=auth.uid());
create policy profile_owner_update on public.profiles for update to authenticated using (id=auth.uid()) with check (id=auth.uid());
alter table public.subjects enable row level security;
alter table public.lessons enable row level security;
alter table public.lesson_resources enable row level security;
alter table public.announcements enable row level security;
alter table public.admin_roles enable row level security;
create policy "published subjects readable" on public.subjects for select to anon,authenticated using (is_published=true);
create policy "published lessons readable" on public.lessons for select to anon,authenticated using (is_published=true);
create policy "published resources readable" on public.lesson_resources for select to anon,authenticated using (exists(select 1 from public.lessons l where l.id=lesson_id and l.is_published=true));
create policy "published announcements readable" on public.announcements for select to anon,authenticated using (published=true);
create policy "users read own admin role" on public.admin_roles for select to authenticated using (user_id=auth.uid());
-- IMPORTANT: provision the first admin manually using the Supabase SQL editor. Never expose service role keys in browser code.

-- Admin helper and content-management policies.
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$
 select exists(select 1 from public.admin_roles where user_id=auth.uid() and role in ('admin','editor'));
$$;
create policy "admins manage subjects" on public.subjects for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admins manage lessons" on public.lessons for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admins manage resources" on public.lesson_resources for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admins manage announcements" on public.announcements for all to authenticated using (public.is_admin()) with check (public.is_admin());
