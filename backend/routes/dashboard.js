/**
 * GET /api/dashboard
 * Everything the student dashboard needs, calculated from real records:
 * profile, totals, per-course progress, recent quiz scores and the next
 * lesson to continue with.
 */
const express = require("express");
const requireAuth = require("../middleware/requireAuth");
const { supabaseAdmin } = require("../config/supabase");
const { unwrap, isMissingTable } = require("../utils/database");
const { percent, averageScore } = require("../utils/progress");

const router = express.Router();

// A certificate needs every lesson of the course and this score on its quiz.
const CERTIFICATE_SCORE = 70;

// Ids of the challenges or game levels, or null while that table does not exist yet.
async function contentIds(table) {
    const { data, error } = await supabaseAdmin.from(table).select("id");
    if (isMissingTable(error)) return null;
    if (error) throw error;
    return data.map(row => row.id);
}

router.get("/", requireAuth, async (req, res) => {
    const [levelIds, challengeIds, ...results] = await Promise.all([
        contentIds("game_levels"),
        contentIds("challenges"),
        req.db.from("profiles").select("full_name, email, role, created_at").eq("id", req.user.id).maybeSingle(),
        req.db.from("courses").select("id, slug, title, description, course_order").order("course_order"),
        req.db.from("lessons").select("id, course_id, title, lesson_order").order("lesson_order").order("id"),
        req.db.from("lesson_progress").select("lesson_id, completed_at")
            .eq("user_id", req.user.id).eq("completed", true).order("completed_at", { ascending: false }),
        req.db.from("quiz_attempts").select("id, course_id, score, total_questions, attempted_at")
            .eq("user_id", req.user.id).order("attempted_at", { ascending: false })
    ]);
    const [profile, allCourses, lessons, progress, attempts] = results.map(unwrap);

    const completedIds = new Set(progress.map(p => p.lesson_id));
    const courseTitle = id => allCourses.find(c => c.id === id)?.title || "Course";

    const courses = allCourses.map(course => {
        const courseLessons = lessons.filter(l => l.course_id === course.id);
        const done = courseLessons.filter(l => completedIds.has(l.id)).length;
        const courseAttempts = attempts.filter(a => a.course_id === course.id);
        const best = courseAttempts.reduce(
            (max, a) => Math.max(max, percent(a.score, a.total_questions)), 0);

        // The certificate is dated on the day the last requirement was met.
        const passed = courseAttempts.filter(a => (a.score / a.total_questions) * 100 >= CERTIFICATE_SCORE);
        let certificateDate = null;
        if (courseLessons.length && done === courseLessons.length && passed.length) {
            const lessonIds = new Set(courseLessons.map(l => l.id));
            const finished = progress.filter(p => lessonIds.has(p.lesson_id)).map(p => Date.parse(p.completed_at));
            const firstPass = Math.min(...passed.map(a => Date.parse(a.attempted_at)));
            certificateDate = new Date(Math.max(firstPass, ...finished)).toISOString();
        }

        return {
            id: course.id,
            slug: course.slug,
            title: course.title,
            lesson_count: courseLessons.length,
            completed_count: done,
            progress: percent(done, courseLessons.length),
            best_quiz_score: courseAttempts.length ? best : null,
            certificate_date: certificateDate,
            // First lesson not yet completed in this course
            next_lesson: courseLessons.find(l => !completedIds.has(l.id)) || null,
            // The next few, for the "Up next" cards
            upcoming: courseLessons
                .map((l, index) => ({ id: l.id, title: l.title, number: index + 1, completed: completedIds.has(l.id) }))
                .filter(l => !l.completed)
                .slice(0, 4)
        };
    });

    // "Continue learning": the course of the most recently completed lesson,
    // otherwise the first course that still has unfinished lessons.
    const lastDone = progress[0] && lessons.find(l => l.id === progress[0].lesson_id);
    let continueCourse = lastDone && courses.find(c => c.id === lastDone.course_id && c.next_lesson);
    if (!continueCourse) continueCourse = courses.find(c => c.next_lesson) || null;

    res.json({
        profile,
        stats: {
            completed_lessons: completedIds.size,
            total_lessons: lessons.length,
            overall_progress: percent(completedIds.size, lessons.length),
            quiz_attempts: attempts.length,
            average_score: averageScore(attempts, 0)
        },
        courses,
        // What exists, so the browser can say "3 of 12 levels"
        practice: { level_ids: levelIds, challenge_ids: challengeIds },
        // Plain timestamps. The browser groups them into days and counts the
        // streak, because only it knows the student's time zone.
        activity: {
            lessons: progress.map(p => p.completed_at),
            quizzes: attempts.map(a => a.attempted_at)
        },
        continue_learning: continueCourse
            ? { course_id: continueCourse.id, course_title: continueCourse.title, lesson: continueCourse.next_lesson }
            : null,
        recent_quizzes: attempts.slice(0, 5).map(a => ({
            ...a,
            course_title: courseTitle(a.course_id),
            percentage: percent(a.score, a.total_questions)
        }))
    });
});

module.exports = router;
