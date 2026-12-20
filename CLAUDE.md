# CLAUDE.md

Guidance for Claude when working in this project.
**Keep this file current:** whenever a change affects anything described here (features, routes, tables, setup, conventions, status), update it in the same piece of work and add a line to the change log. Update `README.md` too when it is about setup, pages, routes or files.

## What Koderz is
A beginner web-development learning platform: HTML/CSS/JavaScript lessons, a 2D coding game (Beeline), auto-checked code challenges, a sandboxed playground, server-graded quizzes, a student dashboard with XP and badges, printable certificates and an admin panel.

**Stack:** plain HTML + CSS + vanilla JS as ES modules (no framework, no build step), Node.js 22+ with Express 5 (CommonJS), Supabase (PostgreSQL, Auth, RLS, Storage). Keep it that way: the owner doesn't want other technologies.

## Commands
- `npm install` installs the packages
- `npm run dev` starts the server with nodemon (it only watches `backend/` and `.env`); `npm start` runs it without
- `npm test` runs the automated tests. Run it after every change.
- App and API: http://localhost:5000 (health check: `/api/health`)
- There is no linter. The project is a git repository (`origin` is on GitHub, under `muhammadahsxn`), meant to be public: the owner commits and pushes by hand. Never put keys, the real Supabase address, personal emails or local paths in a file that git tracks.

## Architecture

```
page (frontend/*.html) -> js/pages/* -> apiRequest() -> Express -> requireAuth -> route -> Supabase
```

| Folder | What belongs there |
|---|---|
| `backend/server.js`, `app.js` | Starting; middleware, route mounting and static files. The tests load `app.js` |
| `backend/config/supabase.js` | The three Supabase clients |
| `backend/middleware/` | `requireAuth`, `requireAdmin`, `errorHandler` |
| `backend/routes/` | One file per address, with the same name: `/api/quizzes` is `quizzes.js`. `admin/index.js` protects everything in `admin/` |
| `backend/utils/` | `HttpError`, `unwrap()`, `validation.js`, `progress.js` (percentages, completed lessons), `quiz.js` (which questions a student gets) |
| `database/migrations/` | Tables, rules, grants (01 to 03) |
| `database/seeds/` | Content (04 to 07) |
| `frontend/js/core/` | Server address, Supabase login, `apiRequest()`, `initPage()`, `logout()` |
| `frontend/js/ui/` | Drawing helpers without page knowledge |
| `frontend/js/features/` | Bigger parts that several pages share |
| `frontend/js/pages/` | One script per page; a folder with `index.js` when it is big (admin, play, playground) |
| `frontend/css/` | `style.css` imports `base/`, `layout/`, `components/`, `pages/`, `responsive.css` |
| `docs/screenshots/` | Pictures for the README. Its own README lists the names |
| `tests/` | `api.test.js`, `project.test.js`, and the pretend Supabase in `helpers/` |

Imports go one way: pages > features > ui and core. `core/page.js` and `ui/sidebar.js` are the only place where core and ui need each other. The full API table is in `README.md`.

**Words:** a quiz question is called an *exercise* in the database, in the admin API and in the admin scripts. Students see *quizzes* (`quizzes.html`, `/api/quizzes`). Don't mix in a third word.

## Setup
- `.env` lives in the root; `.env.example` is the template. Needs `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SECRET_KEY` (or the older `SUPABASE_SERVICE_ROLE_KEY`). Optional: `PORT`, `CLIENT_ORIGIN`.
- Never print, log or commit `.env` values. The secret key is backend only.
- The project URL and publishable key are only in `.env`. The browser gets them from the public `GET /api/config` (in `app.js`), which must never send the secret key.
- The frontend calls the API on its own address, so any `PORT` or domain works. Only Live Server (port 5500) is pointed at `localhost:5000`, in `frontend/js/core/address.js`.
- The owner runs SQL by hand in the Supabase SQL Editor, in the order of the numbers. `04` skips a course that already has lessons, so it goes before `05` and `06`.
- Password reset needs `http://localhost:5000/**` (and any real domain) in Supabase > Authentication > URL Configuration > Redirect URLs. Supabase's built-in email only reaches members of the Supabase organization, a few per hour; real users need custom SMTP.
- Make an admin: `update public.profiles set role = 'admin' where email = '...';`

## How to add something

**A lesson, question, challenge, level or template:** on the admin page. To ship it with the project, add it to a new seed file, such as `database/seeds/08_...sql`, that skips rows that exist. Don't edit a seed that the owner already ran: it would not change their data.

**A database change:** a new file in `database/migrations/` with the next free number (the numbers are shared with the seeds, so 08 comes next).
1. Make it safe to run twice: `create table if not exists`, `drop policy if exists` before `create policy`.
2. A new table needs RLS, policies **and** explicit `grant`s, also in `fix-permissions.sql`. Newer Supabase projects grant nothing by default.
3. Add the table to `MIGRATIONS` in `errorHandler.js`, so that the error message names the right file.
4. Add it to `tests/helpers/fake-supabase.js` (table and `USER_RIGHTS`) and to the list in `README.md`.

**An API route:** a file in `backend/routes/` named after the address, mounted in `app.js`.
1. Start with `router.use(requireAuth)`. An admin route goes in `routes/admin/` and is mounted in its `index.js`, which adds both checks.
2. Read input with the helpers in `validation.js`, get data with `unwrap(await req.db.from(...))`.
3. Simple list/add/edit/delete: use `createCrudRouter()` from `routes/admin/crudRouter.js`.
4. Add it to `STUDENT_ROUTES` or `ADMIN_ROUTES` in `tests/api.test.js` (that tests 401 and 403), write a test, and add it to the README.

**A page:** copy a small one, such as `certificate.html`.
1. Keep the script order: `js/skeleton.js`, the Supabase CDN, then one `<script type="module" src="js/pages/<name>.js">`.
2. The page script has `async function start()` with `initPage({ active, requireLogin, adminOnly })`, and calls `start()` at the end.
3. Put a shape for it in `SKELETONS` and `data-skeleton` in the HTML.
4. Its button goes in the lists in `ui/sidebar.js`. Change the 10 (`layout/shell.css`) and the 8 (`responsive.css`) that size the buttons.
5. Its styles go in `css/pages/<name>.css`, imported in `style.css`.

## Conventions
**Backend**
- `req.db` acts as the logged-in user, so RLS applies. Use it by default.
- `supabaseAdmin` skips RLS. Use it only for what students must not do directly (answer keys, saving scores, admin totals).
- Throw `new HttpError(status, message)` for expected errors; the message is shown to the user. Everything else becomes a general 500.
- `unwrap(result)` returns the data of a Supabase result or throws its error. Never ignore `error`.
- Express 5 forwards async errors, so routes need no try/catch.

**Frontend**
- Modules share nothing by accident: export it and import it. The only globals are `window.supabase` (CDN) and `window.skeletons`.
- Call the API through `apiRequest()`. Pass all dynamic text through `escapeHTML()`.
- No inline `onclick` or `style` for fixed things; use a listener in the page script and a CSS class.
- **Loading:** put `data-skeleton="kind"` on the element that waits for data; `skeleton.js` fills it with grey shapes. It is a normal script, not a module, so that the shapes show at once. The page script replaces them. Call `window.skeletons.clear()` when loading fails and some elements would stay grey. Don't write "Loading..." texts. When a page's layout changes, change its shape too.
- Never use the browser's `alert()`, `confirm()` or `prompt()`. Use `await confirmDialog({ title, text, confirmLabel, danger })` and `await promptDialog({ title, value })` from `ui/dialogs.js`, and `showToast()` for messages. Student code in the sandboxed iframes may still use `alert()`.

**CSS**
- Use the variables in `base/tokens.css` for colors, radius and fonts.
- The import order in `style.css` matters: skeleton, utilities and responsive come last on purpose. All rules for small screens are in `responsive.css`, from wide to narrow.

**Files and comments**
- File names: pages and frontend scripts `kebab-case`, backend helpers `camelCase`. 4 spaces, double quotes, semicolons.
- Every file starts with a comment in plain words that says what it is for. Other comments explain why, not what.

## Game, challenges and rewards
- **Learning content lives in the database, not in the code** (owner's wish): lessons, quiz questions, `challenges`, `game_levels` and `playground_templates`. All are edited on the admin page. Only the rules stay in code: the game engine and its commands, XP and badges.
- `/api/content/*` is public, because these pages work without an account. `pages/admin/content-types.js` describes the three admin forms in `CONTENT`; `routes/admin/content.js` checks them.
- **Beeline** (`play.html`): the rules are in `features/game-engine.js` (no drawing, so the tests can load it), running a program in `features/game-runner.js`, and `pages/play/` has the page, the canvas (`garden.js`) and the sound. `simulateGarden()` is copied as text into a Web Worker inside a sandboxed iframe, so it must not use anything outside itself. Stars come from the number of building blocks, see `par`.
- **Challenges** (`challenges.html`): `features/challenge-runner.js` builds the page and runs the checks. A check is `{ text, test }`; the test is a JavaScript expression, or lines ending in `return`, stored as text.
- Never change or reuse an `id` of a level or challenge; saved stars point to it (`game-3`, `challenge-12`). Each has a `solution`: the Test button on the admin page checks that it passes and that the starter code does not.
- **Stars:** `features/practice.js` saves them in the browser and, when logged in, through `/api/practice`. The browser reports them, so nothing important may depend on them. The server only accepts stars for items that exist.
- **XP, level, streak, badges:** `features/rewards.js` calculates them from real activity. Nothing is stored.
- **Certificates:** the server decides (`certificate_date` in `/api/dashboard`): every lesson of the course plus 70% on its quiz.
- **Editor:** `setupEditor(textarea, "html" | "css" | "js")` in `features/code-editor.js`. Change its text with `setEditorValue()`, or the colours don't update.
- **Playground** projects are kept in localStorage only. The first template is the starting page, and Reset goes back to it.
- **Profile pictures:** `pages/profile.js` crops the chosen image to a 400px JPEG, and `PUT /api/profile/avatar` stores it in the public Supabase Storage bucket `avatars` (`<user id>/<time>.jpg`). The server creates the bucket at the first upload and deletes the old picture. The bucket has no policies on purpose: only the server writes to it.
- **Playground layout:** HTML, CSS and JS are tabs (`showTab()` in `pages/playground/layout.js`), one visible at a time. Up to 800px wide, Output is a fourth tab and Run opens it; above that it sits beside the code with a divider to drag. The console folds, and its bar shows the newest message or the error. Tab, text size, divider and console state are kept in localStorage (`koderz-playground-*`). Line numbers are an option of `setupEditor()` that only the playground uses. The game and challenge pages share `.editor-panel`, `.output-wrap` and `.code-wrap`, so check them after a style change.

## Design
Follows the owner's inspiration image: a cream window on a mint page, a round-icon side bar, large DM Sans headings and pastel cards.
- Every app page is `.shell` > `<nav id="sidebar">` + `<main class="main">`. `renderSidebar()` in `ui/sidebar.js` fills the nav; below 800px it becomes a bottom bar without Log out, which is on the profile page there. The dashboard adds a right panel, `.rail`.
- One color per course: HTML pink, CSS lavender, JavaScript peach, anything else mint. Use `courseTone(slug)` and `courseIcon(slug)`.
- `.card-progress` with `--pct` shows progress as the darker part of the card.
- Side bar buttons take their size from `--side-size`, so that 10 fit on a low screen and 8 on a phone. The 10 is in `layout/shell.css`, the 8 in `responsive.css`.
- Card grids use `grid-auto-rows: 1fr`, so all cards in a grid are equally tall. `.pills` wrap to a new line.
- Icons are inline SVG from `icon(name)` in `ui/icons.js`; add new ones to `ICONS`.
- Show only real data. No invented ratings, student counts or reviews.
- Keep the landing page short: hero, four cards, footer.

**Lesson levels:** `lesson_order` sets the level: 1-99 Beginner, 100-199 Intermediate, 200+ Advanced (`LEVELS` and `groupByLevel()` in `ui/courses.js`). Titles are unique per course, because the seed files use them to skip lessons that exist.

**Lesson examples** run in the sandboxed iframe: no localStorage, no form sending, no files from outside. Check that a new example runs without errors there.

**Lesson content:** blank line = new paragraph, `## Heading`, `- bullet`, backticks for inline code.

## Security rules to preserve
- `reset-password.html` works only after a reset link (`koderz-recovery` in sessionStorage, set in `core/supabase.js`). `forgot-password.html` never says whether an email has an account.
- Students never receive `correct_answer` before submitting. `exercises` has no RLS policy and no grant for `authenticated`, on purpose.
- `challenges`, `game_levels` and `playground_templates` have no RLS policies and no grants for `authenticated`, on purpose: only the server reads them. `routes/content.js` must never send `solution`. The checks do reach the browser, because they run there.
- Only the server inserts `quiz_attempts`. It also decides which 15 questions a student gets (`pickQuestions()`), and grades exactly those. Never grade a set that the browser chose.
- Users can update only `full_name` and `avatar_url` on their profile, never `role`.
- Admin routes need both `requireAuth` and `requireAdmin`.
- All student code (playground, challenges, game) runs in an iframe with `sandbox="allow-scripts"` (the playground and lesson examples add `allow-modals`), never `allow-same-origin`.

## Testing
- `npm test` starts the real app with the pretend Supabase of `tests/helpers/`. It enforces the same rights as RLS and the grants, so a route that uses the wrong client fails. It never touches the real database.
- `project.test.js` checks links, imports, the style imports, the iframe sandboxes, and that every game level of the seed can be solved.
- Not covered: clicking in a browser, and the real Supabase. Check changed pages by hand, at 1366 and 375 px wide, also while loading and when loading fails.
- Never test by changing the owner's real data.

## Gotchas
- The frontend scripts are modules because of `frontend/js/package.json`. Browsers ignore it; Node needs it for the tests.
- A module runs once per page, after the HTML is parsed. Importing `pages/play/garden.js`, `pages/playground/*` or `core/supabase.js` has effects right away, because they look up elements or read the address.
- `core/supabase.js` waits for `/api/config` with a top-level `await`, so every page script starts after that answer. If it fails, a made-up address lets the pages start and show their own errors. The login forms have `method="post"` so that a password never ends up in the address when someone submits before the script is ready.
- `exercises.html` and `lessons.html` are now `quizzes.html` and `lesson.html`.
- The localStorage keys (`koderz-*`) hold the students' saved work. Never rename them.
- `PUT /api/profile/avatar` takes the raw JPEG, all other routes take JSON.

## Current status (2026-12-20)
- The owner confirmed that the app works with the real database. Table permissions are fixed.
- The real database has the old `schema.sql` (now 01), `seed.sql` (04) and `practice-content.sql` (03 and 07).
- **Open:** `02_practice_progress.sql`, `05_harder_lessons.sql` and `06_more_lessons.sql` need to be run in that order, unless the owner has already run the old `features.sql` and `more-lessons.sql`. Running them again is harmless. Until then their lessons and questions are missing, and stars are only saved in the browser.
- With all SQL files: 117 lessons (HTML 30, CSS 39, JavaScript 48) and 84 questions.
- The README has no screenshots yet, only a commented-out table that is ready for them.
- Not tried against the real Supabase yet: a password reset email and a picture upload. Both work with a pretend one.

## Change log
Older lines use the file names of their time.
- **2026-12-20**: Prepared the project for a public GitHub repository: new README, MIT `LICENSE`, wider `.gitignore`, `docs/screenshots/`, and `.env.example` again (it was missing). The Supabase address and publishable key moved out of `core/supabase.js`: the browser now gets them from `GET /api/config`. New: `core/address.js`.
- **2026-12-20**: Beeline shows only the first 40 steps of an endless loop before it explains the problem (it took over half a minute).
- **2026-12-20**: Beeline names a mistyped command ("forwrd is not defined") when it is the only one in the program, instead of asking for a command.
- **2026-12-20**: Reorganized the whole project without changing how it works. Database: numbered `migrations/` and `seeds/`. CSS: 28 small files instead of one. Frontend scripts: ES modules in `core/`, `ui/`, `features/` and `pages/`. Backend: `app.js`, route files named after their address, `routes/admin/`, and shared helpers for repeated code. Renamed `exercises.html` to `quizzes.html` and `lessons.html` to `lesson.html`. Added `npm test`, and rewrote the README and this file. Backup from before: `../koderz-backup-before-reorganize`.
- **2026-12-20**: Added skeleton loaders on every app page instead of "Loading..." texts: `frontend/js/skeleton.js` and section 18 of `style.css`. Fetching data did not change.
- **2026-12-20**: Fixed the double line at the bottom corners of the lesson output box, and made the scroll bar of the example code dark.
- **2026-12-20**: Replaced the six browser pop-ups (delete and save on the admin page, delete and name a project in the playground) with Koderz ones: `confirmDialog()` and `promptDialog()` in `ui.js`.
- **2026-12-20**: Removed the focus ring around the code editors (playground, game, challenges), as the owner asked. Normal form fields keep theirs.
- **2026-12-19**: Made the course cards on the quizzes page lower (170px instead of 290px).
- **2026-12-19**: UI fixes: equal card heights, a side bar that always fits its buttons, profile picture upload instead of a link, admin tabs that wrap, the side bar no longer covering the dashboard panel on tablets, no needless scrolling on short pages, editors no longer cut off on phones.
- **2026-12-19**: Redesigned the playground: HTML, CSS and JS tabs on every screen size, an Output tab on phones, line numbers, text size buttons, a divider to drag, a folding console with links to the JS line of an error, and Ctrl + S to save.
- **2026-12-19**: Moved the 16 challenges, 12 game levels and 7 playground templates (one is the old starting page) from the code to the database: `practice-content.sql`, `/api/content`, `/api/admin/content` and three admin tabs. Removed `challenge-data.js` and `templates.js`; added `challenge-runner.js`, `game-runner.js` and `admin-content.js`. Backup from before: `../koderz-backup-before-content`.
- **2026-12-19**: Added `more-lessons.sql`: 83 lessons and 48 questions, beginner to advanced. Courses and the lesson side bar are grouped by level. A quiz now shows 15 questions picked by the server, with other ones on every try (`backend/utils/quiz.js`).
- **2026-12-19**: Added password reset: "Forgot password?" on login, `forgot-password.html` and `reset-password.html`, all through Supabase Auth.
- **2026-12-19**: Added the Beeline game (12 levels), 16 code challenges, highlighted editor, playground templates, projects and download, XP, levels, streaks, badges, certificates, 9 lessons, 18 harder questions and question editing for admins. New: `features.sql`, `/api/practice`, `PUT /api/admin/exercises/:id`. Opening a lesson example no longer overwrites playground code. Backup from before: `../koderz-backup-before-features`.
- **2026-12-19**: Missing table permissions (42501) now return a 503 that names `fix-permissions.sql` instead of the generic server error.
- **2026-12-19**: Redesigned every page to match the owner's inspiration image and cut the landing page down. The dashboard API now also returns `activity` and each course's `upcoming` lessons; the course API returns `question_count`. Added a 404 page. Fixed: API address hard-coded to port 5000, profile picture missing from the navigation, "Take quiz" shown for courses without questions, quiz attempt counts stopping at 20, and account-check failures shown as "Admins only". A copy from before the redesign is in `../koderz-backup-before-redesign`.
- **2026-12-19**: Added this file. Restored `.env.example`. Added the missing table grants to `schema.sql` and as `fix-permissions.sql`; noted it in the README.
