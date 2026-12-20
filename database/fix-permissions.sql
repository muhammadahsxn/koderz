-- =====================================================================
-- Repair tool: table permissions (grants)
-- Only needed when the app or the server log shows "permission denied for
-- table ..." (code 42501). Run after 01 to 03. Changes no data, and is safe
-- to run again. The migrations contain the same grants, so keep them in step.
-- =====================================================================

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

-- Practice: students save their own stars (own rows only, RLS).
grant select, insert, update on public.practice_progress to authenticated;
grant select, insert, update, delete on public.practice_progress to service_role;

-- Solutions are in these tables, so only the Express backend may use them.
grant select, insert, update, delete on
    public.challenges, public.game_levels, public.playground_templates
    to service_role;
