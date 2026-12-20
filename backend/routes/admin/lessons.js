/**
 * /api/admin/lessons -> list, add, edit and delete lessons.
 * The routes themselves are in crudRouter.js.
 */
const createCrudRouter = require("./crudRouter");
const { parseId, parseWhole, requireText, optionalText } = require("../../utils/validation");

function readLesson(body = {}) {
    return {
        lesson_order: parseWhole(body.lesson_order, "Lesson order", 1, 999),
        course_id: parseId(body.course_id, "course"),
        title: requireText(body.title, "Title", { min: 3, max: 150 }),
        content: requireText(body.content, "Content", { min: 10, max: 20000 }),
        code_example: optionalText(body.code_example, "Code example", { max: 20000 })
    };
}

module.exports = createCrudRouter({
    table: "lessons",
    columns: "id, course_id, title, content, code_example, lesson_order, updated_at, courses(title)",
    order: ["course_id", "lesson_order", "id"],
    one: "lesson",
    many: "lessons",
    label: "Lesson",
    added: "Lesson created.",
    read: readLesson,
    // The admin's own client, so RLS checks is_admin() once more.
    client: req => req.db
});
