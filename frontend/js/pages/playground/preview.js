/**
 * Builds the page in the output frame, and the file for Download.
 */
import { escapeHTML } from "../../ui/html.js";

// Script injected into the preview that forwards console messages and
// errors to this page with postMessage.
const CONSOLE_BRIDGE = `<script>
(function () {
    function send(level, args) {
        var text = Array.prototype.map.call(args, function (value) {
            if (typeof value === "string") return value;
            try { return JSON.stringify(value); } catch (e) { return String(value); }
        }).join(" ");
        parent.postMessage({ source: "koderz-preview", level: level, text: text }, "*");
    }
    ["log", "info", "warn", "error"].forEach(function (level) {
        var original = console[level];
        console[level] = function () { send(level, arguments); original.apply(console, arguments); };
    });
    window.addEventListener("error", function (e) {
        parent.postMessage({ source: "koderz-preview", level: "error", text: e.message, line: e.lineno }, "*");
    });
})();
<\/script>`;

// Line number where the user's JavaScript starts inside the generated
// document, so error messages can point at the right line of the JS editor.
let jsStartLine = 0;

/** Builds one complete HTML document from the three editors. */
export function buildDocument({ html, css, js }) {
    // A literal "</script>" inside the user's JS would end our script tag early.
    const safeJs = js.replace(/<\/script/gi, "<\\/script");
    const beforeJs = `<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
${CONSOLE_BRIDGE}
<style>${css}</style>
</head>
<body>
${html}
<script>`;
    jsStartLine = beforeJs.split("\n").length;
    return `${beforeJs}${safeJs}<\/script>
</body>
</html>`;
}

/** The line of the JS editor for a line of the generated page. */
export function toEditorLine(line) {
    return line - jsStartLine + 1;
}

/** Saves the code as one HTML file on the student's computer. */
export function downloadPage(name, { html, css, js }) {
    const page = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>${escapeHTML(name)}</title>
<style>
${css}
</style>
</head>
<body>
${html}
<script>
${js.replace(/<\/script/gi, "<\\/script")}
<\/script>
</body>
</html>`;
    const link = document.createElement("a");
    link.href = URL.createObjectURL(new Blob([page], { type: "text/html" }));
    link.download = `${name.replace(/[^\w-]+/g, "-").toLowerCase()}.html`;
    link.click();
    setTimeout(() => URL.revokeObjectURL(link.href), 1000);
}
