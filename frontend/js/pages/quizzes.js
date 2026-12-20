/**
 * quizzes.html shows all quizzes, quizzes.html?course=1 one quiz and its result.
 * The server picks the questions and grades them, see backend/routes/quizzes.js.
 */
import { apiRequest } from "../core/api.js";
import { initPage } from "../core/page.js";
import { courseTone, courseIcon, scoreClass } from "../ui/courses.js";
import { escapeHTML, getQueryParam, formatDate, setStatus, showError, progressBar } from "../ui/html.js";

async function start() {
    const page = await initPage({ active: "quizzes" });
    if (!page) return;

    const main = document.getElementById("quizMain");
    const courseId = getQueryParam("course");

    try {
        if (courseId) {
            await startQuiz(main, courseId);
        } else {
            await renderQuizPicker(main);
        }
    } catch (error) {
        showError(main, error.message);
    }
}

const LETTERS = ["A", "B", "C", "D"];
const attemptPercent = attempt => Math.round((attempt.score / attempt.total_questions) * 100);

async function renderQuizPicker(main) {
    const [{ courses }, { attempts }] = await Promise.all([
        apiRequest("/courses"),
        apiRequest("/quizzes/attempts/me")
    ]);

    main.innerHTML = `
        <div class="page-head">
            <div>
                <h1>Test your knowledge</h1>
                <p>Every quiz is multiple choice, and each try brings other questions. You'll see the correct answers and why after you submit.</p>
            </div>
        </div>
        <div class="card-grid courses quiz-cards">
            ${courses.map(course => {
                const scores = attempts.filter(a => a.course_id === course.id).map(attemptPercent);
                const best = Math.max(0, ...scores);
                return `
                <article class="card ${courseTone(course.slug)}">
                    <div class="card-top">
                        ${courseIcon(course.slug)}
                        <span>${course.question_count} questions</span>
                        ${scores.length ? `<span class="badge">Best ${best}%</span>` : ""}
                    </div>
                    <h2>${escapeHTML(course.title)} quiz</h2>
                    <div class="card-foot">
                        <span>${scores.length ? `${scores.length} attempt${scores.length === 1 ? "" : "s"}` : "Not tried yet"}</span>
                        ${course.question_count
                            ? `<a class="btn btn-primary btn-sm" href="quizzes.html?course=${course.id}">${scores.length ? "Try again" : "Start quiz"}</a>`
                            : `<span class="badge">No questions yet</span>`}
                    </div>
                </article>`;
            }).join("")}
        </div>
        ${attempts.length ? `
        <h2 class="section-title">Your latest attempts</h2>
        <section class="panel">
            ${attempts.slice(0, 10).map(a => `
                <div class="quiz-result">
                    <div><strong>${escapeHTML(a.courses?.title || "Course")} quiz</strong>
                    <small>${formatDate(a.attempted_at)} · ${a.score} of ${a.total_questions} correct</small></div>
                    <span class="score-pill ${scoreClass(attemptPercent(a))}">${attemptPercent(a)}%</span>
                </div>`).join("")}
        </section>` : ""}`;
}

async function startQuiz(main, courseId) {
    const { course, questions } = await apiRequest(`/quizzes/${encodeURIComponent(courseId)}`);
    document.title = `${course.title} Quiz | Koderz`;

    if (!questions.length) {
        main.innerHTML = `
            <section class="panel empty-state">
                <h1>No questions yet</h1>
                <p>The ${escapeHTML(course.title)} quiz has no questions yet.</p>
                <a class="btn btn-primary" href="quizzes.html">Back to quizzes</a>
            </section>`;
        return;
    }

    main.innerHTML = `
        <p class="breadcrumb"><a href="quizzes.html">Quizzes</a> / ${escapeHTML(course.title)}</p>
        <div class="page-head">
            <div>
                <h1>${escapeHTML(course.title)} quiz</h1>
                <p>Choose one answer for each question.</p>
            </div>
        </div>

        <div class="quiz-progress ${courseTone(course.slug)}">
            <span id="answeredLabel">0 of ${questions.length} answered</span>
            <div id="answeredBar">${progressBar(0)}</div>
        </div>

        <form id="quizForm" class="${courseTone(course.slug)}" novalidate>
            ${questions.map((q, index) => `
                <div class="question-card">
                    <fieldset>
                        <legend>
                            <span class="question-number">Question ${index + 1}</span>
                            ${escapeHTML(q.question)}
                        </legend>
                        <div class="options">
                            ${LETTERS.map(letter => `
                                <label class="option">
                                    <input type="radio" name="q-${q.id}" value="${letter}">
                                    <span class="option-letter">${letter}</span>
                                    <span class="option-text">${escapeHTML(q[`option_${letter.toLowerCase()}`])}</span>
                                </label>`).join("")}
                        </div>
                    </fieldset>
                </div>`).join("")}

            <div class="quiz-actions">
                <p id="quizStatus" class="form-status" role="status"></p>
                <button type="submit" id="submitQuiz" class="btn btn-primary">Submit answers</button>
            </div>
        </form>`;

    const form = document.getElementById("quizForm");

    // Update "x of y answered" as the student picks answers
    form.addEventListener("change", () => {
        const answered = questions.filter(q => form.querySelector(`input[name="q-${q.id}"]:checked`)).length;
        document.getElementById("answeredLabel").textContent = `${answered} of ${questions.length} answered`;
        document.getElementById("answeredBar").innerHTML = progressBar(Math.round((answered / questions.length) * 100));
    });

    form.addEventListener("submit", async (event) => {
        event.preventDefault();
        const status = document.getElementById("quizStatus");

        // Collect answers: { questionId: "B", ... }
        const answers = {};
        for (const q of questions) {
            const checked = form.querySelector(`input[name="q-${q.id}"]:checked`);
            if (checked) answers[q.id] = checked.value;
        }

        const missing = questions.length - Object.keys(answers).length;
        if (missing > 0) {
            setStatus(status, `Please answer all questions (${missing} left).`, true);
            return;
        }

        const button = document.getElementById("submitQuiz");
        button.disabled = true;
        button.textContent = "Checking...";

        try {
            const result = await apiRequest(`/quizzes/${course.id}/submit`, { method: "POST", body: { answers } });
            renderResults(main, course, result);
            window.scrollTo({ top: 0, behavior: "smooth" });
        } catch (error) {
            setStatus(status, error.message, true);
            button.disabled = false;
            button.textContent = "Submit answers";
        }
    });
}

function renderResults(main, course, result) {
    const message = result.percentage >= 80 ? "Excellent work!"
        : result.percentage >= 50 ? "Good effort, keep practising."
        : "Review the lessons and try again.";

    main.innerHTML = `
        <p class="breadcrumb"><a href="quizzes.html">Quizzes</a> / ${escapeHTML(course.title)} / Results</p>

        <section class="card card-progress course-banner ${courseTone(course.slug)}" style="--pct:${result.percentage}%">
            <div class="card-top">
                ${courseIcon(course.slug)}
                <span>${escapeHTML(course.title)} quiz result</span>
                <span class="badge">${result.percentage}%</span>
            </div>
            <h1>${result.score} of ${result.total_questions} correct</h1>
            <p>${message} Your score is saved to your dashboard.</p>
            <div class="card-actions">
                <a class="btn btn-primary" href="quizzes.html?course=${course.id}">Try again</a>
                <a class="btn btn-outline" href="courses.html?id=${course.id}">Review lessons</a>
            </div>
        </section>

        <div>
            ${result.results.map((r, index) => `
                <div class="question-card">
                    <span class="question-number">Question ${index + 1}</span>
                    <p class="verdict ${r.is_correct ? "ok" : "bad"}">${r.is_correct ? "✓ Correct" : "✗ Incorrect"}</p>
                    <h3>${escapeHTML(r.question)}</h3>
                    <div class="options">
                        ${LETTERS.map(letter => {
                            let state = "";
                            if (letter === r.correct_answer) state = "is-correct";
                            else if (letter === r.selected) state = "is-wrong";
                            return `
                            <div class="option is-locked ${state}">
                                <span class="option-letter">${letter}</span>
                                <span class="option-text">${escapeHTML(r.options[letter])}</span>
                                ${letter === r.selected ? `<span class="tag">Your answer</span>` : ""}
                            </div>`;
                        }).join("")}
                    </div>
                    ${r.explanation ? `<div class="explanation"><strong>Why:</strong> ${escapeHTML(r.explanation)}</div>` : ""}
                </div>`).join("")}
        </div>`;
}

start();
