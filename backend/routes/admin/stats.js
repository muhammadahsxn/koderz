/**
 * GET /api/admin/stats -> how many users, lessons, questions, ... there are
 */
const express = require("express");
const { supabaseAdmin } = require("../../config/supabase");
const { isMissingTable } = require("../../utils/database");

const router = express.Router();

// head: true + count: "exact" returns only the number of rows.
async function countRows(table, { optional = false } = {}) {
    const { count, error, status } = await supabaseAdmin.from(table).select("*", { count: "exact", head: true });
    if (!error) return count;
    // A head request has no error body, so a missing table can also be a plain 404.
    if (optional && (isMissingTable(error) || status === 404)) return null;
    throw error;
}

router.get("/", async (req, res) => {
    // These come from database/migrations/03. Without them the rest still works.
    const optional = { optional: true };
    const [
        users, courses, lessons, exercises, quiz_attempts, lesson_completions,
        challenges, game_levels, templates
    ] = await Promise.all([
        countRows("profiles"), countRows("courses"), countRows("lessons"),
        countRows("exercises"), countRows("quiz_attempts"), countRows("lesson_progress"),
        countRows("challenges", optional), countRows("game_levels", optional), countRows("playground_templates", optional)
    ]);

    res.json({
        stats: {
            challenges, game_levels, templates,
            users, courses, lessons, exercises, quiz_attempts, lesson_completions
        }
    });
});

module.exports = router;
