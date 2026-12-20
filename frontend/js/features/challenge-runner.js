/**
 * Builds the page that shows a challenge and runs its checks. Used by the
 * challenges page and the admin page.
 *
 * A challenge comes from the database: { language, page_html, checks, ... }.
 * Each check is { text, test }. The test is one JavaScript expression, or
 * several lines that end in "return". It passes when the result is truthy.
 * Everything here runs inside a sandboxed iframe, never in Koderz itself.
 */
/** One HTML page with the fixed parts, the student's code and (when runId is set) the checks. */
export function buildChallengePage(challenge, code, runId) {
    const html = challenge.language === "html" ? code : challenge.page_html;
    const css = challenge.language === "css" ? code.replace(/<\/style/gi, "<\\/style") : "";
    const js = challenge.language === "js" ? code.replace(/<\/script/gi, "<\\/script") : "";
    const tests = JSON.stringify(challenge.checks.map(check => check.test)).replace(/</g, "\\u003c");
    // Put the checks in the head so broken student HTML can't swallow them
    const checks = runId === null ? "" : `<script>
addEventListener("error", event => { window.koderzError ??= event.message; });
addEventListener("load", function run(event, tries = 40) {
    // A new frame can be loaded before it has a size, and then every element measures 0
    if (!document.documentElement.offsetWidth && tries) return setTimeout(run, 25, event, tries - 1);
    const prepare = test => {
        try { return new Function("return (" + test + "\\n);"); } catch { return new Function(test); }
    };
    const results = ${tests}.map(test => {
        try { return Boolean(prepare(test)()); } catch (error) { return false; }
    });
    parent.postMessage({ source: "koderz-checks", runId: ${runId}, results, error: window.koderzError }, "*");
});
<\/script>`;
    return `<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8">${checks}
<style>body { font-family: Arial, sans-serif; padding: 16px; color: #14121a; }</style>
</head><body>${html}<style>${css}</style>${js ? `<script>${js}<\/script>` : ""}</body></html>`;
}

/** Runs the checks out of sight. Resolves to one true or false per check. */
export function runChallengeChecks(challenge, code) {
    return new Promise(resolve => {
        const frame = document.createElement("iframe");
        frame.setAttribute("sandbox", "allow-scripts");
        frame.title = "Check runner";
        // Off screen, not hidden: the CSS checks measure real sizes
        frame.style.cssText = "position:fixed;left:-9999px;top:0;width:800px;height:600px;border:0";

        const finish = results => {
            clearTimeout(timer);
            removeEventListener("message", listen);
            frame.remove();
            resolve(challenge.checks.map((_, index) => results[index] === true));
        };
        const listen = event => {
            if (event.source === frame.contentWindow && event.data?.source === "koderz-checks") finish(event.data.results);
        };
        const timer = setTimeout(() => finish([]), 4000);
        addEventListener("message", listen);
        frame.srcdoc = buildChallengePage(challenge, code, 1);
        document.body.append(frame);
    });
}
