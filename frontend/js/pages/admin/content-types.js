/**
 * Describes the challenges, game levels and templates of the admin page: the
 * columns of the table, the fields of the form and how to test one. content.js
 * builds the tabs from this. The server checks everything again.
 */
import { runChallengeChecks } from "../../features/challenge-runner.js";
import { countBlocks } from "../../features/game-engine.js";
import { runProgram } from "../../features/game-runner.js";

const toLines = maps => maps.map(map => map.join("\n")).join("\n\n");
const toMaps = text => text.trim().split(/\n\s*\n/).map(map => map.split("\n").map(row => row.trim()));

export const CONTENT = {
    challenges: {
        title: "Code challenges", one: "challenge",
        columns: [["#", item => item.sort_order], ["Title", item => item.title], ["Language", item => ({ html: "HTML", css: "CSS", js: "JavaScript" })[item.language]], ["Checks", item => item.checks.length]],
        fields: [
            { name: "language", label: "The student writes", options: { html: "HTML", css: "CSS", js: "JavaScript" } },
            { name: "difficulty", label: "Difficulty", number: true, options: { 1: "Easy (1 star)", 2: "Medium (2 stars)", 3: "Hard (3 stars)" } },
            { name: "sort_order", label: "Order", number: true, value: 10, hint: "Lower numbers come first." },
            { name: "title", label: "Title" },
            { name: "task", label: "Task", rows: 3 },
            { name: "hint", label: "Hint (optional)", rows: 2 },
            { name: "page_html", label: "The page (CSS and JavaScript challenges)", code: true, hint: "The HTML that the student's code works on. Leave empty for HTML challenges." },
            { name: "starter", label: "Starter code (optional)", code: true },
            { name: "solution", label: "Solution", code: true, hint: "Only admins see this. It is used to test the checks." },
            { name: "checks", label: "Checks", checks: true, hint: "A test is JavaScript that is true when the student got it right, like: document.querySelectorAll(\"h1\").length === 1" }
        ],
        preview: id => `challenges.html?id=${id}`,
        async test(item) {
            const solved = await runChallengeChecks(item, item.solution);
            const failed = item.checks.filter((_, index) => !solved[index]).map(check => check.text);
            if (failed.length) return `The solution does not pass: ${failed.join("; ")}.`;
            const started = await runChallengeChecks(item, item.starter);
            return started.every(Boolean) ? "The starter code already passes every check." : "";
        }
    },
    "game-levels": {
        title: "Beeline levels", one: "level",
        columns: [["#", item => item.sort_order], ["Title", item => item.title], ["Teaches", item => item.teaches], ["Gardens", item => item.maps.length]],
        fields: [
            { name: "title", label: "Title" },
            { name: "teaches", label: "Teaches", hint: "For example: for loops" },
            { name: "goal", label: "Goal", rows: 3 },
            { name: "sort_order", label: "Order", number: true, value: 10, hint: "Lower numbers come first." },
            { name: "maps", label: "Gardens", code: true, read: toMaps, show: toLines, hint: ". grass, # hedge, ~ pond, 1-9 a flower that needs that many pollinate(). Put an empty line between gardens. The program must work in all of them." },
            { name: "start_x", label: "Start column (0 is the left one)", number: true, value: 0 },
            { name: "start_y", label: "Start row (0 is the top one)", number: true, value: 0 },
            { name: "direction", label: "The bee looks", number: true, value: 1, options: { 0: "Up", 1: "Right", 2: "Down", 3: "Left" } },
            { name: "par", label: "Blocks for three stars", number: true, value: 5 },
            { name: "starter", label: "Starter code (optional)", code: true },
            { name: "solution", label: "Solution", code: true, hint: "Only admins see this. It is used to test the level." }
        ],
        preview: () => "play.html",
        async test(item) {
            const start = [item.start_x, item.start_y, item.direction];
            const { results, error } = await runProgram(item.solution, item.maps, start);
            if (error) return error;
            const lost = results.findIndex(result => !result.won);
            if (lost >= 0) return `The solution does not work in garden ${lost + 1}: ${results[lost].message}`;
            const blocks = countBlocks(item.solution);
            if (blocks > item.par) return `The solution uses ${blocks} blocks, but three stars needs ${item.par} or fewer.`;
            const started = await runProgram(item.starter, item.maps, start);
            return started.results?.every(result => result.won) ? "The starter code already solves this level." : "";
        }
    },
    templates: {
        title: "Playground templates", one: "template",
        columns: [["#", item => item.sort_order], ["Name", item => item.name], ["Description", item => item.about]],
        fields: [
            { name: "name", label: "Name" },
            { name: "about", label: "Description", rows: 2 },
            { name: "tone", label: "Card color", options: { html: "Pink", css: "Lavender", javascript: "Peach", other: "Mint" } },
            { name: "sort_order", label: "Order", number: true, value: 10, hint: "The first template is what new visitors see in the playground." },
            { name: "html", label: "HTML", code: true },
            { name: "css", label: "CSS", code: true },
            { name: "js", label: "JavaScript", code: true }
        ],
        preview: () => "playground.html"
    }
};
