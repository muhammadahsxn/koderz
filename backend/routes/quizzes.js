/**
 * Quiz (exercise) routes.
 *   GET  /api/quizzes/:courseId          -> questions WITHOUT answers
 *   POST /api/quizzes/:courseId/submit   -> grade answers, save attempt, return results
 *   GET  /api/quizzes/attempts/me        -> the student's recent attempts
 *
 * How grading stays honest, in plain English:
 * students never receive the answer key. They send their choices here,
 * the server compares them with the key (read with the secret key), and
 * the server itself saves the score. A student cannot edit their score
 * because RLS gives them no permission to insert quiz_attempts.
 */
const express = require("express");
const requireAuth = require("../middleware/requireAuth");
const { supabaseAdmin } = require("../config/supabase");
const HttpError = require("../utils/httpError");
const { unwrap } = require("../utils/database");
const { percent } = require("../utils/progress");
const { parseId, parseOption } = require("../utils/validation");
const { pickQuestions } = require("../utils/quiz");

const router = express.Router();

router.use(requireAuth);

// How often this student finished this quiz (decides which questions they get).
async function countAttempts(req, courseId) {
    const { count, error } = await supabaseAdmin
        .from("quiz_attempts")
        .select("id", { count: "exact", head: true })
        .eq("user_id", req.user.id)
        .eq("course_id", courseId);
    if (error) throw error;
    return count || 0;
}

router.get("/attempts/me", async (req, res) => {
    const attempts = unwrap(await req.db
        .from("quiz_attempts")
        .select("id, course_id, score, total_questions, attempted_at, courses(title)")
        .eq("user_id", req.user.id)
        .order("attempted_at", { ascending: false })
        .limit(200));
    res.json({ attempts });
});

router.get("/:courseId", async (req, res) => {
    const courseId = parseId(req.params.courseId, "course id");

    const course = unwrap(await req.db
        .from("courses").select("id, title, slug, description").eq("id", courseId).maybeSingle());
    if (!course) throw new HttpError(404, "Course not found.");

    // Select ONLY the safe columns: no correct_answer, no explanation.
    const questions = unwrap(await supabaseAdmin
        .from("exercises")
        .select("id, question, option_a, option_b, option_c, option_d")
        .eq("course_id", courseId)
        .order("id"));
    const attempts = await countAttempts(req, courseId);
    res.json({ course, questions: pickQuestions(questions, req.user.id, courseId, attempts) });
});

router.post("/:courseId/submit", async (req, res) => {
    const courseId = parseId(req.params.courseId, "course id");
    const answers = req.body?.answers;

    if (!answers || typeof answers !== "object" || Array.isArray(answers)) {
        throw new HttpError(400, "Answers must be sent as an object: { questionId: 'A' }.");
    }

    const allQuestions = unwrap(await supabaseAdmin
        .from("exercises")
        .select("id, question, option_a, option_b, option_c, option_d, correct_answer, explanation")
        .eq("course_id", courseId)
        .order("id"));
    if (!allQuestions.length) throw new HttpError(404, "This course has no quiz questions yet.");

    // Grade exactly the questions this student was given, not a set they chose.
    const questions = pickQuestions(allQuestions, req.user.id, courseId, await countAttempts(req, courseId));
    const givenIds = new Set(questions.map(q => String(q.id)));
    if (Object.keys(answers).some(id => !givenIds.has(id))) {
        throw new HttpError(409, "This quiz is out of date. Reload the page to get new questions.");
    }

    // Every question must be answered with A-D.
    const unanswered = questions.filter(q => answers[q.id] === undefined || answers[q.id] === "");
    if (unanswered.length) {
        throw new HttpError(400, `Please answer all questions (${unanswered.length} left).`);
    }

    let score = 0;
    const results = questions.map(q => {
        const selected = parseOption(answers[q.id]);
        const isCorrect = selected === q.correct_answer;
        if (isCorrect) score++;
        return {
            id: q.id,
            question: q.question,
            options: { A: q.option_a, B: q.option_b, C: q.option_c, D: q.option_d },
            selected,
            correct_answer: q.correct_answer,
            is_correct: isCorrect,
            explanation: q.explanation
        };
    });

    const attempt = unwrap(await supabaseAdmin
        .from("quiz_attempts")
        .insert({ user_id: req.user.id, course_id: courseId, score, total_questions: questions.length })
        .select("id, attempted_at")
        .single());

    res.status(201).json({
        attempt_id: attempt.id,
        attempted_at: attempt.attempted_at,
        score,
        total_questions: questions.length,
        percentage: percent(score, questions.length),
        results
    });
});

module.exports = router;
