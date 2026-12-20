/**
 * challenges.html shows all challenges, challenges.html?id=3 shows one.
 */
import { apiRequest } from "../core/api.js";
import { initPage } from "../core/page.js";
import { courseTone, courseIcon } from "../ui/courses.js";
import { escapeHTML, getQueryParam, setStatus, showError } from "../ui/html.js";
import { icon } from "../ui/icons.js";
import { buildChallengePage } from "../features/challenge-runner.js";
import { setupEditor, setEditorValue } from "../features/code-editor.js";
import { practice, starsHTML } from "../features/practice.js";

const DIFFICULTY = { 1: "Easy", 2: "Medium", 3: "Hard" };
const LANGUAGES = { html: ["HTML", "html"], css: ["CSS", "css"], js: ["JavaScript", "javascript"] };

async function start() {
    const page = await initPage({ active: "challenges", requireLogin: false });
    if (!page) return;

    const main = document.getElementById("challengeMain");
    const id = getQueryParam("id");
    try {
        const [content] = await Promise.all([
            apiRequest(id ? `/content/challenges/${encodeURIComponent(id)}` : "/content/challenges"),
            practice.load(page.session)
        ]);
        if (id) renderChallenge(main, content.challenge, content.next_id);
        else renderChallengeList(main, content.challenges);
    } catch (error) {
        showError(main, error.message);
        if (id) main.insertAdjacentHTML("beforeend", `<p><a class="btn btn-outline" href="challenges.html">All challenges</a></p>`);
    }
}

const isSolved = challenge => practice.get(`challenge-${challenge.id}`) > 0;

// ---------- List ----------

function renderChallengeList(main, challenges) {
    main.innerHTML = `
        <div class="page-head">
            <div>
                <h1>Code challenges</h1>
                <p>Write real code and have it checked on the spot. ${challenges.filter(isSolved).length} of ${challenges.length} solved.</p>
            </div>
        </div>
        <div class="pills" id="challengeFilter" role="group" aria-label="Filter by language">
            <button type="button" class="pill active" data-language="" aria-pressed="true"><span class="round-icon">${icon("all")}</span>All</button>
            ${Object.entries(LANGUAGES).map(([key, [name, slug]]) => `
                <button type="button" class="pill" data-language="${key}" aria-pressed="false">${courseIcon(slug)}${name}</button>`).join("")}
        </div>
        <div class="card-grid courses small-cards" id="challengeGrid"></div>`;

    const filter = document.getElementById("challengeFilter");
    const show = language => {
        document.getElementById("challengeGrid").innerHTML = challenges
            .filter(challenge => !language || challenge.language === language)
            .map(challenge => {
                const [name, slug] = LANGUAGES[challenge.language];
                return `
                <a class="card ${courseTone(slug)}" href="challenges.html?id=${challenge.id}">
                    <div class="card-top">${courseIcon(slug)}<span>${name}</span>${isSolved(challenge) ? `<span class="badge">✓ Solved</span>` : ""}</div>
                    <h2>${escapeHTML(challenge.title)}</h2>
                    <div class="card-foot"><span>${DIFFICULTY[challenge.difficulty]}</span>${starsHTML(isSolved(challenge) ? challenge.difficulty : 0, challenge.difficulty)}</div>
                </a>`;
            }).join("");
    };
    filter.addEventListener("click", event => {
        const pill = event.target.closest(".pill");
        if (!pill) return;
        filter.querySelectorAll(".pill").forEach(item => {
            item.classList.toggle("active", item === pill);
            item.setAttribute("aria-pressed", String(item === pill));
        });
        show(pill.dataset.language);
    });
    show("");
}

// ---------- One challenge ----------

function renderChallenge(main, challenge, nextId) {
    const [name, slug] = LANGUAGES[challenge.language];
    const storageKey = `koderz-challenge-${challenge.id}`;
    document.title = `${challenge.title} | Koderz`;

    main.innerHTML = `
        <p class="breadcrumb"><a href="challenges.html">Challenges</a> / ${escapeHTML(challenge.title)}</p>
        <div class="challenge-layout ${courseTone(slug)}">
            <section>
                <div class="card-top"><span class="tag">${name}</span><span class="tag">${DIFFICULTY[challenge.difficulty]}</span></div>
                <h1>${escapeHTML(challenge.title)}</h1>
                <p class="challenge-task">${escapeHTML(challenge.task)}</p>
                ${challenge.page_html ? `<details class="disclosure"><summary>See the page's HTML</summary><pre class="example-code">${escapeHTML(challenge.page_html)}</pre></details>` : ""}
                ${challenge.hint ? `<details class="disclosure"><summary>Show a hint</summary><p>${escapeHTML(challenge.hint)}</p></details>` : ""}

                <h2 class="section-title">Checks</h2>
                <ul class="checks" id="checks">
                    ${challenge.checks.map(({ text }) => `<li><span class="check-dot"></span><span>${escapeHTML(text)}</span></li>`).join("")}
                </ul>
                <p id="challengeStatus" class="form-status" role="status"></p>
                <div class="card-actions" id="challengeNext" hidden>
                    ${nextId ? `<a class="btn btn-mint" href="challenges.html?id=${nextId}">Next challenge</a>` : ""}
                    <a class="btn btn-outline" href="challenges.html">All challenges</a>
                </div>
            </section>

            <section class="challenge-work">
                <div class="editor-panel ${courseTone(slug)}">
                    <label class="editor-label" for="challengeCode">Your ${name}</label>
                    <textarea id="challengeCode" class="code-editor" spellcheck="false" autocomplete="off" autocapitalize="off"></textarea>
                </div>
                <div class="card-actions">
                    <button type="button" class="btn btn-primary" id="checkCode">Check my code</button>
                    <button type="button" class="btn btn-outline" id="resetCode">Start over</button>
                </div>
                <div class="output-wrap">
                    <div class="output-head">Preview</div>
                    <iframe id="challengeFrame" title="Preview of your code" sandbox="allow-scripts"></iframe>
                </div>
            </section>
        </div>`;

    const editor = document.getElementById("challengeCode");
    const frame = document.getElementById("challengeFrame");
    const status = document.getElementById("challengeStatus");
    let runId = 0;
    let previewTimer;
    let giveUpTimer;

    editor.value = localStorage.getItem(storageKey) ?? challenge.starter;
    setupEditor(editor, challenge.language);

    const preview = () => { frame.srcdoc = buildChallengePage(challenge, editor.value, null); };
    const check = () => {
        clearTimeout(previewTimer);
        clearTimeout(giveUpTimer);
        runId++;
        setStatus(status, "Checking...");
        frame.srcdoc = buildChallengePage(challenge, editor.value, runId);
        giveUpTimer = setTimeout(() => setStatus(status, "The checks did not finish. Does your code have a loop that never stops?", true), 4000);
    };

    editor.addEventListener("input", () => {
        localStorage.setItem(storageKey, editor.value);
        if (challenge.language === "js") return; // JavaScript only runs when asked
        clearTimeout(previewTimer);
        previewTimer = setTimeout(preview, 400);
    });
    editor.addEventListener("keydown", event => {
        if (event.key === "Enter" && (event.ctrlKey || event.metaKey)) {
            event.preventDefault();
            check();
        }
    });
    document.getElementById("checkCode").addEventListener("click", check);
    document.getElementById("resetCode").addEventListener("click", () => {
        localStorage.removeItem(storageKey);
        setEditorValue(editor, challenge.starter);
        preview();
    });

    addEventListener("message", event => {
        if (event.source !== frame.contentWindow || event.data?.source !== "koderz-checks" || event.data.runId !== runId) return;
        clearTimeout(giveUpTimer);
        const results = challenge.checks.map((_, index) => event.data.results[index] === true);
        document.querySelectorAll("#checks li").forEach((item, index) => {
            item.className = results[index] ? "passed" : "failed";
            item.querySelector(".check-dot").textContent = results[index] ? "✓" : "✗";
        });

        const passed = results.filter(Boolean).length;
        const solved = passed === results.length;
        document.getElementById("challengeNext").hidden = !solved;
        const error = event.data.error ? ` ${String(event.data.error).slice(0, 200)}` : "";
        setStatus(status, solved ? "Solved! Every check passes." : `${passed} of ${results.length} checks pass.${error}`, !solved);
        if (solved) practice.save(`challenge-${challenge.id}`, challenge.difficulty);
    });

    if (challenge.language !== "js") preview();
    else frame.srcdoc = buildChallengePage(challenge, "", null);
}

start();
