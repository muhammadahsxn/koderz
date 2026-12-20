# Koderz

**Learn. Code. Build.** A web-development learning platform for beginners.

![Node.js 22+](https://img.shields.io/badge/Node.js-22%2B-339933)
![Express 5](https://img.shields.io/badge/Express-5-000000)
![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E)
![License: MIT](https://img.shields.io/badge/License-MIT-blue)

Koderz teaches HTML, CSS and JavaScript in the browser. Students read short lessons, try the code right away, solve challenges that are checked automatically, fly a bee through a coding game and take quizzes. Admins manage all of the content from the website.

It is a full-stack project built without a frontend framework or a build step: plain HTML, CSS and JavaScript, a Node.js and Express API, and a Supabase (PostgreSQL) database.

- [Features](#features)
- [Screenshots](#screenshots)
- [Tech stack](#tech-stack)
- [Getting started](#getting-started)
- [Tests](#tests)
- [Project structure](#project-structure)
- [How it works](#how-it-works)
- [Security](#security)
- [API overview](#api-overview)
- [Troubleshooting](#troubleshooting)
- [Roadmap](#roadmap)
- [Author](#author)

## Features

**For students**
- **117 lessons** in three courses (HTML 30, CSS 39, JavaScript 48), from beginner to advanced. Each has a live example.
- **Playground** with HTML, CSS and JavaScript tabs, a console, templates, saved projects and download as one file.
- **16 code challenges** that check the code automatically.
- **Beeline**, a 2D game with 12 levels: write JavaScript to fly a bee to every flower.
- **Quizzes** of 15 questions, picked from 84 and graded on the server. Every new try brings other questions.
- **Dashboard** with progress, an activity chart, XP, levels, streaks and badges.
- **Certificates** to print, for every lesson of a course plus 70% on its quiz.
- **Account** with sign-up, login, password reset and a profile picture.

The playground, the challenges and the game also work without an account.

**For admins**
- Add, edit and delete lessons, quiz questions, challenges, game levels and playground templates.
- Test a challenge or a level with one click before saving it.
- See the totals, and every user with their progress.

## Screenshots

_Screenshots are coming soon._

<!--
To add them: save the pictures in docs/screenshots/ with the names below, then
delete the "coming soon" line above and these two comment markers.

| Dashboard | Lesson |
|---|---|
| ![Dashboard with progress, XP and badges](docs/screenshots/dashboard.png) | ![A lesson with a live example](docs/screenshots/lesson.png) |

| Playground | Beeline, the coding game |
|---|---|
| ![Playground with code tabs and output](docs/screenshots/playground.png) | ![Beeline level with a bee and flowers](docs/screenshots/beeline.png) |

| Code challenge | Admin page |
|---|---|
| ![A challenge with its automatic checks](docs/screenshots/challenge.png) | ![Admin page for editing content](docs/screenshots/admin.png) |
-->

## Tech stack

| Part | Technology |
|---|---|
| Frontend | HTML, CSS, vanilla JavaScript (ES modules) |
| Backend | Node.js 22 or newer, Express 5 |
| Database and login | Supabase: PostgreSQL, Auth, Row Level Security, Storage |
| Tests | The test runner that is built into Node.js |

## Getting started

You need [Node.js](https://nodejs.org) 22 or newer, [Git](https://git-scm.com) and a free [Supabase](https://supabase.com) account.

### 1. Download the project

```bash
git clone https://github.com/muhammadahsxn/koderz.git
cd koderz
npm install
```

### 2. Create the database

1. Make a new project on [supabase.com](https://supabase.com/dashboard).
2. Open **SQL Editor**.
3. Run files 01 to 07 from the `database` folder, each as a new query, **in the order of the numbers**: paste the whole file and press **Run**.

| File | What it does |
|---|---|
| `migrations/01_core_tables.sql` | Profiles, courses, lessons, quiz questions, progress and quiz results, with their security rules |
| `migrations/02_practice_progress.sql` | Stars from the game and the challenges |
| `migrations/03_practice_content_tables.sql` | Tables for challenges, game levels and templates |
| `seeds/04_first_lessons.sql` | 3 courses, 25 lessons, 18 questions |
| `seeds/05_harder_lessons.sql` | 9 lessons, 18 questions |
| `seeds/06_more_lessons.sql` | 83 lessons, 48 questions. Shows the totals at the end |
| `seeds/07_practice_content.sql` | 16 challenges, 12 game levels, 7 templates. Shows the totals at the end |
| `fix-permissions.sql` | Only for the error "permission denied for table" |

**Migrations** build the tables and **seeds** fill them. Every file can be run again without losing student progress or your own edits. Content that you deleted on the admin page can come back when you run a seed again.

The order matters: `04_first_lessons.sql` skips a course that already has lessons.

### 3. Fill in the settings

Copy `.env.example` to a new file named `.env` in the same folder:

```bash
cp .env.example .env
```

Then open `.env` and fill in your own values. You find them in Supabase under **Project Settings > API Keys**.

| Setting | What it is |
|---|---|
| `SUPABASE_URL` | Address of your Supabase project |
| `SUPABASE_PUBLISHABLE_KEY` | Public key (`sb_publishable_...`) |
| `SUPABASE_SECRET_KEY` | Secret key (`sb_secret_...`, or the older `service_role` key) |
| `PORT` | Port of the server. Optional, 5000 if you leave it out |
| `CLIENT_ORIGIN` | Other addresses that may call the API, separated by commas. Optional |

> The secret key skips all database rules. Keep it **only** in `.env` and never commit it.

### 4. Set up the emails

In Supabase, open **Authentication > URL Configuration**. Set the Site URL to `http://localhost:5000` and add `http://localhost:5000/**` to the Redirect URLs. The password reset link needs this. Add your real address too when you publish the site.

The built-in email of Supabase only reaches members of your Supabase organization, a few times per hour. Set up custom SMTP before real users sign up.

### 5. Start Koderz

```bash
npm start
```

Open <http://localhost:5000>. The same server delivers the pages and the API. While you work on the code, use `npm run dev` instead: it restarts the server when a backend file changes.

### 6. Make yourself an admin

Sign up in Koderz, then run this in the SQL Editor with your own address:

```sql
update public.profiles set role = 'admin' where email = 'you@example.com';
```

Reload the page. An **Admin** button appears in the side bar.

## Tests

```bash
npm test
```

The tests take a few seconds. They start the real server with a pretend database in memory, so they need no internet and **never touch your real data**. They check:

- every API route, with right and wrong input;
- that visitors get 401 and students get 403 on every admin route;
- that quiz answers and solutions never reach a student;
- that every page, script and stylesheet points to files that exist;
- that every game level in the seed file can be solved with three stars.

The tests don't cover clicking through the pages, or the real Supabase project. Check those by hand after a big change.

## Project structure

```
koderz/
├── backend/
│   ├── server.js             starts the server
│   ├── app.js                the Express app: API routes, then the frontend
│   ├── config/supabase.js    the three Supabase clients
│   ├── middleware/           requireAuth, requireAdmin, errorHandler
│   ├── routes/               one file per address: /api/courses is courses.js
│   │   └── admin/            everything under /api/admin
│   └── utils/                validation, errors, database, progress and quiz helpers
├── database/
│   ├── migrations/           01 to 03: tables and security rules
│   ├── seeds/                04 to 07: lessons, questions, challenges, levels
│   └── fix-permissions.sql   repair tool
├── frontend/
│   ├── *.html                one file per page
│   ├── css/
│   │   ├── style.css         loads all other stylesheets, in order
│   │   ├── base/             colours, plain elements, helper classes
│   │   ├── layout/           window, side bar, main column
│   │   ├── components/       buttons, cards, code editor, pop-ups and more
│   │   ├── pages/            styles of one page
│   │   └── responsive.css    smaller screens
│   └── js/
│       ├── skeleton.js       grey shapes while a page loads
│       ├── core/             Supabase login, API calls, page start-up
│       ├── ui/               side bar, icons, pop-ups, messages, HTML helpers
│       ├── features/         code editor, game rules, challenge checks, rewards
│       └── pages/            one script or folder per page
├── docs/screenshots/         pictures for this README
├── tests/                    automated tests and their pretend database
├── .env.example              template for your settings
├── CLAUDE.md                 working notes for the code
├── LICENSE                   MIT
└── package.json
```

### Pages

| Page | What it shows | Login |
|---|---|---|
| `index.html` | Landing page | |
| `login.html`, `signup.html` | Log in, make an account | |
| `forgot-password.html`, `reset-password.html` | Ask for a reset link, choose a new password | |
| `dashboard.html` | Progress, activity, badges, next lessons | Yes |
| `courses.html` | All courses, or one with `?id=` | Yes |
| `lesson.html?id=` | One lesson with its example | Yes |
| `quizzes.html` | All quizzes, or one with `?course=` | Yes |
| `challenges.html` | All challenges, or one with `?id=` | |
| `play.html` | Beeline, the coding game | |
| `playground.html` | Free coding | |
| `certificate.html?course=` | Certificate to print | Yes |
| `profile.html` | Name and picture | Yes |
| `admin.html` | Content, users and totals | Admin |

## How it works

**A request, step by step**

1. A page calls `apiRequest("/courses")`, which adds the student's login token.
2. `requireAuth` on the server checks the token with Supabase.
3. The route asks the database **as that student**, so the database rules (RLS) decide which rows come back.
4. The answer is JSON, and the page shows it.

**Login** is handled completely by Supabase Auth. A database trigger makes a row in `profiles` for each new account. Passwords never touch the Koderz tables.

**Student code** never reaches the server. It runs in the browser, in a locked `<iframe>` that cannot reach Koderz, the login or other pages. Game programs also run in a Web Worker, so an endless loop can't freeze the page.

**Lesson levels** follow from the order number: 1 to 99 is Beginner, 100 to 199 is Intermediate, and 200 or more is Advanced.

**Lesson text** uses a tiny format: an empty line starts a paragraph, `## ` makes a heading, `- ` a bullet, and backticks mark code.

**XP** is 10 per lesson, up to 50 per course for the best quiz score, and 5 per star.

## Security

| Risk | Protection |
|---|---|
| A student calls an admin address directly | `requireAdmin` answers 403, and the database rules also refuse |
| A student looks for quiz answers | The database gives them no access to the table. Only the server reads it |
| A student invents a quiz score | The server picks the questions, grades them and saves the result |
| A student makes themselves admin | The database only lets them change their name and picture |
| A student opens someone else's progress | Row Level Security only returns their own rows |
| Harmful code in the playground | It runs in an iframe without access to the site |
| Harmful text in a name or lesson | All text goes through `escapeHTML()` before it is shown |

Roles are checked twice: by the server (`requireAdmin`) and by the Row Level Security rules in the database.

**Keys** live only in `.env`, which `.gitignore` keeps out of the repository. The browser gets the project address and the *publishable* key from `/api/config`; Supabase made that key to be public. The *secret* key never leaves the server.

The stars of the game and the challenges are reported by the browser, so they can be faked. They only count for XP and badges, never for quizzes or certificates.

## API overview

Send the login token as `Authorization: Bearer <token>`. Errors look like `{ "message": "Lesson not found." }`.

**Public, no token needed**

| Method | Route | Purpose |
|---|---|---|
| GET | `/api/health` | Is the server running? |
| GET | `/api/config` | Supabase address and public key, for the login |
| GET | `/api/content/challenges` | All challenges |
| GET | `/api/content/challenges/:id` | One challenge with its checks |
| GET | `/api/content/game-levels` | All game levels |
| GET | `/api/content/templates` | All playground templates |

**Students**

| Method | Route | Purpose |
|---|---|---|
| GET, PUT | `/api/profile/me` | Own profile, change name `{ "full_name": "..." }` |
| PUT, DELETE | `/api/profile/avatar` | Save a picture (the body is a JPEG, at most 1 MB), remove it |
| GET | `/api/courses` | All courses with own progress |
| GET | `/api/courses/:id` | One course with its lessons |
| GET | `/api/lessons/:id` | One lesson, with the previous and next one |
| POST, DELETE | `/api/lessons/:id/complete` | Mark as completed, or undo |
| GET | `/api/quizzes/:courseId` | 15 questions, without answers |
| POST | `/api/quizzes/:courseId/submit` | `{ "answers": { "12": "B" } }` gives the score and explanations |
| GET | `/api/quizzes/attempts/me` | Own quiz results |
| GET | `/api/practice` | Own stars |
| PUT | `/api/practice/:itemId` | `{ "stars": 3 }` for an item like `game-1` or `challenge-12` |
| GET | `/api/dashboard` | Everything the dashboard shows |

**Admins**

| Method | Route | Purpose |
|---|---|---|
| GET | `/api/admin/stats` | Totals |
| GET | `/api/admin/users` | All users with their activity |
| GET, POST | `/api/admin/lessons` | List (`?course_id=` filters), add |
| PUT, DELETE | `/api/admin/lessons/:id` | Edit, delete |
| GET, POST | `/api/admin/exercises` | Quiz questions: list, add |
| PUT, DELETE | `/api/admin/exercises/:id` | Edit, delete |
| GET, POST | `/api/admin/content/:type` | `challenges`, `game-levels` or `templates`: list, add |
| PUT, DELETE | `/api/admin/content/:type/:id` | Edit, delete |

## Troubleshooting

| Problem | Solution |
|---|---|
| "Cannot reach the Koderz server" | Start it with `npm run dev` and keep that window open |
| "Missing Supabase environment variables" | `.env` is missing or not filled in, see step 3 |
| "A database table is missing. Run ..." | Run the file that the message names in the SQL Editor |
| "The database is not set up yet", or `permission denied for table` in the server log | Run `database/fix-permissions.sql` |
| Port 5000 is already in use | Close the other server, or set another `PORT` in `.env` |
| Challenges, game or playground templates are empty | Run 03 and 07 |
| Fewer than 117 lessons | Run 05 and then 06 |
| Stars disappear in another browser | Run 02. Without it, stars are only kept in the browser |
| The reset email does not arrive | See step 4. Look in the spam folder too |
| The reset link opens the wrong page | Add the address to the Redirect URLs, see step 4 |
| New users can't log in | They first have to confirm their email. You can turn this off in Supabase under Authentication > Sign In / Providers > Email |
| A page looks old after an update | Reload with Ctrl + F5 |

## Roadmap

- [ ] Mobile app in Flutter that uses the same API
- [ ] Caching, so that lessons and other content load faster
- [ ] Publish the site on a hosting service, with its own email sender
- [ ] Save playground projects in the account, and share them with a link
- [ ] More courses, such as Git, accessibility or TypeScript
- [ ] Automated tests in a real browser

## Author

Made by [muhammadahsxn](https://github.com/muhammadahsxn).

Released under the [MIT License](LICENSE).
