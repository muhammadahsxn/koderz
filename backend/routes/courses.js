/**
 * Course routes.
 *   GET /api/courses       -> all courses with lesson/quiz counts and the
 *                             student's progress in each
 *   GET /api/courses/:id   -> one course and its ordered list of lessons
 */
const express = require("express");
const requireAuth = require("../middleware/requireAuth");
const { supabaseAdmin } = require("../config/supabase");
const HttpError = require("../utils/httpError");
const { unwrap } = require("../utils/database");
const { percent, getCompletedLessonIds } = require("../utils/progress");
const { parseId } = require("../utils/validation");
const { QUIZ_LENGTH } = require("../utils/quiz");

const router = express.Router();

router.use(requireAuth);

router.get("/", async (req, res) => {
    const [completedIds, ...results] = await Promise.all([
        getCompletedLessonIds(req),
        req.db.from("courses").select("id, slug, title, description, course_order").order("course_order"),
        req.db.from("lessons").select("id, course_id"),
        // Only counting questions here, never sending them.
        supabaseAdmin.from("exercises").select("course_id")
    ]);
    const [allCourses, allLessons, allQuestions] = results.map(unwrap);

    const courses = allCourses.map(course => {
        const lessons = allLessons.filter(lesson => lesson.course_id === course.id);
        const completed = lessons.filter(lesson => completedIds.has(lesson.id)).length;
        return {
            ...course,
            lesson_count: lessons.length,
            completed_count: completed,
            // The number of questions in one quiz, not all that exist
            question_count: Math.min(QUIZ_LENGTH, allQuestions.filter(q => q.course_id === course.id).length),
            progress: percent(completed, lessons.length)
        };
    });

    res.json({ courses });
});

router.get("/:id", async (req, res) => {
    const courseId = parseId(req.params.id, "course id");

    const [completedIds, courseResult, lessonsResult, questionsResult] = await Promise.all([
        getCompletedLessonIds(req),
        req.db.from("courses").select("id, slug, title, description").eq("id", courseId).maybeSingle(),
        req.db.from("lessons").select("id, title, lesson_order").eq("course_id", courseId)
            .order("lesson_order").order("id"),
        // Only the number of questions, never the questions themselves.
        supabaseAdmin.from("exercises").select("id", { count: "exact", head: true }).eq("course_id", courseId)
    ]);
    const [course, courseLessons] = [courseResult, lessonsResult, questionsResult].map(unwrap);
    if (!course) throw new HttpError(404, "Course not found.");

    const lessons = courseLessons.map(lesson => ({
        ...lesson,
        completed: completedIds.has(lesson.id)
    }));

    res.json({ course, lessons, question_count: Math.min(QUIZ_LENGTH, questionsResult.count || 0) });
});

module.exports = router;
