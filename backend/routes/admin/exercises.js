/**
 * /api/admin/exercises -> list, add, edit and delete quiz questions, answers
 * included. The routes themselves are in crudRouter.js.
 */
const createCrudRouter = require("./crudRouter");
const { supabaseAdmin } = require("../../config/supabase");
const { parseId, parseOption, requireText, optionalText } = require("../../utils/validation");

function readQuestion(body = {}) {
    return {
        course_id: parseId(body.course_id, "course"),
        question: requireText(body.question, "Question", { min: 5, max: 500 }),
        option_a: requireText(body.option_a, "Option A", { max: 200 }),
        option_b: requireText(body.option_b, "Option B", { max: 200 }),
        option_c: requireText(body.option_c, "Option C", { max: 200 }),
        option_d: requireText(body.option_d, "Option D", { max: 200 }),
        correct_answer: parseOption(body.correct_answer, "Correct answer"),
        explanation: optionalText(body.explanation, "Explanation", { max: 1000 })
    };
}

module.exports = createCrudRouter({
    table: "exercises",
    columns: "id, course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation, courses(title)",
    order: ["course_id", "id"],
    one: "exercise",
    many: "exercises",
    label: "Question",
    added: "Question added.",
    read: readQuestion,
    // Only the server may touch this table, because it holds the answers.
    client: () => supabaseAdmin
});
