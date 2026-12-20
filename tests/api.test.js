/**
 * Tests of every API route: what students get, what they must never get, and
 * what only admins may do. Run with: npm test
 */
const { test, before, after, beforeEach } = require("node:test");
const assert = require("node:assert/strict");
const fake = require("./helpers/fake-supabase");
const { startServer, stopServer, call } = require("./helpers/server");

const student = { as: "student" };
const admin = { as: "admin" };

// Expected errors are part of the tests, so keep them out of the output
const realConsoleError = console.error;
before(async () => { console.error = () => {}; await startServer(); });
after(async () => { console.error = realConsoleError; await stopServer(); });
beforeEach(() => fake.reset());

const LESSON = { course_id: 1, lesson_order: 4, title: "New lesson", content: "Long enough text.", code_example: "" };
const QUESTION = { course_id: 1, question: "What is it?", option_a: "1", option_b: "2", option_c: "3", option_d: "4", correct_answer: "b", explanation: "" };
const CONTENT = {
    challenges: { language: "js", difficulty: 1, title: "Add two", task: "Write an add function.", checks: [{ text: "Adds", test: "add(1, 2) === 3" }], sort_order: 20 },
    "game-levels": { title: "Second", goal: "Reach the flower.", start_x: 0, start_y: 0, direction: 1, par: 3, maps: [[".1"]], sort_order: 20 },
    templates: { name: "Empty page", tone: "other", html: "<p>Hi</p>", sort_order: 20 }
};

const STUDENT_ROUTES = [
    ["GET", "/api/profile/me"], ["PUT", "/api/profile/me"], ["PUT", "/api/profile/avatar"], ["DELETE", "/api/profile/avatar"],
    ["GET", "/api/courses"], ["GET", "/api/courses/1"],
    ["GET", "/api/lessons/1"], ["POST", "/api/lessons/1/complete"], ["DELETE", "/api/lessons/1/complete"],
    ["GET", "/api/quizzes/1"], ["POST", "/api/quizzes/1/submit"], ["GET", "/api/quizzes/attempts/me"],
    ["GET", "/api/practice"], ["PUT", "/api/practice/game-1"],
    ["GET", "/api/dashboard"]
];
const ADMIN_ROUTES = [
    ["GET", "/api/admin/stats"], ["GET", "/api/admin/users"],
    ...["lessons", "exercises", "content/challenges", "content/game-levels", "content/templates"].flatMap(name => [
        ["GET", `/api/admin/${name}`], ["POST", `/api/admin/${name}`],
        ["PUT", `/api/admin/${name}/1`], ["DELETE", `/api/admin/${name}/1`]
    ])
];

// ---------- Who may do what ----------

test("every private route refuses visitors and wrong tokens", async () => {
    for (const [method, path] of [...STUDENT_ROUTES, ...ADMIN_ROUTES]) {
        assert.equal((await call(method, path)).status, 401, `${method} ${path} without a token`);
        assert.equal((await call(method, path, { as: "someone" })).status, 401, `${method} ${path} with a wrong token`);
    }
});

test("every admin route refuses students and changes nothing", async () => {
    const tables = ["lessons", "exercises", "challenges", "game_levels", "playground_templates"];
    const count = () => tables.map(table => fake.rows(table).length);
    const before = count();
    for (const [method, path] of ADMIN_ROUTES) {
        const { status, body } = await call(method, path, { ...student, body: method === "GET" ? undefined : {} });
        assert.equal(status, 403, `${method} ${path}`);
        assert.equal(body.message, "Admin access only.");
    }
    assert.deepEqual(count(), before);
});

// ---------- General ----------

test("the server answers, and knows what does not exist", async () => {
    assert.equal((await call("GET", "/api/health")).status, 200);
    assert.equal((await call("GET", "/api/nothing")).status, 404);
    assert.equal((await call("PUT", "/api/profile/me", { ...student, body: "{broken" })).status, 400);
    const page = await call("GET", "/no-such-page");
    assert.equal(page.status, 404);
    assert.match(page.body, /We can't find that page/);
});

test("a missing table is answered with the SQL file to run", async () => {
    fake.hideTable("practice_progress");
    const stars = await call("GET", "/api/practice", student);
    assert.equal(stars.status, 503);
    assert.match(stars.body.message, /02_practice_progress\.sql/);

    for (const table of ["challenges", "game_levels", "playground_templates"]) fake.hideTable(table);
    assert.match((await call("GET", "/api/content/templates")).body.message, /03_practice_content_tables\.sql/);
    // The dashboard and the admin overview work without them
    assert.equal((await call("GET", "/api/dashboard", student)).status, 200);
    assert.equal((await call("GET", "/api/admin/stats", admin)).body.stats.challenges, null);
});

// ---------- Profile ----------

test("a student can change the name, but never the role", async () => {
    const { status, body } = await call("PUT", "/api/profile/me", { ...student, body: { full_name: "  New Name ", role: "admin" } });
    assert.equal(status, 200);
    assert.equal(body.profile.full_name, "New Name");
    assert.equal(body.profile.role, "student");
    assert.equal((await call("PUT", "/api/profile/me", { ...student, body: { full_name: "A" } })).status, 400);
    assert.equal(fake.rows("profiles").find(row => row.id === "admin").full_name, "Test Admin");
});

test("a profile picture is saved, replaced and removed", async () => {
    const jpeg = Buffer.from("ffd8ffe000104a464946", "hex");
    const upload = body => call("PUT", "/api/profile/avatar", { ...student, body, type: "image/jpeg" });

    assert.equal((await upload(Buffer.from("not a picture"))).status, 400);
    assert.equal((await upload(Buffer.alloc(1100000, 255))).status, 413);
    assert.match((await upload(jpeg)).body.profile.avatar_url, /\/student\/\d+\.jpg$/);
    await new Promise(resolve => setTimeout(resolve, 5));
    await upload(jpeg);
    assert.equal(fake.pictures().length, 1, "the old picture is deleted");
    assert.equal((await call("DELETE", "/api/profile/avatar", student)).body.profile.avatar_url, null);
    assert.equal(fake.pictures().length, 0);
});

// ---------- Courses and lessons ----------

test("courses and lessons show the student's own progress", async () => {
    assert.equal((await call("POST", "/api/lessons/1/complete", student)).status, 200);
    await call("POST", "/api/lessons/1/complete", student); // twice is still once

    const { courses } = (await call("GET", "/api/courses", student)).body;
    assert.deepEqual([courses[0].lesson_count, courses[0].completed_count, courses[0].progress], [3, 1, 33]);
    assert.equal(courses[0].question_count, 15);
    assert.equal((await call("GET", "/api/courses", admin)).body.courses[0].completed_count, 0, "someone else's progress");

    const course = (await call("GET", "/api/courses/1", student)).body;
    assert.deepEqual(course.lessons.map(lesson => lesson.completed), [true, false, false]);

    const lesson = (await call("GET", "/api/lessons/2", student)).body;
    assert.deepEqual([lesson.position, lesson.previous.id, lesson.next.id, lesson.lesson.completed], [2, 1, 3, false]);

    await call("DELETE", "/api/lessons/1/complete", student);
    assert.equal((await call("GET", "/api/lessons/1", student)).body.lesson.completed, false);

    for (const path of ["/api/courses/99", "/api/lessons/99"]) assert.equal((await call("GET", path, student)).status, 404);
    for (const path of ["/api/courses/x", "/api/lessons/0"]) assert.equal((await call("GET", path, student)).status, 400);
    assert.equal((await call("POST", "/api/lessons/99/complete", student)).status, 404);
});

// ---------- Quizzes ----------

const answerKey = () => Object.fromEntries(fake.rows("exercises").map(row => [row.id, row.correct_answer]));

test("a quiz has 15 questions and never contains the answers", async () => {
    const { questions } = (await call("GET", "/api/quizzes/1", student)).body;
    assert.equal(questions.length, 15);
    for (const question of questions) {
        assert.deepEqual(Object.keys(question).sort(), ["id", "option_a", "option_b", "option_c", "option_d", "question"]);
    }
    const again = (await call("GET", "/api/quizzes/1", student)).body.questions;
    assert.deepEqual(again, questions, "reloading gives the same questions");
    assert.equal((await call("GET", "/api/quizzes/99", student)).status, 404);
});

test("the server grades exactly the questions it gave", async () => {
    const key = answerKey();
    const { questions } = (await call("GET", "/api/quizzes/1", student)).body;
    const submit = answers => call("POST", "/api/quizzes/1/submit", { ...student, body: { answers } });
    const right = Object.fromEntries(questions.map(question => [question.id, key[question.id]]));
    const notGiven = fake.rows("exercises").find(row => !right[row.id]).id;
    const [first, ...others] = Object.keys(right);

    assert.equal((await call("POST", "/api/quizzes/1/submit", { ...student, body: {} })).status, 400);
    assert.equal((await submit(Object.fromEntries(others.map(id => [id, right[id]])))).status, 400, "one answer is missing");
    assert.equal((await submit({ ...right, [notGiven]: "A" })).status, 409, "a question that was not given");
    assert.equal((await submit({ ...right, [first]: "E" })).status, 400, "not A, B, C or D");
    assert.equal(fake.rows("quiz_attempts").length, 0, "nothing is saved for a refused quiz");

    const wrong = right[first] === "A" ? "B" : "A";
    const { status, body } = await submit({ ...right, [first]: wrong });
    assert.equal(status, 201);
    assert.deepEqual([body.score, body.total_questions, body.percentage], [14, 15, 93]);
    assert.equal(body.results.find(result => String(result.id) === first).correct_answer, right[first]);

    const { attempts } = (await call("GET", "/api/quizzes/attempts/me", student)).body;
    assert.equal(attempts.length, 1);
    assert.equal((await submit(right)).status, 409, "the next quiz has other questions");
});

// ---------- Practice ----------

test("stars are limited, and a worse result never replaces a better one", async () => {
    const save = (item, stars) => call("PUT", `/api/practice/${item}`, { ...student, body: { stars } });
    assert.equal((await save("game-1", 2)).body.stars, 2);
    assert.equal((await save("game-1", 1)).body.stars, 2);
    assert.equal((await save("challenge-1", 3)).body.stars, 2, "this challenge gives 2 stars at most");
    assert.equal((await save("game-99", 1)).status, 404);
    assert.equal((await save("other-1", 1)).status, 400);
    assert.equal((await save("game-1", 4)).status, 400);
    assert.equal((await call("GET", "/api/practice", student)).body.progress.length, 2);
    assert.equal((await call("GET", "/api/practice", admin)).body.progress.length, 0);
});

test("the login settings are public, but the secret key is not", async () => {
    const before = { ...process.env };
    Object.assign(process.env, {
        SUPABASE_URL: "https://project.example", SUPABASE_PUBLISHABLE_KEY: "public-key", SUPABASE_SECRET_KEY: "hidden-key"
    });
    try {
        const { status, body } = await call("GET", "/api/config");
        assert.equal(status, 200);
        assert.deepEqual(body, { supabaseUrl: "https://project.example", supabasePublishableKey: "public-key" });
    } finally {
        for (const name of ["SUPABASE_URL", "SUPABASE_PUBLISHABLE_KEY", "SUPABASE_SECRET_KEY"]) {
            if (name in before) process.env[name] = before[name];
            else delete process.env[name];
        }
    }
});

test("the public content works without an account and never contains solutions", async () => {
    for (const path of ["challenges", "challenges/1", "game-levels", "templates"]) {
        const { status, body } = await call("GET", `/api/content/${path}`);
        assert.equal(status, 200, path);
        assert.doesNotMatch(JSON.stringify(body), /solution/i, path);
    }
    assert.equal((await call("GET", "/api/content/challenges/99")).status, 404);
});

// ---------- Dashboard ----------

test("the certificate needs every lesson and 70% on the quiz", async () => {
    const certificate = async () => (await call("GET", "/api/dashboard", student)).body.courses[0].certificate_date;
    const attempt = score => fake.rows("quiz_attempts").push({
        id: 100 + score, user_id: "student", course_id: 1, score, total_questions: 15, attempted_at: new Date().toISOString()
    });

    for (const id of [1, 2, 3]) await call("POST", `/api/lessons/${id}/complete`, student);
    assert.equal(await certificate(), null, "no quiz yet");
    attempt(10); // 67%
    assert.equal(await certificate(), null, "quiz too low");
    attempt(11); // 73%
    assert.ok(await certificate());
    await call("DELETE", "/api/lessons/3/complete", student);
    assert.equal(await certificate(), null, "a lesson is open again");

    const { stats, continue_learning, recent_quizzes } = (await call("GET", "/api/dashboard", student)).body;
    assert.deepEqual([stats.completed_lessons, stats.overall_progress, stats.quiz_attempts, stats.average_score], [2, 67, 2, 70]);
    assert.equal(continue_learning.lesson.id, 3);
    assert.equal(recent_quizzes.length, 2);
});

// ---------- Admin ----------

test("admins see the totals and every user", async () => {
    const { stats } = (await call("GET", "/api/admin/stats", admin)).body;
    assert.deepEqual([stats.users, stats.lessons, stats.exercises, stats.challenges], [2, 3, 20, 1]);
    const { users } = (await call("GET", "/api/admin/users", admin)).body;
    assert.equal(users.length, 2);
    assert.equal(users[0].average_score, null);
});

for (const [name, item, key, change] of [["lessons", LESSON, "lesson", "title"], ["exercises", QUESTION, "exercise", "question"]]) {
    test(`admins can add, edit and delete ${name}`, async () => {
        const path = `/api/admin/${name}`;
        const total = fake.rows(name).length;

        const added = await call("POST", path, { ...admin, body: item });
        assert.equal(added.status, 201);
        const { id } = added.body[key];
        assert.equal((await call("GET", `${path}?course_id=1`, admin)).body[name].length, total + 1);

        const edited = await call("PUT", `${path}/${id}`, { ...admin, body: { ...item, [change]: "Changed text" } });
        assert.equal(edited.body[key][change], "Changed text");

        assert.equal((await call("POST", path, { ...admin, body: { ...item, [change]: "" } })).status, 400);
        assert.equal((await call("POST", path, { ...admin, body: { ...item, course_id: 99 } })).body.message, "That course does not exist.");
        assert.equal((await call("POST", path, admin)).status, 400);

        assert.equal((await call("DELETE", `${path}/${id}`, admin)).status, 200);
        assert.equal((await call("DELETE", `${path}/${id}`, admin)).status, 404);
        assert.equal((await call("PUT", `${path}/${id}`, { ...admin, body: item })).status, 404);
        assert.equal(fake.rows(name).length, total);
    });
}

for (const [type, item] of Object.entries(CONTENT)) {
    test(`admins can add, edit and delete ${type}`, async () => {
        const path = `/api/admin/content/${type}`;
        const added = await call("POST", path, { ...admin, body: item });
        assert.equal(added.status, 201, added.body.message);
        const { id } = added.body.item;

        assert.equal((await call("PUT", `${path}/${id}`, { ...admin, body: { ...item, sort_order: 30 } })).body.item.sort_order, 30);
        assert.equal((await call("PUT", `${path}/${id}`, { ...admin, body: { ...item, sort_order: 0 } })).status, 400);
        assert.equal((await call("POST", path, { ...admin, body: {} })).status, 400);
        assert.equal((await call("GET", path, admin)).body.items.length, 2);
        assert.equal((await call("DELETE", `${path}/${id}`, admin)).status, 200);
        assert.equal((await call("DELETE", `${path}/${id}`, admin)).status, 404);
    });
}

test("deleting a challenge also deletes the stars for it", async () => {
    await call("PUT", "/api/practice/challenge-1", { ...student, body: { stars: 1 } });
    await call("PUT", "/api/practice/game-1", { ...student, body: { stars: 1 } });
    await call("DELETE", "/api/admin/content/challenges/1", admin);
    assert.deepEqual(fake.rows("practice_progress").map(row => row.item_id), ["game-1"]);
});

test("a game level must be playable", async () => {
    const save = change => call("POST", "/api/admin/content/game-levels", { ...admin, body: { ...CONTENT["game-levels"], ...change } });
    assert.equal((await save({ maps: [["..."]] })).status, 400, "no flower");
    assert.equal((await save({ maps: [["#1"]] })).status, 400, "the bee starts on a hedge");
    assert.equal((await save({ maps: [["..1", "."]] })).status, 400, "rows of different lengths");
    assert.equal((await save({ maps: [["?1"]] })).status, 400, "an unknown tile");
});
