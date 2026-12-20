/**
 * Tests of the files themselves: every link, script and style exists, and the
 * game levels in the database files can be solved.
 */
const { test } = require("node:test");
const assert = require("node:assert/strict");
const fs = require("fs");
const path = require("path");

const ROOT = path.join(__dirname, "..");
const FRONTEND = path.join(ROOT, "frontend");
const read = (...parts) => fs.readFileSync(path.join(...parts), "utf8").replace(/\r\n/g, "\n");
const filesIn = (folder, ending) => fs.readdirSync(folder, { recursive: true })
    .map(name => path.join(folder, name)).filter(name => name.endsWith(ending));
const exists = (file, from) => assert.ok(fs.existsSync(file), `${path.relative(ROOT, from)} needs ${path.relative(ROOT, file)}`);

test("every page loads files that exist", () => {
    for (const page of filesIn(FRONTEND, ".html")) {
        for (const [, address] of read(page).matchAll(/(?:href|src)="([^"#?:]+)[^"]*"/g)) {
            if (!address.startsWith("http")) exists(path.join(FRONTEND, address), page);
        }
    }
});

test("every script imports names that exist, and links to pages that exist", () => {
    for (const file of filesIn(path.join(FRONTEND, "js"), ".js")) {
        const code = read(file);
        for (const [, names, from] of code.matchAll(/^import \{ ([^}]+) \} from "([^"]+)";$/gm)) {
            const target = path.join(path.dirname(file), from);
            exists(target, file);
            for (const name of names.split(", ")) {
                assert.match(read(target), new RegExp(`^export (async )?(function|const|let) ${name}\\b`, "m"), `${from} exports ${name}`);
            }
        }
        for (const [, page] of code.matchAll(/["'`]([\w-]+\.html)/g)) exists(path.join(FRONTEND, page), file);
    }
});

test("style.css loads every stylesheet once", () => {
    const css = path.join(FRONTEND, "css");
    const loaded = [...read(css, "style.css").matchAll(/@import url\("([^"]+)"\)/g)].map(match => path.join(css, match[1]));
    const all = filesIn(css, ".css").filter(file => path.basename(file) !== "style.css");
    assert.deepEqual(loaded.sort(), all.sort());
});

test("student code always runs in a locked iframe", () => {
    for (const file of [...filesIn(FRONTEND, ".html"), ...filesIn(path.join(FRONTEND, "js"), ".js")]) {
        for (const [, rights] of read(file).matchAll(/sandbox(?:=|", )"([^"]*)"/g)) {
            assert.match(rights, /^allow-scripts( allow-modals)?$/, path.relative(ROOT, file));
        }
    }
});

test("every game level can be solved, with three stars, and not by the starter code", async () => {
    const { simulateGarden, countBlocks } = await import("../frontend/js/features/game-engine.js");
    const sql = read(ROOT, "database", "seeds", "07_practice_content.sql");
    const [, names, rows] = sql.match(/insert into public\.game_levels\s+\(([^)]+)\)\nvalues\n([\s\S]*?)\non conflict/);
    const columns = names.split(",").map(name => name.trim());
    const values = [...rows.matchAll(/\$k\$([\s\S]*?)\$k\$(::jsonb)?|(\d+)/g)]
        .map(([, text, json, number]) => number !== undefined ? Number(number) : json ? JSON.parse(text) : text);

    const levels = [];
    for (let i = 0; i < values.length; i += columns.length) {
        levels.push(Object.fromEntries(columns.map((name, index) => [name, values[i + index]])));
    }
    assert.equal(levels.length, 12);
    assert.ok(simulateGarden("while (true) { left(); }", ["..1"], [0, 0, 1]).endless, "an endless loop is noticed");

    for (const level of levels) {
        const wins = code => level.maps.every(map => simulateGarden(code, map, [level.start_x, level.start_y, level.direction]).won);
        assert.ok(wins(level.solution), `${level.title}: the solution works`);
        assert.ok(!wins(level.starter), `${level.title}: the starter code is not finished yet`);
        assert.ok(countBlocks(level.solution) <= level.par, `${level.title}: three stars are possible`);
    }
});
