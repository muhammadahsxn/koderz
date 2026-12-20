/**
 * The console under the output: messages from console.log() and errors.
 */
import { STORAGE_KEY, editors } from "./editors.js";
import { goToLine } from "./layout.js";
import { toEditorLine } from "./preview.js";

const frame = document.getElementById("previewFrame");
const consoleOutput = document.getElementById("consoleOutput");
const consolePanel = document.getElementById("consolePanel");
const consoleToggle = document.getElementById("consoleToggle");
const consoleCount = document.getElementById("consoleCount");
const consoleLast = document.getElementById("consoleLast");
const MAX_LOG_LINES = 500;
let logCount = 0;

export function clearConsole() {
    logCount = 0;
    consoleOutput.innerHTML = `<div class="log-line log-empty">Messages from console.log() and errors appear here.</div>`;
    consoleCount.hidden = true;
    consoleLast.textContent = "";
    consolePanel.classList.remove("has-error");
}

/** Adds a message. With jsLine it gets a button that jumps to that line. */
function appendLog(level, text, jsLine = 0) {
    consoleOutput.querySelector(".log-empty")?.remove();
    const line = document.createElement("div");
    line.className = `log-line log-${level}`;
    line.textContent = (level === "error" ? "✖ " : level === "warn" ? "⚠ " : "› ") + text;
    if (jsLine >= 1 && jsLine <= editors.js.value.split("\n").length) {
        const link = document.createElement("button");
        link.type = "button";
        link.textContent = `JS line ${jsLine}`;
        link.addEventListener("click", () => goToLine(jsLine));
        line.append(" ", link);
    }
    consoleOutput.append(line);
    if (consoleOutput.children.length > MAX_LOG_LINES) consoleOutput.firstChild.remove();
    consoleOutput.scrollTop = consoleOutput.scrollHeight;

    // The bar shows the newest message, so a closed console hides nothing.
    // An error stays there until the next run.
    logCount++;
    consoleCount.textContent = logCount > 99 ? "99+" : logCount;
    consoleCount.hidden = false;
    if (level === "error" || !consolePanel.classList.contains("has-error")) consoleLast.textContent = text;
    if (level === "error") consolePanel.classList.add("has-error");
}

function openConsole(open) {
    consolePanel.classList.toggle("open", open);
    consoleToggle.setAttribute("aria-expanded", String(open));
    consoleOutput.scrollTop = consoleOutput.scrollHeight;
}

consoleToggle.addEventListener("click", () => {
    const open = !consolePanel.classList.contains("open");
    openConsole(open);
    localStorage.setItem(`${STORAGE_KEY}-console`, open ? "1" : "0");
});

// Only accept messages that really come from our preview iframe.
window.addEventListener("message", event => {
    if (event.source !== frame.contentWindow) return;
    const data = event.data;
    if (!data || data.source !== "koderz-preview") return;
    const text = String(data.text).slice(0, 2000);
    // Errors thrown by the JS editor get its own line number.
    const jsLine = data.line ? toEditorLine(data.line) : 0;
    appendLog(["log", "info", "warn", "error"].includes(data.level) ? data.level : "log", text, jsLine);
});

/** Opens or closes the console as it was last time. */
export function restoreConsole() {
    openConsole(localStorage.getItem(`${STORAGE_KEY}-console`) === "1");
}
