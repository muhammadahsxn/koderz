/**
 * Lesson routes.
 *   GET    /api/lessons/:id            -> lesson content, prev/next links, completion state
 *   POST   /api/lessons/:id/complete   -> mark lesson completed
 *   DELETE /api/lessons/:id/complete   -> mark lesson not completed
 */
const express = require("express");
const requireAuth = require("../middleware/requireAuth");
const HttpError = require("../utils/httpError");
const { unwrap } = require("../utils/database");
const { getCompletedLessonIds } = require("../utils/progress");
const { parseId } = require("../utils/validation");

const router = express.Router();

router.use(requireAuth);

router.get("/:id", async (req, res) => {
    const lessonId = parseId(req.params.id, "lesson id");

    const lesson = unwrap(await req.db
        .from("lessons")
        .select("id, course_id, title, content, code_example, lesson_order, updated_at, courses(id, title, slug)")
        .eq("id", lessonId)
        .maybeSingle());
    if (!lesson) throw new HttpError(404, "Lesson not found.");

    // Sibling lessons give us the sidebar plus previous/next buttons.
    const [siblingsResult, completedIds] = await Promise.all([
        req.db.from("lessons").select("id, title, lesson_order")
            .eq("course_id", lesson.course_id).order("lesson_order").order("id"),
        getCompletedLessonIds(req)
    ]);

    const siblings = unwrap(siblingsResult).map(item => ({ ...item, completed: completedIds.has(item.id) }));
    const index = siblings.findIndex(item => item.id === lesson.id);

    res.json({
        lesson: {
            id: lesson.id,
            course_id: lesson.course_id,
            title: lesson.title,
            content: lesson.content,
            code_example: lesson.code_example,
            lesson_order: lesson.lesson_order,
            completed: completedIds.has(lesson.id)
        },
        course: lesson.courses,
        lessons: siblings,
        position: index + 1,
        previous: siblings[index - 1] || null,
        next: siblings[index + 1] || null
    });
});

router.post("/:id/complete", async (req, res) => {
    const lessonId = parseId(req.params.id, "lesson id");

    // Make sure the lesson exists (gives a clean 404 instead of an FK error).
    const lesson = unwrap(await req.db
        .from("lessons").select("id").eq("id", lessonId).maybeSingle());
    if (!lesson) throw new HttpError(404, "Lesson not found.");

    // upsert + the UNIQUE(user_id, lesson_id) constraint = never duplicates.
    unwrap(await req.db
        .from("lesson_progress")
        .upsert(
            { user_id: req.user.id, lesson_id: lessonId, completed: true, completed_at: new Date().toISOString() },
            { onConflict: "user_id,lesson_id" }
        ));
    res.json({ message: "Lesson marked as completed.", completed: true });
});

router.delete("/:id/complete", async (req, res) => {
    const lessonId = parseId(req.params.id, "lesson id");

    unwrap(await req.db
        .from("lesson_progress")
        .delete()
        .eq("user_id", req.user.id)
        .eq("lesson_id", lessonId));
    res.json({ message: "Lesson marked as not completed.", completed: false });
});

module.exports = router;
