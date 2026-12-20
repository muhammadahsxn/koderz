/**
 * Turns the plain text of a lesson into HTML.
 */
import { escapeHTML } from "./html.js";

/**
 * Turns lesson text into safe HTML. Lessons use a tiny format:
 *   blank line   -> new paragraph
 *   "## Title"   -> sub-heading
 *   "- item"     -> bullet list
 *   `code`       -> inline code
 * Everything is escaped first, so lesson text can never inject HTML.
 */
export function renderLessonContent(text) {
    const inline = line => escapeHTML(line).replace(/`([^`]+)`/g, "<code>$1</code>");
    const blocks = String(text || "").replace(/\r\n/g, "\n").split(/\n\s*\n/);

    return blocks.map(block => {
        const lines = block.split("\n").filter(line => line.trim() !== "");
        let html = "";
        let listItems = [];
        let paragraph = [];

        const flushList = () => {
            if (listItems.length) html += `<ul>${listItems.map(item => `<li>${item}</li>`).join("")}</ul>`;
            listItems = [];
        };
        const flushParagraph = () => {
            if (paragraph.length) html += `<p>${paragraph.join(" ")}</p>`;
            paragraph = [];
        };

        for (const raw of lines) {
            const line = raw.trim();
            if (line.startsWith("## ")) {
                flushList(); flushParagraph();
                html += `<h3>${inline(line.slice(3))}</h3>`;
            } else if (line.startsWith("- ")) {
                flushParagraph();
                listItems.push(inline(line.slice(2)));
            } else {
                flushList();
                paragraph.push(inline(line));
            }
        }
        flushList(); flushParagraph();
        return html;
    }).join("");
}
