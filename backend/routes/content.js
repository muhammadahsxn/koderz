/**
 * Public learning content that is stored in the database:
 *   GET /api/content/challenges      -> the list (no checks)
 *   GET /api/content/challenges/:id  -> one challenge with its checks
 *   GET /api/content/game-levels     -> all Beeline levels
 *   GET /api/content/templates       -> all playground templates
 *
 * These pages also work without an account, so there is no login check here.
 * Only the server may read the tables. Name every column: the solutions must
 * never be sent from this file.
 */
const express = require("express");
const { supabaseAdmin } = require("../config/supabase");
const HttpError = require("../utils/httpError");
const { unwrap } = require("../utils/database");
const { parseId } = require("../utils/validation");

const router = express.Router();

async function list(table, columns) {
    return unwrap(await supabaseAdmin.from(table).select(columns).order("sort_order").order("id"));
}

router.get("/challenges", async (req, res) => {
    res.json({ challenges: await list("challenges", "id, language, difficulty, title") });
});

router.get("/challenges/:id", async (req, res) => {
    const id = parseId(req.params.id, "challenge id");
    const [result, all] = await Promise.all([
        supabaseAdmin.from("challenges")
            .select("id, language, difficulty, title, task, hint, page_html, starter, checks")
            .eq("id", id).maybeSingle(),
        list("challenges", "id")
    ]);
    const challenge = unwrap(result);
    if (!challenge) throw new HttpError(404, "Challenge not found.");

    const next = all[all.findIndex(item => item.id === id) + 1];
    res.json({ challenge, next_id: next ? next.id : null });
});

router.get("/game-levels", async (req, res) => {
    res.json({
        levels: await list("game_levels", "id, title, teaches, goal, starter, start_x, start_y, direction, par, maps")
    });
});

router.get("/templates", async (req, res) => {
    res.json({ templates: await list("playground_templates", "id, name, about, tone, html, css, js") });
});

module.exports = router;
