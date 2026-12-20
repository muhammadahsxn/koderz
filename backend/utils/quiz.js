/**
 * Which questions a student gets in a quiz.
 *
 * A course can have many questions, but one quiz shows only QUIZ_LENGTH of
 * them. The choice is calculated from the student, the course and how often
 * they took the quiz. The server can therefore work out the same choice again
 * when the answers come in, and a new attempt gives new questions.
 */
const crypto = require("crypto");

const QUIZ_LENGTH = 15;

function pickQuestions(questions, userId, courseId, attemptCount) {
    const rank = question => crypto.createHash("sha256")
        .update(`${userId}:${courseId}:${attemptCount}:${question.id}`)
        .digest("hex");

    return questions
        .map(question => ({ question, rank: rank(question) }))
        .sort((a, b) => (a.rank < b.rank ? -1 : 1))
        .slice(0, QUIZ_LENGTH)
        .map(item => item.question);
}

module.exports = { QUIZ_LENGTH, pickQuestions };
