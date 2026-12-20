/**
 * Admin tabs "Challenges", "Game levels" and "Templates". All three share the
 * table, form and saving below; content-types.js says how they differ.
 */
import { apiRequest } from "../../core/api.js";
import { confirmDialog } from "../../ui/dialogs.js";
import { escapeHTML, setStatus, showError } from "../../ui/html.js";
import { showToast } from "../../ui/toast.js";
import { CONTENT } from "./content-types.js";
import { loadStats } from "./overview.js";

const contentCache = {};

export function setupContentTabs() {
    for (const [type, kind] of Object.entries(CONTENT)) {
        document.querySelector(`[data-panel="${type}"]`).innerHTML = `
            <div class="admin-grid">
                <div class="panel">
                    <div class="panel-title"><h2>${kind.title}</h2><span class="muted" id="${type}-count"></span></div>
                    <div class="table-wrap" id="${type}-table">${window.skeletons.html("table")}</div>
                </div>
                <div class="panel admin-form">
                    <div class="panel-title">
                        <h2 id="${type}-heading">Add ${kind.one}</h2>
                        <button type="button" class="btn btn-outline btn-sm hidden" id="${type}-cancel">Cancel edit</button>
                    </div>
                    <form id="${type}-form" class="form-grid" novalidate>
                        ${kind.fields.map(field => fieldHTML(type, field)).join("")}
                        <div class="card-actions">
                            <button type="submit" class="btn btn-primary" id="${type}-submit">Add ${kind.one}</button>
                            ${kind.test ? `<button type="button" class="btn btn-outline" id="${type}-test">Test</button>` : ""}
                        </div>
                    </form>
                    <p id="${type}-status" class="form-status" role="status"></p>
                </div>
            </div>`;

        const form = document.getElementById(`${type}-form`);
        form.addEventListener("submit", event => saveContent(event, type));
        form.addEventListener("click", event => {
            if (event.target.matches("[data-add-check]")) addCheck(type).querySelector("input").focus();
            if (event.target.matches("[data-remove-check]")) event.target.closest(".check-row").remove();
        });
        document.getElementById(`${type}-cancel`).addEventListener("click", () => resetContentForm(type));
        document.getElementById(`${type}-test`)?.addEventListener("click", () => testContent(type));
        document.getElementById(`${type}-table`).addEventListener("click", event => {
            const { edit, remove } = event.target.dataset;
            if (edit) editContent(type, Number(edit));
            if (remove) deleteContent(type, Number(remove));
        });
        resetContentForm(type);
        loadContent(type);
    }
}

function fieldHTML(type, field) {
    const id = `${type}-${field.name}`;
    const hint = field.hint ? `<small class="muted" id="${id}-hint">${escapeHTML(field.hint)}</small>` : "";
    const attributes = `id="${id}" ${field.hint ? `aria-describedby="${id}-hint"` : ""}`;

    if (field.checks) return `
        <span class="field-label">${field.label}</span>${hint}
        <div class="check-rows" id="${id}"></div>
        <button type="button" class="btn btn-outline btn-sm" data-add-check>Add a check</button>`;

    let control = `<input ${attributes} type="${field.number ? "number" : "text"}">`;
    if (field.options) control = `<select ${attributes}>${Object.entries(field.options).map(([value, text]) => `<option value="${value}">${text}</option>`).join("")}</select>`;
    else if (field.code) control = `<textarea ${attributes} class="code-input" rows="6" spellcheck="false"></textarea>`;
    else if (field.rows) control = `<textarea ${attributes} rows="${field.rows}"></textarea>`;
    return `<label for="${id}">${field.label}</label>${control}${hint}`;
}

function addCheck(type, check = { text: "", test: "" }) {
    const row = document.createElement("div");
    row.className = "check-row";
    row.innerHTML = `
        <input type="text" aria-label="What the student reads" placeholder="What the student reads" maxlength="200">
        <textarea class="code-input" aria-label="Test" placeholder="Test" rows="2" spellcheck="false"></textarea>
        <button type="button" class="btn btn-outline btn-sm" data-remove-check>Remove</button>`;
    row.querySelector("input").value = check.text;
    row.querySelector("textarea").value = check.test;
    document.getElementById(`${type}-checks`).append(row);
    return row;
}

// ---------- Table ----------

async function loadContent(type) {
    const { columns, one, preview } = CONTENT[type];
    const box = document.getElementById(`${type}-table`);
    try {
        const { items } = await apiRequest(`/admin/content/${type}`);
        contentCache[type] = items;
        document.getElementById(`${type}-count`).textContent = `${items.length} total`;
        // Suggest the next free place, unless someone is busy with the form
        const order = document.getElementById(`${type}-sort_order`);
        if (!document.getElementById(`${type}-form`).dataset.id) order.value = nextOrder(type);

        box.innerHTML = items.length ? `
            <table class="data-table">
                <thead><tr>${columns.map(([name]) => `<th>${name}</th>`).join("")}<th></th></tr></thead>
                <tbody>${items.map(item => `
                    <tr>
                        ${columns.map(([name, value]) => {
                            const text = escapeHTML(value(item));
                            return `<td>${name === "Title" || name === "Name" ? `<a href="${preview(item.id)}" target="_blank" rel="noopener">${text}</a>` : text}</td>`;
                        }).join("")}
                        <td class="actions">
                            <button class="btn btn-outline btn-sm" data-edit="${item.id}" type="button">Edit</button>
                            <button class="btn btn-danger btn-sm" data-remove="${item.id}" type="button">Delete</button>
                        </td>
                    </tr>`).join("")}
                </tbody>
            </table>` : `<p class="muted">Nothing here yet. Add a ${one} with the form.</p>`;
    } catch (error) {
        showError(box, error.message);
    }
}

const nextOrder = type => Math.min(9999, Math.max(0, ...(contentCache[type] || []).map(item => item.sort_order)) + 10);

// ---------- Form ----------

function fillForm(type, item) {
    for (const field of CONTENT[type].fields) {
        const box = document.getElementById(`${type}-${field.name}`);
        if (field.checks) {
            box.innerHTML = "";
            (item.checks || [{ text: "", test: "" }]).forEach(check => addCheck(type, check));
        } else {
            const value = item[field.name] ?? field.value ?? (field.options ? Object.keys(field.options)[0] : "");
            box.value = field.show && Array.isArray(value) ? field.show(value) : value;
        }
    }
}

function readForm(type) {
    const item = {};
    for (const field of CONTENT[type].fields) {
        const box = document.getElementById(`${type}-${field.name}`);
        if (field.checks) {
            item.checks = [...box.children]
                .map(row => ({ text: row.querySelector("input").value.trim(), test: row.querySelector("textarea").value.trim() }))
                .filter(check => check.text || check.test);
        } else if (field.read) item[field.name] = field.read(box.value);
        else if (field.number) item[field.name] = box.value === "" ? null : Number(box.value);
        else item[field.name] = field.code ? box.value : box.value.trim();
    }
    return item;
}

function editContent(type, id) {
    const item = contentCache[type].find(entry => entry.id === id);
    if (!item) return;
    const { one } = CONTENT[type];
    fillForm(type, item);
    document.getElementById(`${type}-form`).dataset.id = id;
    document.getElementById(`${type}-heading`).textContent = `Edit ${one}`;
    document.getElementById(`${type}-submit`).textContent = "Save changes";
    document.getElementById(`${type}-cancel`).classList.remove("hidden");
    setStatus(document.getElementById(`${type}-status`), "");
    document.getElementById(`${type}-${CONTENT[type].fields[0].name}`).focus();
}

function resetContentForm(type) {
    const { one } = CONTENT[type];
    fillForm(type, { sort_order: nextOrder(type) });
    delete document.getElementById(`${type}-form`).dataset.id;
    document.getElementById(`${type}-heading`).textContent = `Add ${one}`;
    document.getElementById(`${type}-submit`).textContent = `Add ${one}`;
    document.getElementById(`${type}-cancel`).classList.add("hidden");
    setStatus(document.getElementById(`${type}-status`), "");
}

/** Runs the solution and the starter code. Returns what is wrong, or "". */
async function findProblem(type, item) {
    const { test } = CONTENT[type];
    if (!test || !item.solution.trim()) return "";
    return test(item);
}

async function testContent(type) {
    const status = document.getElementById(`${type}-status`);
    const item = readForm(type);
    if (!item.solution.trim()) return setStatus(status, "Write a solution first. The test runs it.", true);
    if (item.checks && !item.checks.length) return setStatus(status, "Add a check first.", true);
    setStatus(status, "Testing...");
    const problem = await findProblem(type, item);
    setStatus(status, problem || "The solution works, and the starter code does not solve it yet.", Boolean(problem));
}

async function saveContent(event, type) {
    event.preventDefault();
    const status = document.getElementById(`${type}-status`);
    const button = document.getElementById(`${type}-submit`);
    const { id } = document.getElementById(`${type}-form`).dataset;
    const item = readForm(type);

    button.disabled = true;
    setStatus(status, "Saving...");
    try {
        const problem = await findProblem(type, item);
        if (problem && !await confirmDialog({ title: "Save it anyway?", text: problem, confirmLabel: "Save anyway" })) {
            return setStatus(status, problem, true);
        }

        const { message } = await apiRequest(`/admin/content/${type}${id ? `/${id}` : ""}`, { method: id ? "PUT" : "POST", body: item });
        await loadContent(type);
        resetContentForm(type);
        setStatus(status, message);
        loadStats();
    } catch (error) {
        setStatus(status, error.message, true);
    } finally {
        button.disabled = false;
    }
}

async function deleteContent(type, id) {
    const item = contentCache[type].find(entry => entry.id === id);
    if (!item || !await confirmDialog({
        title: `Delete "${item.title || item.name}"?`,
        text: CONTENT[type].test ? "The stars students earned with it will also be removed." : "",
        confirmLabel: "Delete",
        danger: true
    })) return;

    try {
        const { message } = await apiRequest(`/admin/content/${type}/${id}`, { method: "DELETE" });
        showToast(message);
        if (document.getElementById(`${type}-form`).dataset.id === String(id)) resetContentForm(type);
        loadContent(type);
        loadStats();
    } catch (error) {
        showToast(error.message, true);
    }
}
