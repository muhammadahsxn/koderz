/**
 * courses.html shows all courses, courses.html?id=1 shows one with its lessons.
 */
import { apiRequest } from "../core/api.js";
import { initPage } from "../core/page.js";
import { courseTone, courseIcon, groupByLevel } from "../ui/courses.js";
import { escapeHTML, getQueryParam, showError } from "../ui/html.js";

async function start() {
    const page = await initPage({ active: "courses" });
    if (!page) return;

    const main = document.getElementById("coursesMain");
    const courseId = getQueryParam("id");

    try {
        if (courseId) {
            await renderCourseDetail(main, courseId);
        } else {
            await renderCourseList(main);
        }
    } catch (error) {
        showError(main, error.message);
    }
}

async function renderCourseList(main) {
    const { courses } = await apiRequest("/courses");

    if (!courses.length) {
        main.innerHTML = `<section class="panel empty-state"><h1>No courses yet</h1><p>Check back soon.</p></section>`;
        return;
    }

    main.innerHTML = `
        <div class="page-head">
            <div>
                <h1>Choose what to learn</h1>
                <p>Work through the lessons in order, then test yourself with the quiz.</p>
            </div>
        </div>
        <div class="card-grid courses">
            ${courses.map(course => `
                <article class="card card-progress ${courseTone(course.slug)}" style="--pct:${course.progress}%">
                    <div class="card-top">
                        ${courseIcon(course.slug)}
                        <span>${course.completed_count} of ${course.lesson_count} lessons</span>
                        <span class="badge">${course.progress}%</span>
                    </div>
                    <h2>${escapeHTML(course.title)}</h2>
                    <p>${escapeHTML(course.description)}</p>
                    <div class="card-actions">
                        <a class="btn btn-primary btn-sm" href="courses.html?id=${course.id}">
                            ${course.progress === 100 ? "Review" : course.completed_count ? "Continue" : "Start course"}
                        </a>
                        ${course.question_count ? `<a class="btn btn-outline btn-sm" href="quizzes.html?course=${course.id}">Take quiz</a>` : ""}
                    </div>
                </article>`).join("")}
        </div>`;
}

async function renderCourseDetail(main, courseId) {
    const { course, lessons, question_count: questionCount } = await apiRequest(`/courses/${encodeURIComponent(courseId)}`);
    document.title = `${course.title} | Koderz`;

    const done = lessons.filter(lesson => lesson.completed).length;
    const percent = lessons.length ? Math.round((done / lessons.length) * 100) : 0;
    const nextLesson = lessons.find(lesson => !lesson.completed) || lessons[0];

    main.innerHTML = `
        <p class="breadcrumb"><a href="courses.html">Courses</a> / ${escapeHTML(course.title)}</p>
        <section class="card card-progress course-banner ${courseTone(course.slug)}" style="--pct:${percent}%">
            <div class="card-top">
                ${courseIcon(course.slug)}
                <span>${done} of ${lessons.length} lessons done</span>
                <span class="badge">${percent}%</span>
            </div>
            <h1>${escapeHTML(course.title)}</h1>
            <p>${escapeHTML(course.description)}</p>
            <div class="card-actions">
                ${nextLesson ? `<a class="btn btn-primary" href="lesson.html?id=${nextLesson.id}">${percent === 100 ? "Review lessons" : done ? "Continue" : "Start first lesson"}</a>` : ""}
                ${questionCount ? `<a class="btn btn-outline" href="quizzes.html?course=${course.id}">Take quiz</a>` : ""}
            </div>
        </section>

        ${lessons.length ? groupByLevel(lessons).map(level => `
            <div class="level-head">
                <h2>${level.name}</h2>
                <span class="muted">${level.done} of ${level.lessons.length} done</span>
            </div>
            <section class="panel ${courseTone(course.slug)}">
                <ol class="lesson-list">
                    ${level.lessons.map(lesson => `
                        <li>
                            <a href="lesson.html?id=${lesson.id}">
                                <span class="lesson-number ${lesson.completed ? "done" : ""}">${lesson.completed ? "✓" : lesson.number}</span>
                                <span class="lesson-title">${escapeHTML(lesson.title)}</span>
                                ${lesson.completed ? `<span class="tag tag-success">Done</span>` : ""}
                            </a>
                        </li>`).join("")}
                </ol>
            </section>`).join("") : `<section class="panel"><p class="muted">No lessons in this course yet.</p></section>`}`;
}

start();
