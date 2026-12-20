/**
 * lesson.html?id=12: one lesson with its example, and the list of the others.
 */
import { apiRequest } from "../core/api.js";
import { initPage } from "../core/page.js";
import { courseTone, courseIcon, groupByLevel } from "../ui/courses.js";
import { escapeHTML, getQueryParam, showError } from "../ui/html.js";
import { renderLessonContent } from "../ui/lesson-text.js";
import { showToast } from "../ui/toast.js";

async function start() {
    const page = await initPage({ active: "courses" });
    if (!page) return;

    const main = document.getElementById("lessonMain");
    const lessonId = getQueryParam("id");

    if (!lessonId) {
        window.location.href = "courses.html";
        return;
    }

    try {
        const data = await apiRequest(`/lessons/${encodeURIComponent(lessonId)}`);
        renderLesson(main, data);
    } catch (error) {
        showError(main, error.message);
    }
}

function renderLesson(main, data) {
    const { lesson, course, lessons, position, previous, next } = data;
    document.title = `${lesson.title} | Koderz`;

    main.innerHTML = `
        <p class="breadcrumb">
            <a href="courses.html">Courses</a> /
            <a href="courses.html?id=${course.id}">${escapeHTML(course.title)}</a> /
            ${escapeHTML(lesson.title)}
        </p>
        <div class="lesson-layout ${courseTone(course.slug)}">
            <article class="lesson-article">
                <p class="muted">Lesson ${position} of ${lessons.length}</p>
                <h1>${escapeHTML(lesson.title)}</h1>
                <div class="lesson-content">${renderLessonContent(lesson.content)}</div>

                ${lesson.code_example ? `
                <div class="example-block">
                    <div class="example-head">
                        <span>Example</span>
                        <div class="actions">
                            <button type="button" class="btn btn-ghost-dark btn-sm" id="copyCode">Copy</button>
                            <button type="button" class="btn btn-mint btn-sm" id="tryIt">Try it yourself</button>
                        </div>
                    </div>
                    <pre class="example-code"><code>${escapeHTML(lesson.code_example)}</code></pre>
                    <div class="example-output-label">Output</div>
                    <iframe class="example-output" id="exampleOutput" title="Example output" sandbox="allow-scripts allow-modals"></iframe>
                </div>` : ""}

                <div class="lesson-footer">
                    <button type="button" id="completeButton" class="btn"></button>
                    <div class="lesson-nav">
                        ${previous ? `<a class="btn btn-outline" href="lesson.html?id=${previous.id}">Previous</a>` : ""}
                        ${next
                            ? `<a class="btn btn-primary" href="lesson.html?id=${next.id}">Next lesson</a>`
                            : `<a class="btn btn-primary" href="quizzes.html?course=${course.id}">Take the ${escapeHTML(course.title)} quiz</a>`}
                    </div>
                </div>
            </article>

            <aside class="lesson-sidebar" aria-label="Lessons in this course">
                <h2>${courseIcon(course.slug)} ${escapeHTML(course.title)}</h2>
                <div id="sidebarList">
                    ${groupByLevel(lessons).map(level => `
                    <details class="level-group" ${level.lessons.some(item => item.id === lesson.id) ? "open" : ""}>
                        <summary>${level.name} <span class="level-count">${level.done}/${level.lessons.length}</span></summary>
                        <ol>
                            ${level.lessons.map(item => `
                            <li>
                                <a href="lesson.html?id=${item.id}" class="${item.id === lesson.id ? "current" : ""}" ${item.id === lesson.id ? 'aria-current="page"' : ""} data-lesson="${item.id}">
                                    <span class="lesson-number ${item.completed ? "done" : ""}">${item.completed ? "✓" : item.number}</span>
                                    <span>${escapeHTML(item.title)}</span>
                                </a>
                            </li>`).join("")}
                        </ol>
                    </details>`).join("")}
                </div>
            </aside>
        </div>`;

    // In a long course the current lesson can be far down the list
    const sidebar = main.querySelector(".lesson-sidebar");
    const current = sidebar.querySelector(".current");
    if (current && sidebar.scrollHeight > sidebar.clientHeight) {
        sidebar.scrollTop = current.getBoundingClientRect().top - sidebar.getBoundingClientRect().top - sidebar.clientHeight / 2;
    }

    if (lesson.code_example) {
        // srcdoc renders the example inside the sandboxed iframe (no access to our page).
        document.getElementById("exampleOutput").srcdoc = lesson.code_example;

        document.getElementById("copyCode").addEventListener("click", async () => {
            try {
                await navigator.clipboard.writeText(lesson.code_example);
                showToast("Code copied to clipboard.");
            } catch {
                showToast("Could not copy. Select the code and copy it manually.", true);
            }
        });

        document.getElementById("tryIt").addEventListener("click", () => {
            // Hand the example to the playground through sessionStorage.
            sessionStorage.setItem("koderz-playground-import", JSON.stringify({
                title: lesson.title,
                html: lesson.code_example,
                css: "",
                js: ""
            }));
            window.location.href = "playground.html?from=lesson";
        });
    }

    setupCompleteButton(lesson);
}

// Toggles completion via POST/DELETE /api/lessons/:id/complete
function setupCompleteButton(lesson) {
    const button = document.getElementById("completeButton");
    let completed = lesson.completed;

    const paint = () => {
        button.className = completed ? "btn btn-success" : "btn btn-mint";
        button.textContent = completed ? "✓ Completed (undo)" : "Mark as complete";
    };
    paint();

    button.addEventListener("click", async () => {
        button.disabled = true;
        try {
            await apiRequest(`/lessons/${lesson.id}/complete`, { method: completed ? "DELETE" : "POST" });
            completed = !completed;
            paint();
            showToast(completed ? "Lesson completed. Nice work!" : "Marked as not completed.");

            // Keep the sidebar tick in sync
            const link = document.querySelector(`#sidebarList a[data-lesson="${lesson.id}"] .lesson-number`);
            if (link) {
                const index = [...document.querySelectorAll("#sidebarList a")].findIndex(a => a.dataset.lesson === String(lesson.id));
                link.textContent = completed ? "✓" : index + 1;
                link.classList.toggle("done", completed);

                const group = link.closest(".level-group");
                group.querySelector(".level-count").textContent =
                    `${group.querySelectorAll(".lesson-number.done").length}/${group.querySelectorAll(".lesson-number").length}`;
            }
        } catch (error) {
            showToast(error.message, true);
        } finally {
            button.disabled = false;
        }
    });
}

start();
