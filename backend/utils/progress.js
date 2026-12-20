/**
 * What a student has finished, and how percentages are calculated.
 */
const { unwrap } = require("./database");

/** Part of a total as a whole percentage. 0 when there is nothing to count. */
function percent(part, total) {
    return total ? Math.round((part / total) * 100) : 0;
}

/** Average of quiz attempts in percent, or `empty` when there are none. */
function averageScore(attempts, empty) {
    if (!attempts.length) return empty;
    const sum = attempts.reduce((total, attempt) => total + (attempt.score / attempt.total_questions) * 100, 0);
    return Math.round(sum / attempts.length);
}

/** The ids of every lesson that the logged-in student completed, as a Set. */
async function getCompletedLessonIds(req) {
    const rows = unwrap(await req.db
        .from("lesson_progress")
        .select("lesson_id")
        .eq("user_id", req.user.id)
        .eq("completed", true));
    return new Set(rows.map(row => row.lesson_id));
}

module.exports = { percent, averageScore, getCompletedLessonIds };
