/**
 * playground.html: the Koderz code playground.
 *
 * In plain English: we take the three text boxes, glue them into one HTML page,
 * and load that page into a sandboxed <iframe> using srcdoc. Nothing is ever
 * sent to or executed on the server.
 *
 * Code and projects are kept in localStorage. Templates come from the database.
 * "Try it yourself" on a lesson opens its example here.
 */
import { apiRequest } from "../../core/api.js";
import { initPage } from "../../core/page.js";
import { confirmDialog, promptDialog } from "../../ui/dialogs.js";
import { escapeHTML, formatDate, showError } from "../../ui/html.js";
import { showToast } from "../../ui/toast.js";
import { setupEditor } from "../../features/code-editor.js";
import { clearConsole, restoreConsole } from "./console.js";
import { STORAGE_KEY, editors, getCode, setCode } from "./editors.js";
import { phone, currentView, showTab, setupTabs, markTabs, restoreLayout } from "./layout.js";
import { buildDocument, downloadPage } from "./preview.js";
import { getProjects, storeProject, deleteProject } from "./projects.js";

const frame = document.getElementById("previewFrame");
const autoRun = document.getElementById("autoRun");

let lastRun = ""; // the code in the visible output

function run() {
    // A run that nobody sees doesn't count, see the Output tab
    lastRun = phone.matches && currentView !== "output" ? "" : JSON.stringify(getCode());
    clearConsole();
    frame.srcdoc = buildDocument(getCode());
    saveCode();
}

function saveCode() {
    markTabs();
    localStorage.setItem(STORAGE_KEY, JSON.stringify(getCode()));
}

function runAndShow() {
    if (phone.matches) showTab("output");
    run();
}

// ---------- Buttons & keyboard ----------

document.getElementById("runButton").addEventListener("click", runAndShow);

document.getElementById("resetButton").addEventListener("click", () => {
    if (!templates.length) return showToast(templateError || "The templates are still loading.", true);
    openCode(templates[0]);
});

document.getElementById("fullscreenButton").addEventListener("click", () => {
    frame.requestFullscreen?.().catch(() => showToast("Full screen is not available here.", true));
});

// ---------- Templates and projects ----------

const BASE_KEY = `${STORAGE_KEY}-base`; // the code as it was opened, to notice changes
const projectsDialog = document.getElementById("projectsDialog");
let currentProjectId = null;
let templates = [];     // the first one is the starting page for new visitors
let templateError = "";

async function loadTemplates() {
    const box = document.getElementById("templateList");
    try {
        templates = (await apiRequest("/content/templates")).templates;
        box.innerHTML = templates.length
            ? templates.map((template, index) => `
                <button type="button" class="card tone-${escapeHTML(template.tone)}" data-template="${index}">
                    <strong>${escapeHTML(template.name)}</strong><span>${escapeHTML(template.about)}</span>
                </button>`).join("")
            : `<p class="muted">There are no templates yet.</p>`;
        if (!templates.length) templateError = "There are no templates yet.";
    } catch (error) {
        templateError = error.message;
        showError(box, error.message);
    }
}

/** Opens other code. Changed code that was not saved goes to "My projects" first. */
function openCode(code, projectId = null) {
    const previous = getCode();
    const changed = JSON.stringify(previous) !== localStorage.getItem(BASE_KEY);
    if (changed && Object.values(previous).some(text => text.trim())) {
        storeProject({ id: "unsaved", name: "Unsaved code", ...previous, updated: Date.now() });
        showToast("Your last code is in My projects, under Unsaved code.");
    }
    setCode(code);
    currentProjectId = projectId;
    localStorage.setItem(BASE_KEY, JSON.stringify(getCode()));
    // Don't leave someone looking at an empty tab
    if (currentView === "output" || !editors[currentView].value.trim()) showTab("html");
    run();
}

function renderProjects() {
    const projects = getProjects();
    document.getElementById("projectList").innerHTML = projects.length
        ? projects.map(project => `
            <div class="quiz-result">
                <div><strong>${escapeHTML(project.name)}</strong><small>${formatDate(project.updated)}</small></div>
                <div class="card-actions">
                    <button type="button" class="btn btn-primary btn-sm" data-open="${escapeHTML(project.id)}">Open</button>
                    <button type="button" class="btn btn-danger btn-sm" data-remove="${escapeHTML(project.id)}">Delete</button>
                </div>
            </div>`).join("")
        : `<p class="muted">Nothing saved yet. Press Save to keep your code here, in this browser.</p>`;
}

document.getElementById("projectsButton").addEventListener("click", () => {
    renderProjects();
    projectsDialog.showModal();
});
document.getElementById("closeProjects").addEventListener("click", () => projectsDialog.close());

projectsDialog.addEventListener("click", async event => {
    if (event.target === projectsDialog) return projectsDialog.close(); // the dark area around it
    const { template, open, remove } = event.target.closest("button")?.dataset || {};

    if (template) {
        openCode(templates[template]);
        projectsDialog.close();
    } else if (open) {
        const project = getProjects().find(item => item.id === open);
        openCode(project, open === "unsaved" ? null : open);
        projectsDialog.close();
    } else if (remove) {
        const project = getProjects().find(item => item.id === remove);
        if (!await confirmDialog({
            title: `Delete "${project.name}"?`,
            text: "You can't get it back.",
            confirmLabel: "Delete",
            danger: true
        })) return;
        deleteProject(remove);
        if (currentProjectId === remove) currentProjectId = null;
        renderProjects();
        document.getElementById("closeProjects").focus(); // the Delete button is gone
    }
});

document.getElementById("saveButton").addEventListener("click", async () => {
    const current = getProjects().find(item => item.id === currentProjectId);
    const name = await promptDialog({ title: "Name this project", value: current?.name || "My project" });
    if (!name) return;
    // The same name updates the project, a new name makes a copy
    const id = current?.name === name ? current.id : `p${Date.now()}`;
    storeProject({ id, name, ...getCode(), updated: Date.now() });
    currentProjectId = id;
    localStorage.setItem(BASE_KEY, JSON.stringify(getCode()));
    showToast(`Saved "${name}" in this browser.`);
});

document.getElementById("downloadButton").addEventListener("click", () => {
    const name = getProjects().find(item => item.id === currentProjectId)?.name || "koderz-project";
    downloadPage(name, getCode());
});

document.getElementById("clearConsole").addEventListener("click", () => clearConsole());

let autoRunTimer;
Object.entries(editors).forEach(([language, editor]) => {
    setupEditor(editor, language, { lineNumbers: true });
    editor.addEventListener("keydown", event => {
        // Ctrl/Cmd + Enter runs the code
        if (event.key === "Enter" && (event.ctrlKey || event.metaKey)) {
            event.preventDefault();
            runAndShow();
        }
    });

    editor.addEventListener("input", () => {
        saveCode();
        if (autoRun.checked) {
            clearTimeout(autoRunTimer);
            autoRunTimer = setTimeout(run, 600);
        }
    });
});

autoRun.addEventListener("change", () => {
    localStorage.setItem(`${STORAGE_KEY}-autorun`, autoRun.checked ? "1" : "0");
    if (autoRun.checked) run();
});

// Ctrl/Cmd + S saves the project instead of the web page
addEventListener("keydown", event => {
    if (event.key.toLowerCase() !== "s" || !(event.ctrlKey || event.metaKey) || event.shiftKey || event.altKey) return;
    event.preventDefault();
    if (!event.repeat && !document.querySelector("dialog[open]")) document.getElementById("saveButton").click();
});

// ---------- Start-up ----------

async function start() {
    // The playground works for visitors too, so login is optional here.
    initPage({ active: "playground", requireLogin: false });
    setupTabs(() => { if (lastRun !== JSON.stringify(getCode())) run(); });
    restoreLayout();
    restoreConsole();
    clearConsole();

    autoRun.checked = localStorage.getItem(`${STORAGE_KEY}-autorun`) === "1";

    // 1. Code saved from last time, otherwise the first template
    const loading = loadTemplates();
    let saved = null;
    try {
        saved = JSON.parse(localStorage.getItem(STORAGE_KEY));
    } catch { /* start fresh */ }
    const imported = sessionStorage.getItem("koderz-playground-import");

    if (typeof saved?.html === "string") {
        setCode(saved);
    } else if (!imported) {
        await loading;
        // Someone who started typing in the meantime keeps that code
        if (!Object.values(getCode()).some(text => text.trim())) {
            setCode(templates[0] || {});
            localStorage.setItem(BASE_KEY, JSON.stringify(getCode()));
        }
    }

    // 2. Code sent from a lesson's "Try it yourself" button replaces it
    if (imported) {
        sessionStorage.removeItem("koderz-playground-import");
        try {
            const code = JSON.parse(imported);
            openCode(code);
            if (code.title) {
                document.getElementById("playgroundSubtitle").textContent =
                    `Experimenting with: ${code.title}. Change anything and press Run.`;
            }
            return;
        } catch { /* keep the saved code */ }
    }
    run();
}

start();
