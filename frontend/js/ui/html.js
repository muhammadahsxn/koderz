/**
 * Small helpers for building HTML as text.
 */
// Makes any text safe to put inside innerHTML (prevents XSS).
export function escapeHTML(value) {
    return String(value ?? "").replace(/[&<>"']/g, character => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#039;"
    })[character]);
}

// Reads ?name=value from the current URL.
export function getQueryParam(name) {
    return new URLSearchParams(window.location.search).get(name);
}

export function formatDate(value) {
    return new Date(value).toLocaleDateString(undefined, { year: "numeric", month: "short", day: "numeric" });
}

// Writes a success/error message into a status element.
export function setStatus(element, message, isError = false) {
    if (!element) return;
    element.textContent = message;
    element.className = `form-status ${message ? (isError ? "is-error" : "is-success") : ""}`;
}

// Shows a friendly error block inside a container.
export function showError(container, message) {
    container.innerHTML = `<div class="alert alert-error">${escapeHTML(message)}</div>`;
}

// Progress bar markup reused on dashboard and course pages.
export function progressBar(percent) {
    return `<div class="progress-track" role="progressbar" aria-valuenow="${percent}" aria-valuemin="0" aria-valuemax="100">
                <div class="progress-fill" style="width:${percent}%"></div>
            </div>`;
}
