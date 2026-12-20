/**
 * dashboard.html: the student's overview.
 */
import { apiRequest } from "../core/api.js";
import { initPage } from "../core/page.js";
import { courseTone, courseIcon, scoreClass } from "../ui/courses.js";
import { escapeHTML, formatDate, showError, progressBar } from "../ui/html.js";
import { icon } from "../ui/icons.js";
import { avatarHTML } from "../ui/sidebar.js";
import { practice } from "../features/practice.js";
import { computeRewards } from "../features/rewards.js";

async function start() {
    const page = await initPage({ active: "dashboard" });
    if (!page) return;

    // Show the first name straight away; the rest needs the API.
    const name = page.profile.full_name?.trim().split(/\s+/)[0];
    document.getElementById("studentName").textContent = name || "friend";

    try {
        const [data] = await Promise.all([apiRequest("/dashboard"), practice.load(page.session)]);
        const rewards = computeRewards(data);
        setupUpNext(data);
        renderStats(data.stats);
        renderQuizzes(data.recent_quizzes);
        renderPractice(rewards);
        renderBadges(rewards.badges);
        renderRail(data, page.profile, rewards);
    } catch (error) {
        window.skeletons.clear();
        showError(document.getElementById("upNext"), error.message);
        document.getElementById("recentQuizzes").innerHTML = `<p class="muted">Not available right now.</p>`;
    }
}

// ---------- Up next ----------

function setupUpNext(data) {
    const { courses } = data;
    const filter = document.getElementById("courseFilter");

    filter.innerHTML = `
        <button type="button" class="pill active" data-course="" aria-pressed="true"><span class="round-icon">${icon("all")}</span>All</button>
        ${courses.map(course => `
            <button type="button" class="pill" data-course="${course.id}" aria-pressed="false">${courseIcon(course.slug)}${escapeHTML(course.title)}</button>`).join("")}`;

    filter.addEventListener("click", event => {
        const pill = event.target.closest(".pill");
        if (!pill) return;
        filter.querySelectorAll(".pill").forEach(p => {
            p.classList.toggle("active", p === pill);
            p.setAttribute("aria-pressed", String(p === pill));
        });
        renderUpNext(data, Number(pill.dataset.course) || null);
    });

    renderUpNext(data, null);
}

/**
 * One course: its next four lessons.
 * All courses: the lesson to continue with, then one from each other course.
 */
function pickLessons({ courses, continue_learning: current }, courseId) {
    const withCourse = course => course.upcoming.map(lesson => ({ ...lesson, course }));
    if (courseId) return withCourse(courses.find(c => c.id === courseId));

    const ordered = [...courses].sort((a, b) => (b.id === current?.course_id) - (a.id === current?.course_id));
    const lists = ordered.map(withCourse);
    const picked = [];
    for (let round = 0; round < 4; round++) {
        for (const list of lists) if (list[round]) picked.push(list[round]);
    }
    return picked.slice(0, 4);
}

function renderUpNext(data, courseId) {
    const box = document.getElementById("upNext");
    const lessons = pickLessons(data, courseId);

    if (!lessons.length) {
        const hasLessons = data.stats.total_lessons > 0;
        box.innerHTML = `
            <a class="card tone-other" href="${hasLessons ? "quizzes.html" : "playground.html"}">
                <div class="card-top"><span class="round-icon">${icon("check")}</span></div>
                <h3>${hasLessons ? "All lessons done. Try a quiz next" : "No lessons yet. Try the playground"}</h3>
            </a>`;
        return;
    }

    box.innerHTML = lessons.map(({ course, ...lesson }) => `
        <a class="card ${courseTone(course.slug)}" href="lesson.html?id=${lesson.id}">
            <div class="card-top">
                ${courseIcon(course.slug)}
                <span>${escapeHTML(course.title)}</span>
                ${lesson.id === data.continue_learning?.lesson.id
                    ? `<span class="badge">${data.stats.completed_lessons ? "Continue" : "Start here"}</span>` : ""}
            </div>
            <h3>${escapeHTML(lesson.title)}</h3>
            <div class="card-foot">Lesson ${lesson.number} of ${course.lesson_count}</div>
        </a>`).join("");
}

// ---------- Totals and quizzes ----------

function renderStats(stats) {
    const items = [
        [`${stats.completed_lessons}/${stats.total_lessons}`, "lessons done"],
        [`${stats.overall_progress}%`, "of all courses"],
        [stats.quiz_attempts, "quizzes taken"],
        [stats.quiz_attempts ? `${stats.average_score}%` : "–", "average score"]
    ];
    document.getElementById("stats").innerHTML = items.map(([value, label]) =>
        `<div class="stat"><strong>${value}</strong><span>${label}</span></div>`).join("");
}

function renderQuizzes(quizzes) {
    const box = document.getElementById("recentQuizzes");
    if (!quizzes.length) {
        box.innerHTML = `
            <div class="quiz-result">
                <span>No quizzes yet. Your scores will show up here.</span>
                <a class="btn btn-outline btn-sm" href="quizzes.html">Take a quiz</a>
            </div>`;
        return;
    }
    box.innerHTML = quizzes.map(quiz => `
        <div class="quiz-result">
            <div>
                <strong>${escapeHTML(quiz.course_title)} quiz</strong>
                <small>${formatDate(quiz.attempted_at)} · ${quiz.score} of ${quiz.total_questions} correct</small>
            </div>
            <span class="score-pill ${scoreClass(quiz.percentage)}">${quiz.percentage}%</span>
        </div>`).join("");
}

// ---------- Practice and badges ----------

function renderPractice({ levels, levelTotal, gameStars, challenges, challengeTotal }) {
    const percent = (done, total) => total ? Math.round((done / total) * 100) : 0;
    const label = (done, total, word) => total ? `${done} of ${total} ${word}` : `${done} ${word}`;
    const cards = [
        ["play.html", "javascript", "play", "Beeline game", label(levels, levelTotal, "levels"), percent(levels, levelTotal), `${gameStars} stars`],
        ["challenges.html", "css", "challenges", "Code challenges", label(challenges, challengeTotal, "solved"), percent(challenges, challengeTotal), ""]
    ];
    document.getElementById("practiceCards").innerHTML = cards.map(([href, tone, iconName, title, label, pct, badge]) => `
        <a class="card card-progress tone-${tone}" style="--pct:${pct}%" href="${href}">
            <div class="card-top">
                <span class="round-icon">${icon(iconName)}</span><span>${label}</span>
                ${badge ? `<span class="badge">${badge}</span>` : ""}
            </div>
            <h3>${title}</h3>
        </a>`).join("");
}

function renderBadges(badges) {
    document.getElementById("badges").innerHTML = badges.map(badge => {
        const tag = badge.href ? "a" : "div";
        return `
        <${tag} class="badge-item ${badge.earned ? `earned ${courseTone(badge.tone)}` : ""}" ${badge.href ? `href="${badge.href}"` : ""}>
            <span class="round-icon">${icon(badge.icon)}</span>
            <span><strong>${escapeHTML(badge.name)}</strong><small>${badge.earned && !badge.href ? "Earned" : escapeHTML(badge.about)}</small></span>
        </${tag}>`;
    }).join("");
}

// ---------- Side panel ----------

function renderRail({ courses, activity, stats }, profile, rewards) {
    document.getElementById("rail").innerHTML = `
        <div class="rail-person">
            ${avatarHTML(profile)}
            <strong>${escapeHTML(profile.full_name || profile.email)}</strong>
        </div>
        <section class="panel level-panel" aria-label="Your level">
            <div><strong>Level ${rewards.level}</strong><span>${rewards.xp} XP</span></div>
            ${progressBar(rewards.levelProgress)}
            <small>${rewards.nextLevelAt - rewards.xp} XP to level ${rewards.level + 1}</small>
        </section>
        <div class="rail-row">
            <span class="round-icon">${icon("flame")}</span>
            <span>${rewards.streak ? `<strong>${rewards.streak}</strong> day${rewards.streak === 1 ? "" : "s"} in a row` : "Learn today to start a streak"}</span>
        </div>
        <a class="rail-row" href="courses.html">
            <span class="round-icon">${icon("courses")}</span>
            <span><strong>${stats.total_lessons - stats.completed_lessons}</strong> lessons to go</span>
            ${icon("next")}
        </a>
        <section class="panel" aria-label="Activity in the last 7 days">${activityChart({ ...activity, practice: practice.times })}</section>
        <h2 class="section-title">My courses</h2>
        <div class="rail-courses">
            ${courses.map(course => `
                <a class="card card-progress ${courseTone(course.slug)}" style="--pct:${course.progress}%" href="courses.html?id=${course.id}">
                    <div class="card-top">
                        ${courseIcon(course.slug)}
                        <span>${course.completed_count} of ${course.lesson_count} lessons</span>
                        <span class="badge">${course.progress}%</span>
                    </div>
                    <h3>${escapeHTML(course.title)}</h3>
                </a>`).join("")}
        </div>`;
}

/** Seven small stacked bars: lessons, quizzes and practice per day. */
function activityChart({ lessons, quizzes, practice: solved }) {
    const days = Array.from({ length: 7 }, (_, index) => {
        const date = new Date();
        date.setHours(0, 0, 0, 0);
        date.setDate(date.getDate() - (6 - index));
        const onThisDay = value => new Date(value).toDateString() === date.toDateString();
        const counts = { lessons: lessons.filter(onThisDay).length, quizzes: quizzes.filter(onThisDay).length, practice: solved.filter(onThisDay).length };
        return { date, ...counts, total: counts.lessons + counts.quizzes + counts.practice };
    });

    const total = days.reduce((sum, day) => sum + day.total, 0);
    const max = Math.max(4, ...days.map(day => day.total));
    const height = count => Math.round((count / max) * 90);
    const plural = (count, word, many) => `${count} ${count === 1 ? word : many}`;

    return `
        <p class="activity-head">Last 7 days</p>
        <p class="activity-total">${total} <small>${total === 1 ? "activity" : "activities"}</small></p>
        <div class="bars">
            ${days.map((day, index) => {
                const label = `${plural(day.lessons, "lesson", "lessons")}, ${plural(day.quizzes, "quiz", "quizzes")}, ${day.practice} practice`;
                return `
                <div class="bar-day ${index === 6 ? "today" : ""}" tabindex="0" role="img"
                     aria-label="${day.date.toLocaleDateString(undefined, { weekday: "long" })}: ${label}">
                    <div class="bar-stack">
                        ${day.practice ? `<div class="bar-seg seg-practice" style="height:${height(day.practice)}px"></div>` : ""}
                        ${day.quizzes ? `<div class="bar-seg seg-quizzes" style="height:${height(day.quizzes)}px"></div>` : ""}
                        ${day.lessons ? `<div class="bar-seg seg-lessons" style="height:${height(day.lessons)}px"></div>` : ""}
                    </div>
                    ${day.date.toLocaleDateString(undefined, { weekday: "short" })}
                    <span class="bar-tip">${label}</span>
                </div>`;
            }).join("")}
        </div>
        <div class="legend"><span><i class="seg-lessons"></i>Lessons</span><span><i class="seg-quizzes"></i>Quizzes</span><span><i class="seg-practice"></i>Practice</span></div>`;
}

start();
