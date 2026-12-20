/**
 * Koderz pop-ups, used instead of the browser's own confirm() and prompt().
 * Both wait for the person, so call them with "await":
 *   if (!await confirmDialog({ title: "Delete this?", confirmLabel: "Delete", danger: true })) return;
 *   const name = await promptDialog({ title: "Name this", value: "My project" }); // null = cancelled
 * Esc, Cancel and a click on the dark area all cancel.
 */
import { escapeHTML, setStatus } from "./html.js";

export function confirmDialog({ title, text = "", confirmLabel = "OK", danger = false }) {
    return openDialog({ title, text, confirmLabel, danger }).then(answer => answer !== null);
}

export function promptDialog({ title, text = "", value = "", confirmLabel = "Save", maxLength = 60 }) {
    return openDialog({ title, text, confirmLabel, input: { value, maxLength } });
}

function openDialog({ title, text, confirmLabel, danger = false, input = null }) {
    return new Promise(resolve => {
        const dialog = document.createElement("dialog");
        dialog.className = "ask-dialog";
        dialog.setAttribute("aria-labelledby", "askTitle");
        if (text) dialog.setAttribute("aria-describedby", "askText");
        dialog.innerHTML = `
            <form novalidate>
                <h2 id="askTitle">${escapeHTML(title)}</h2>
                ${text ? `<p id="askText">${escapeHTML(text)}</p>` : ""}
                ${input ? `
                <input type="text" aria-labelledby="askTitle" aria-describedby="askStatus" autocomplete="off" maxlength="${input.maxLength}" value="${escapeHTML(input.value)}">
                <p id="askStatus" class="form-status" role="status"></p>` : ""}
                <div class="card-actions">
                    <button type="button" class="btn btn-outline" data-cancel>Cancel</button>
                    <button type="submit" class="btn ${danger ? "btn-danger" : "btn-primary"}">${escapeHTML(confirmLabel)}</button>
                </div>
            </form>`;
        document.body.append(dialog);

        const field = dialog.querySelector("input");
        const cancel = dialog.querySelector("[data-cancel]");
        let answer = null;

        dialog.querySelector("form").addEventListener("submit", event => {
            event.preventDefault();
            if (field && !field.value.trim()) {
                setStatus(dialog.querySelector("#askStatus"), "Type a name first.", true);
                return field.focus();
            }
            answer = field ? field.value.trim() : "";
            dialog.close();
        });
        cancel.addEventListener("click", () => dialog.close());

        // Only a click that also started on the dark area counts, not
        // selecting text in the field and letting go outside.
        let startedOutside = false;
        dialog.addEventListener("pointerdown", event => { startedOutside = event.target === dialog; });
        dialog.addEventListener("click", event => {
            if (event.target === dialog && startedOutside) dialog.close();
        });

        // Runs for every way of closing, Esc included
        dialog.addEventListener("close", () => {
            dialog.remove();
            resolve(answer);
        });

        dialog.showModal();
        if (field) field.select();
        else if (danger) cancel.focus(); // so a quick Enter deletes nothing
        else dialog.querySelector("[type=submit]").focus();
    });
}
