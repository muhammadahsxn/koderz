/**
 * What the student sees: the tabs, the text size and the divider.
 */
import { STORAGE_KEY, editors } from "./editors.js";

// ---------- Tabs ----------

const body = document.getElementById("playgroundBody");
const tabs = [...document.querySelectorAll("#editorTabs [role=tab]")];
export const phone = matchMedia("(max-width: 800px)"); // same width as in css/responsive.css
export let currentView = "html"; // html, css, js, or output (phones only)
let currentEditor = "html";

export function showTab(view) {
    currentView = view;
    if (view !== "output") {
        currentEditor = view;
        localStorage.setItem(`${STORAGE_KEY}-tab`, view);
        document.querySelectorAll(".editor-panel").forEach(panel => panel.classList.toggle("active", panel.dataset.panel === view));
    }
    body.dataset.view = view === "output" ? "output" : "code";
    tabs.forEach(tab => {
        const active = tab.dataset.tab === view;
        tab.classList.toggle("active", active);
        tab.setAttribute("aria-selected", String(active));
        tab.tabIndex = active ? 0 : -1;
    });
}

/** `onOutput` runs when someone opens the Output tab. */
export function setupTabs(onOutput) {
    tabs.forEach(tab => {
        tab.addEventListener("click", () => {
            showTab(tab.dataset.tab);
            if (currentView === "output") onOutput();
            // On a phone this would open the keyboard
            if (!phone.matches) editors[tab.dataset.tab]?.focus();
        });
        tab.addEventListener("keydown", event => {
            const step = { ArrowRight: 1, ArrowLeft: -1 }[event.key];
            if (!step) return;
            event.preventDefault();
            const shown = tabs.filter(item => item.offsetParent);
            const next = shown[(shown.indexOf(tab) + step + shown.length) % shown.length];
            showTab(next.dataset.tab);
            next.focus();
        });
    });
}

// There is no Output tab on a wide screen
phone.addEventListener("change", () => { if (!phone.matches && currentView === "output") showTab(currentEditor); });

/** A dot on each tab that has code, because only one tab is visible. */
export function markTabs() {
    tabs.forEach(tab => tab.classList.toggle("has-code", Boolean(editors[tab.dataset.tab]?.value.trim())));
}

// ---------- Text size and width ----------

const DEFAULT_SIZE = 15;
let textSize = DEFAULT_SIZE;

function setTextSize(size) {
    textSize = Math.min(24, Math.max(12, size || DEFAULT_SIZE));
    body.style.setProperty("--code-size", `${textSize}px`);
    document.getElementById("smallerText").disabled = textSize === 12;
    document.getElementById("largerText").disabled = textSize === 24;
    localStorage.setItem(`${STORAGE_KEY}-size`, textSize);
}
document.getElementById("smallerText").addEventListener("click", () => setTextSize(textSize - 1));
document.getElementById("largerText").addEventListener("click", () => setTextSize(textSize + 1));

const splitter = document.getElementById("splitter");
let split = 50; // width of the code area in percent

function setSplit(percent) {
    split = Math.min(75, Math.max(25, Math.round(percent) || 50));
    body.style.setProperty("--split", `${split}%`);
    splitter.setAttribute("aria-valuenow", split);
    localStorage.setItem(`${STORAGE_KEY}-split`, split);
}

splitter.addEventListener("pointerdown", event => {
    splitter.setPointerCapture(event.pointerId);
    body.classList.add("dragging"); // the preview must not swallow the pointer
});
splitter.addEventListener("pointermove", event => {
    if (!splitter.hasPointerCapture(event.pointerId)) return;
    const box = body.getBoundingClientRect();
    setSplit((event.clientX - box.left) / box.width * 100);
});
splitter.addEventListener("lostpointercapture", () => body.classList.remove("dragging"));
splitter.addEventListener("dblclick", () => setSplit(50));
splitter.addEventListener("keydown", event => {
    const step = { ArrowRight: 5, ArrowLeft: -5 }[event.key];
    if (!step) return;
    event.preventDefault();
    setSplit(split + step);
});

export function restoreLayout() {
    const saved = name => localStorage.getItem(`${STORAGE_KEY}-${name}`);
    setTextSize(Number(saved("size")));
    setSplit(Number(saved("split")));
    showTab(Object.hasOwn(editors, saved("tab")) ? saved("tab") : "html");
}

export function goToLine(number) {
    const editor = editors.js;
    const lines = editor.value.split("\n");
    const start = lines.slice(0, number - 1).join("\n").length + (number > 1 ? 1 : 0);
    showTab("js");
    editor.focus();
    editor.setSelectionRange(start, start + lines[number - 1].length);
    editor.scrollTop = (number - 1) * parseFloat(getComputedStyle(editor).lineHeight) - editor.clientHeight / 2;
    editor.scrollLeft = 0;
}
