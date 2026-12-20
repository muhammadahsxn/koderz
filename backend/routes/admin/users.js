/**
 * GET /api/admin/users -> every registered user with their activity
 */
const express = require("express");
const { supabaseAdmin } = require("../../config/supabase");
const { unwrap } = require("../../utils/database");
const { averageScore } = require("../../utils/progress");

const router = express.Router();

router.get("/", async (req, res) => {
    // RLS lets admins read every profile, so the admin's own client is enough.
    const [profiles, progress, attempts] = (await Promise.all([
        req.db.from("profiles").select("id, full_name, email, role, created_at").order("created_at", { ascending: false }),
        supabaseAdmin.from("lesson_progress").select("user_id"),
        supabaseAdmin.from("quiz_attempts").select("user_id, score, total_questions")
    ])).map(unwrap);

    const users = profiles.map(user => {
        const userAttempts = attempts.filter(attempt => attempt.user_id === user.id);
        return {
            ...user,
            lessons_completed: progress.filter(row => row.user_id === user.id).length,
            quiz_attempts: userAttempts.length,
            average_score: averageScore(userAttempts, null)
        };
    });

    res.json({ users });
});

module.exports = router;
