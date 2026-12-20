-- =====================================================================
-- 01 - Core tables: profiles, courses, lessons, quizzes and progress
-- Also the indexes, triggers, Row Level Security and permissions.
-- Run in Supabase Dashboard > SQL Editor. Safe to run again.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. TABLES
-- ---------------------------------------------------------------------

-- One profile per Supabase Auth user. Passwords stay inside Supabase Auth.
create table if not exists public.profiles (
    id          uuid primary key references auth.users (id) on delete cascade,
    full_name   text not null default '' check (char_length(full_name) <= 100),
    email       text not null,
    avatar_url  text check (avatar_url is null or char_length(avatar_url) <= 500),
    role        text not null default 'student' check (role in ('student', 'admin')),
    created_at  timestamptz not null default now()
);

-- The three learning tracks: HTML, CSS, JavaScript.
create table if not exists public.courses (
    id            bigint generated always as identity primary key,
    slug          text not null unique,               -- 'html', 'css', 'javascript'
    title         text not null,
    description   text not null default '',
    course_order  integer not null default 0,
    created_at    timestamptz not null default now()
);

-- Individual lessons inside a course.
create table if not exists public.lessons (
    id            bigint generated always as identity primary key,
    course_id     bigint not null references public.courses (id) on delete cascade,
    title         text not null check (char_length(title) between 3 and 150),
    content       text not null,
    code_example  text not null default '',
    lesson_order  integer not null default 1 check (lesson_order > 0),
    created_at    timestamptz not null default now(),
    updated_at    timestamptz not null default now()
);

-- Multiple-choice questions. correct_answer is NEVER readable by students:
-- RLS gives them no SELECT policy, so only the backend (service role) reads it.
create table if not exists public.exercises (
    id              bigint generated always as identity primary key,
    course_id       bigint not null references public.courses (id) on delete cascade,
    question        text not null,
    option_a        text not null,
    option_b        text not null,
    option_c        text not null,
    option_d        text not null,
    correct_answer  char(1) not null check (correct_answer in ('A', 'B', 'C', 'D')),
    explanation     text not null default '',
    created_at      timestamptz not null default now()
);

-- Which lessons a student has completed. One row per (user, lesson).
create table if not exists public.lesson_progress (
    id            bigint generated always as identity primary key,
    user_id       uuid not null references public.profiles (id) on delete cascade,
    lesson_id     bigint not null references public.lessons (id) on delete cascade,
    completed     boolean not null default true,
    completed_at  timestamptz not null default now(),
    constraint lesson_progress_user_lesson_unique unique (user_id, lesson_id)
);

-- Every quiz submission and its score. Only the backend can insert rows,
-- so students cannot fake their own scores.
create table if not exists public.quiz_attempts (
    id               bigint generated always as identity primary key,
    user_id          uuid not null references public.profiles (id) on delete cascade,
    course_id        bigint not null references public.courses (id) on delete cascade,
    score            integer not null check (score >= 0),
    total_questions  integer not null check (total_questions > 0),
    attempted_at     timestamptz not null default now(),
    constraint quiz_attempts_score_le_total check (score <= total_questions)
);


-- If an older version of profiles already existed, make sure the columns
-- the app needs are there.
alter table public.profiles add column if not exists avatar_url text;
alter table public.profiles add column if not exists role text not null default 'student';


-- ---------------------------------------------------------------------
-- 2. INDEXES (speed up the queries the app runs most)
-- ---------------------------------------------------------------------
create index if not exists lessons_course_order_idx   on public.lessons (course_id, lesson_order);
create index if not exists exercises_course_idx       on public.exercises (course_id);
create index if not exists lesson_progress_user_idx   on public.lesson_progress (user_id);
create index if not exists lesson_progress_lesson_idx on public.lesson_progress (lesson_id);
create index if not exists quiz_attempts_user_idx     on public.quiz_attempts (user_id, attempted_at desc);
create index if not exists quiz_attempts_course_idx   on public.quiz_attempts (course_id);


-- ---------------------------------------------------------------------
-- 3. HELPER FUNCTIONS AND TRIGGERS
-- ---------------------------------------------------------------------

-- Returns true when the logged-in user has the admin role.
-- SECURITY DEFINER lets it read profiles without hitting RLS recursion.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1 from public.profiles
        where id = (select auth.uid()) and role = 'admin'
    );
$$;

-- Automatically create a profile when someone signs up through Supabase Auth.
-- full_name comes from the signUp() call's options.data.full_name.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (id, full_name, email)
    values (
        new.id,
        left(coalesce(new.raw_user_meta_data ->> 'full_name', ''), 100),
        new.email
    )
    on conflict (id) do nothing;
    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
    after insert on auth.users
    for each row execute function public.handle_new_user();

-- Keep lessons.updated_at current on every edit.
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

drop trigger if exists lessons_touch_updated_at on public.lessons;
create trigger lessons_touch_updated_at
    before update on public.lessons
    for each row execute function public.touch_updated_at();


-- ---------------------------------------------------------------------
-- 4. ROW LEVEL SECURITY
-- ---------------------------------------------------------------------
alter table public.profiles        enable row level security;
alter table public.courses         enable row level security;
alter table public.lessons         enable row level security;
alter table public.exercises       enable row level security;
alter table public.lesson_progress enable row level security;
alter table public.quiz_attempts   enable row level security;

-- PROFILES: you see your own profile; admins see everyone.
drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin" on public.profiles
    for select to authenticated
    using (id = (select auth.uid()) or (select public.is_admin()));

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles
    for update to authenticated
    using (id = (select auth.uid()))
    with check (id = (select auth.uid()));

-- Students may only change their name and avatar, never their role or email.
revoke update on public.profiles from authenticated, anon;
grant  update (full_name, avatar_url) on public.profiles to authenticated;

-- COURSES and LESSONS: any logged-in user can read; only admins can change.
drop policy if exists "courses_select_authenticated" on public.courses;
create policy "courses_select_authenticated" on public.courses
    for select to authenticated using (true);

drop policy if exists "lessons_select_authenticated" on public.lessons;
create policy "lessons_select_authenticated" on public.lessons
    for select to authenticated using (true);

drop policy if exists "lessons_insert_admin" on public.lessons;
create policy "lessons_insert_admin" on public.lessons
    for insert to authenticated with check ((select public.is_admin()));

drop policy if exists "lessons_update_admin" on public.lessons;
create policy "lessons_update_admin" on public.lessons
    for update to authenticated
    using ((select public.is_admin()))
    with check ((select public.is_admin()));

drop policy if exists "lessons_delete_admin" on public.lessons;
create policy "lessons_delete_admin" on public.lessons
    for delete to authenticated using ((select public.is_admin()));

-- EXERCISES: no policies at all on purpose. Students cannot read answer keys.
-- The Express backend reads and grades them with the service-role key.

-- LESSON PROGRESS: each student manages only their own rows.
drop policy if exists "progress_select_own" on public.lesson_progress;
create policy "progress_select_own" on public.lesson_progress
    for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "progress_insert_own" on public.lesson_progress;
create policy "progress_insert_own" on public.lesson_progress
    for insert to authenticated with check (user_id = (select auth.uid()));

drop policy if exists "progress_update_own" on public.lesson_progress;
create policy "progress_update_own" on public.lesson_progress
    for update to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid()));

drop policy if exists "progress_delete_own" on public.lesson_progress;
create policy "progress_delete_own" on public.lesson_progress
    for delete to authenticated using (user_id = (select auth.uid()));

-- QUIZ ATTEMPTS: students read their own; admins read all.
-- No INSERT policy: only the backend (service role) records scores.
drop policy if exists "attempts_select_own_or_admin" on public.quiz_attempts;
create policy "attempts_select_own_or_admin" on public.quiz_attempts
    for select to authenticated
    using (user_id = (select auth.uid()) or (select public.is_admin()));

-- Nobody who is not logged in can touch any table.
revoke all on public.profiles, public.courses, public.lessons, public.exercises,
              public.lesson_progress, public.quiz_attempts from anon;

-- Table permissions. Newer Supabase projects do not grant these by default.
-- The same grants are in fix-permissions.sql, so keep the two in step.
-- Logged-in users. RLS policies still decide WHICH rows they can touch.
grant usage on schema public to authenticated, service_role;
grant select on public.profiles, public.courses, public.quiz_attempts to authenticated;
grant update (full_name, avatar_url) on public.profiles to authenticated;
grant select, insert, update, delete on public.lessons to authenticated;          -- writes: admins only (RLS)
grant select, insert, update, delete on public.lesson_progress to authenticated;  -- own rows only (RLS)
-- public.exercises is left out on purpose: it holds the quiz answers.

-- The Express backend (secret key).
grant select, insert, update, delete on
    public.profiles, public.courses, public.lessons, public.exercises,
    public.lesson_progress, public.quiz_attempts
    to service_role;

-- Used inside the RLS policies.
grant execute on function public.is_admin() to authenticated, service_role;

-- Only the backend calls these helpers directly.
revoke execute on function public.handle_new_user() from public, anon, authenticated;

-- Create profiles for anyone who signed up before this trigger existed.
insert into public.profiles (id, full_name, email)
select u.id, left(coalesce(u.raw_user_meta_data ->> 'full_name', ''), 100), u.email
from auth.users u
where not exists (select 1 from public.profiles p where p.id = u.id);
