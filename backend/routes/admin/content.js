/**
 * Admin routes for the content of the practice pages. :type is one of
 * challenges, game-levels or templates.
 *   GET    /api/admin/content/:type       -> all rows, solutions included
 *   POST   /api/admin/content/:type       -> add one
 *   PUT    /api/admin/content/:type/:id   -> edit one
 *   DELETE /api/admin/content/:type/:id   -> delete one, and the stars students have for it
 */
const express = require("express");
const { supabaseAdmin } = require("../../config/supabase");
const HttpError = require("../../utils/httpError");
const { unwrap, isMissingTable } = require("../../utils/database");
const { parseId, requireText, optionalText, optionalCode, parseWhole, parseChoice } = require("../../utils/validation");

const router = express.Router();

const CODE = { max: 20000 };
const order = body => parseWhole(body.sort_order, "Order", 1, 9999);

function readChallenge(body) {
    if (!Array.isArray(body.checks) || body.checks.length < 1 || body.checks.length > 12) {
        throw new HttpError(400, "A challenge needs 1 to 12 checks.");
    }
    return {
        language: parseChoice(body.language, "Language", ["html", "css", "js"]),
        difficulty: parseWhole(body.difficulty, "Difficulty", 1, 3),
        title: requireText(body.title, "Title", { min: 3, max: 150 }),
        task: requireText(body.task, "Task", { min: 10, max: 1000 }),
        hint: optionalText(body.hint, "Hint", { max: 1000 }),
        page_html: optionalCode(body.page_html, "Page HTML", CODE),
        starter: optionalCode(body.starter, "Starter code", CODE),
        solution: optionalCode(body.solution, "Solution", CODE),
        checks: body.checks.map((check, index) => ({
            text: requireText(check?.text, `Text of check ${index + 1}`, { max: 200 }),
            test: requireText(check?.test, `Test of check ${index + 1}`, { max: 4000 })
        })),
        sort_order: order(body)
    };
}

function readLevel(body) {
    const start_x = parseWhole(body.start_x, "Start column", 0, 15);
    const start_y = parseWhole(body.start_y, "Start row", 0, 11);

    if (!Array.isArray(body.maps) || body.maps.length < 1 || body.maps.length > 5) {
        throw new HttpError(400, "A level needs 1 to 5 gardens.");
    }
    body.maps.forEach((map, index) => {
        const name = `Garden ${index + 1}`;
        if (!Array.isArray(map) || map.length < 1 || map.length > 12 || !map.every(row => typeof row === "string" && /^[.#~1-9]{1,16}$/.test(row))) {
            throw new HttpError(400, `${name}: use up to 12 rows of up to 16 tiles, with only . # ~ and 1-9.`);
        }
        if (map.some(row => row.length !== map[0].length)) throw new HttpError(400, `${name}: every row must be equally long.`);
        if (!/[1-9]/.test(map.join(""))) throw new HttpError(400, `${name} needs at least one flower.`);
        const tile = map[start_y]?.[start_x];
        if (tile === undefined || tile === "#") throw new HttpError(400, `${name}: the bee must start inside the garden, not on a hedge.`);
    });

    return {
        title: requireText(body.title, "Title", { min: 3, max: 150 }),
        teaches: optionalText(body.teaches, "Teaches", { max: 150 }),
        goal: requireText(body.goal, "Goal", { min: 10, max: 1000 }),
        starter: optionalCode(body.starter, "Starter code", CODE),
        solution: optionalCode(body.solution, "Solution", CODE),
        start_x,
        start_y,
        direction: parseWhole(body.direction, "Direction", 0, 3),
        par: parseWhole(body.par, "Blocks for three stars", 1, 200),
        maps: body.maps,
        sort_order: order(body)
    };
}

function readTemplate(body) {
    const template = {
        name: requireText(body.name, "Name", { min: 3, max: 150 }),
        about: optionalText(body.about, "Description", { max: 300 }),
        tone: parseChoice(body.tone, "Color", ["html", "css", "javascript", "other"]),
        html: optionalCode(body.html, "HTML", CODE),
        css: optionalCode(body.css, "CSS", CODE),
        js: optionalCode(body.js, "JavaScript", CODE),
        sort_order: order(body)
    };
    if (![template.html, template.css, template.js].some(code => code.trim())) {
        throw new HttpError(400, "A template needs some code.");
    }
    return template;
}

// `stars` is how the saved stars of an item start, see practice_progress.
const TYPES = {
    challenges: { table: "challenges", name: "Challenge", read: readChallenge, stars: "challenge" },
    "game-levels": { table: "game_levels", name: "Level", read: readLevel, stars: "game" },
    templates: { table: "playground_templates", name: "Template", read: readTemplate }
};

router.param("type", (req, res, next, type) => {
    req.content = Object.hasOwn(TYPES, type) ? TYPES[type] : null;
    next(req.content ? undefined : new HttpError(404, "Unknown kind of content."));
});

router.get("/:type", async (req, res) => {
    const items = unwrap(await supabaseAdmin.from(req.content.table).select("*").order("sort_order").order("id"));
    res.json({ items });
});

router.post("/:type", async (req, res) => {
    const { table, name, read } = req.content;
    const item = unwrap(await supabaseAdmin.from(table).insert(read(req.body || {})).select().single());
    res.status(201).json({ message: `${name} added.`, item });
});

router.put("/:type/:id", async (req, res) => {
    const { table, name, read } = req.content;
    const id = parseId(req.params.id);
    const item = unwrap(await supabaseAdmin.from(table).update(read(req.body || {})).eq("id", id).select().maybeSingle());
    if (!item) throw new HttpError(404, `${name} not found.`);
    res.json({ message: `${name} updated.`, item });
});

router.delete("/:type/:id", async (req, res) => {
    const { table, name, stars } = req.content;
    const id = parseId(req.params.id);
    const deleted = unwrap(await supabaseAdmin.from(table).delete().eq("id", id).select("id"));
    if (!deleted.length) throw new HttpError(404, `${name} not found.`);

    if (stars) {
        const { error } = await supabaseAdmin.from("practice_progress").delete().eq("item_id", `${stars}-${id}`);
        if (error && !isMissingTable(error)) throw error;
    }
    res.json({ message: `${name} deleted.` });
});

module.exports = router;
