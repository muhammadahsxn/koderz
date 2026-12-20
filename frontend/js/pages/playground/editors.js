/**
 * The three code boxes, and the keys under which the playground keeps things in
 * localStorage.
 */
import { setEditorValue } from "../../features/code-editor.js";

export const STORAGE_KEY = "koderz-playground";

export const editors = {
    html: document.getElementById("htmlEditor"),
    css: document.getElementById("cssEditor"),
    js: document.getElementById("jsEditor")
};

export function getCode() {
    return { html: editors.html.value, css: editors.css.value, js: editors.js.value };
}

export function setCode({ html = "", css = "", js = "" }) {
    setEditorValue(editors.html, html);
    setEditorValue(editors.css, css);
    setEditorValue(editors.js, js);
}
