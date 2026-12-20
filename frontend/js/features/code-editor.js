/**
 * Turns a plain <textarea> into a small code editor.
 *   - colours the code (a <pre> with coloured text sits behind the textarea)
 *   - shows line numbers when asked to
 *   - Tab indents, Enter keeps the indentation, brackets and quotes close themselves
 * Use: setupEditor(textarea, "html" | "css" | "js", { lineNumbers: true })
 *      setEditorValue(textarea, "new code")
 */
const JS_WORDS = "const|let|var|function|return|if|else|for|while|do|break|continue|switch|case|default|new|class|extends|this|typeof|instanceof|of|in|try|catch|finally|throw|async|await|true|false|null|undefined";

// For each language: [css class, pattern]. The first pattern that matches wins.
const CODE_RULES = {
    js: [
        ["com", /\/\/[^\n]*|\/\*[\s\S]*?(?:\*\/|$)/],
        ["str", /"(?:\\.|[^"\\\n])*"?|'(?:\\.|[^'\\\n])*'?|`(?:\\[\s\S]|[^`\\])*`?/],
        ["key", new RegExp(`\\b(?:${JS_WORDS})\\b`)],
        ["num", /\b\d+(?:\.\d+)?\b/],
        ["tag", /\b[A-Za-z_$][\w$]*(?=\s*\()/]
    ],
    css: [
        ["com", /\/\*[\s\S]*?(?:\*\/|$)/],
        ["str", /"[^"\n]*"?|'[^'\n]*'?/],
        ["key", /@[\w-]+/],
        ["attr", /[\w-]+(?=\s*:[^:{}]*[;}])/],
        ["num", /#[\da-fA-F]{3,8}\b|-?\b\d+(?:\.\d+)?(?:px|rem|em|%|vh|vw|fr|s|ms|deg)?/],
        ["tag", /[.#]?[A-Za-z][\w-]*(?=[^{};]*\{)/]
    ],
    html: [
        ["com", /<!--[\s\S]*?(?:-->|$)/],
        ["tag", /<\/?[A-Za-z][\w-]*|<!DOCTYPE|\/?>/],
        ["str", /"[^"<>]*"/],
        ["attr", /\b[\w-]+(?==")/]
    ]
};

function escapeCode(text) {
    return text.replace(/[&<>]/g, character => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;" })[character]);
}

function highlightCode(code, language) {
    const rules = CODE_RULES[language];
    const pattern = new RegExp(rules.map(([, rule]) => `(${rule.source})`).join("|"), "g");
    let html = "";
    let last = 0;
    for (const match of code.matchAll(pattern)) {
        if (!match[0]) continue;
        const rule = rules[match.slice(1).findIndex(group => group !== undefined)];
        html += escapeCode(code.slice(last, match.index)) + `<span class="tok-${rule[0]}">${escapeCode(match[0])}</span>`;
        last = match.index + match[0].length;
    }
    return html + escapeCode(code.slice(last));
}

const PAIRS = { "(": ")", "[": "]", "{": "}", '"': '"', "'": "'", "`": "`" };

// Inserts text at the cursor. execCommand keeps the browser's undo history.
export function typeText(editor, text) {
    if (!document.execCommand("insertText", false, text)) {
        editor.setRangeText(text, editor.selectionStart, editor.selectionEnd, "end");
        editor.dispatchEvent(new Event("input", { bubbles: true }));
    }
}

function handleEditorKey(event) {
    const editor = event.target;
    if (event.ctrlKey || event.metaKey || event.altKey || event.isComposing) return;

    const { selectionStart: start, selectionEnd: end, value } = editor;
    const nextCharacter = value[end] || "";
    const previousCharacter = value[start - 1] || "";

    if (event.key === "Tab" && !event.shiftKey) {
        event.preventDefault();
        typeText(editor, "    ");
    } else if (event.key === "Enter") {
        event.preventDefault();
        const line = value.slice(value.lastIndexOf("\n", start - 1) + 1, start);
        const indent = line.match(/^\s*/)[0];
        const opensBlock = /[{([]$/.test(line.trimEnd());
        if (opensBlock && /[})\]]/.test(nextCharacter)) {
            typeText(editor, `\n${indent}    \n${indent}`);
            editor.selectionStart = editor.selectionEnd = start + indent.length + 5;
        } else {
            typeText(editor, `\n${indent}${opensBlock ? "    " : ""}`);
        }
    } else if (start === end && nextCharacter === event.key && Object.values(PAIRS).includes(event.key)) {
        // Typing a closing character that is already there just steps over it
        event.preventDefault();
        editor.selectionStart = editor.selectionEnd = start + 1;
    } else if (PAIRS[event.key] && start === end && /^[\s)\]};,]?$/.test(nextCharacter)) {
        const isQuote = PAIRS[event.key] === event.key;
        if (isQuote && /\w/.test(previousCharacter)) return; // don't -> keep a single '
        event.preventDefault();
        typeText(editor, event.key + PAIRS[event.key]);
        editor.selectionStart = editor.selectionEnd = start + 1;
    }
}

export function setupEditor(editor, language, { lineNumbers = false } = {}) {
    const wrap = document.createElement("div");
    wrap.className = "code-wrap";
    const layer = document.createElement("pre");
    layer.className = "code-layer";
    layer.setAttribute("aria-hidden", "true");
    editor.before(wrap);
    wrap.append(layer, editor);

    const gutter = document.createElement("pre");
    let lineCount = 0;
    if (lineNumbers) {
        wrap.classList.add("has-lines");
        gutter.className = "code-gutter";
        gutter.setAttribute("aria-hidden", "true");
        wrap.append(gutter);
    }

    const paint = () => {
        // The extra line keeps both layers the same height at the very end
        layer.innerHTML = `${highlightCode(editor.value, language)}\n\n`;
        const lines = editor.value.split("\n").length;
        if (lineNumbers && lines !== lineCount) {
            lineCount = lines;
            gutter.textContent = `${Array.from({ length: lines }, (_, index) => index + 1).join("\n")}\n\n`;
        }
        sync();
    };
    const sync = () => {
        layer.scrollTop = editor.scrollTop;
        layer.scrollLeft = editor.scrollLeft;
        gutter.scrollTop = editor.scrollTop;
    };

    editor.paint = paint;
    editor.addEventListener("input", paint);
    editor.addEventListener("scroll", sync);
    editor.addEventListener("keydown", handleEditorKey);
    paint();
}

export function setEditorValue(editor, value) {
    editor.value = value;
    editor.paint?.();
}
