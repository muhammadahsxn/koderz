-- =====================================================================
-- 02 - Practice progress: stars from the Beeline game and the challenges
-- Run after 01. Safe to run again.
-- =====================================================================

-- item_id looks like 'game-3' or 'challenge-12'. One row per (user, item).
create table if not exists public.practice_progress (
    id            bigint generated always as identity primary key,
    user_id       uuid not null references public.profiles (id) on delete cascade,
    item_id       text not null check (item_id ~ '^(game|challenge)-[1-9][0-9]{0,8}$'),
    stars         integer not null check (stars between 1 and 3),
    completed_at  timestamptz not null default now(),
    constraint practice_progress_user_item_unique unique (user_id, item_id)
);

-- A table from an older version only allowed the items 1 to 99.
alter table public.practice_progress drop constraint if exists practice_progress_item_id_check;
alter table public.practice_progress add constraint practice_progress_item_id_check
    check (item_id ~ '^(game|challenge)-[1-9][0-9]{0,8}$');

alter table public.practice_progress enable row level security;

-- Each student sees and saves only their own rows.
drop policy if exists "practice_select_own" on public.practice_progress;
create policy "practice_select_own" on public.practice_progress
    for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists "practice_insert_own" on public.practice_progress;
create policy "practice_insert_own" on public.practice_progress
    for insert to authenticated with check (user_id = (select auth.uid()));

drop policy if exists "practice_update_own" on public.practice_progress;
create policy "practice_update_own" on public.practice_progress
    for update to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid()));

revoke all on public.practice_progress from anon;
grant select, insert, update on public.practice_progress to authenticated;
grant select, insert, update, delete on public.practice_progress to service_role;
