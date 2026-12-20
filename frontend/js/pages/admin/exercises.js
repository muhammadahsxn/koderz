/**
 * Admin tab "Quiz questions": the table and the form. The database and the API
 * call a quiz question an "exercise".
 */
import { apiRequest } from "../../core/api.js";
import { confirmDialog } from "../../ui/dialogs.js";
import { escapeHTML, setStatus, showError } from "../../ui/html.js";
import { showToast } from "../../ui/toast.js";
import { loadStats } from "./overview.js";

let exercisesCache = [];

export function setupExercises() {
    document.getElementById("exerciseForm").addEventListener("submit", saveExercise);
    document.getElementById("cancelExerciseEdit").addEventListener("click", resetExerciseForm);
    document.getElementById("exerciseFilter").addEventListener("change", loadExercises);
    loadExercises();
}

async function loadExercises() {
    const box = document.getElementById("exercisesTable");
    const courseId = document.getElementById("exerciseFilter").value;
    try {
        const { exercises } = await apiRequest(`/admin/exercises${courseId ? `?course_id=${courseId}` : ""}`);
        exercisesCache = exercises;

        if (!exercises.length) {
            box.innerHTML = `<p class="muted">No questions yet. Add one with the form.</p>`;
            return;
        }

        box.innerHTML = `
            <table class="data-table">
                <thead><tr><th>Question</th><th>Course</th><th>Answer</th><th></th></tr></thead>
                <tbody>
                    ${exercises.map(e => `
                        <tr>
                            <td>${escapeHTML(e.question)}<br>
                                <small class="muted">${escapeHTML(e[`option_${e.correct_answer.toLowerCase()}`])}</small></td>
                            <td>${escapeHTML(e.courses?.title || "")}</td>
                            <td><span class="tag tag-success">${e.correct_answer}</span></td>
                            <td class="actions">
                                <button class="btn btn-outline btn-sm" data-edit="${e.id}" type="button">Edit</button>
                                <button class="btn btn-danger btn-sm" data-delete="${e.id}" type="button">Delete</button>
                            </td>
                        </tr>`).join("")}
                </tbody>
            </table>`;

        box.querySelectorAll("[data-edit]").forEach(btn =>
            btn.addEventListener("click", () => startEditExercise(Number(btn.dataset.edit))));
        box.querySelectorAll("[data-delete]").forEach(btn =>
            btn.addEventListener("click", () => deleteExercise(Number(btn.dataset.delete))));
    } catch (error) {
        showError(box, error.message);
    }
}

function startEditExercise(id) {
    const exercise = exercisesCache.find(e => e.id === id);
    if (!exercise) return;

    const fields = {
        exerciseId: exercise.id, exerciseCourse: exercise.course_id, exerciseQuestion: exercise.question,
        optionA: exercise.option_a, optionB: exercise.option_b, optionC: exercise.option_c, optionD: exercise.option_d,
        correctAnswer: exercise.correct_answer, exerciseExplanation: exercise.explanation || ""
    };
    for (const [field, value] of Object.entries(fields)) document.getElementById(field).value = value;

    document.getElementById("exerciseFormTitle").textContent = "Edit question";
    document.getElementById("exerciseSubmit").textContent = "Save changes";
    document.getElementById("cancelExerciseEdit").classList.remove("hidden");
    setStatus(document.getElementById("exerciseStatus"), "");
    document.getElementById("exerciseQuestion").focus();
}

function resetExerciseForm() {
    document.getElementById("exerciseForm").reset();
    document.getElementById("exerciseId").value = "";
    document.getElementById("exerciseFormTitle").textContent = "Add question";
    document.getElementById("exerciseSubmit").textContent = "Add question";
    document.getElementById("cancelExerciseEdit").classList.add("hidden");
}

async function saveExercise(event) {
    event.preventDefault();
    const status = document.getElementById("exerciseStatus");
    const id = document.getElementById("exerciseId").value;
    const value = id => document.getElementById(id).value.trim();

    const body = {
        course_id: Number(value("exerciseCourse")),
        question: value("exerciseQuestion"),
        option_a: value("optionA"),
        option_b: value("optionB"),
        option_c: value("optionC"),
        option_d: value("optionD"),
        correct_answer: value("correctAnswer"),
        explanation: value("exerciseExplanation")
    };

    if (body.question.length < 5) return setStatus(status, "Question must be at least 5 characters.", true);
    if (![body.option_a, body.option_b, body.option_c, body.option_d].every(Boolean)) {
        return setStatus(status, "Please fill in all four options.", true);
    }

    const button = document.getElementById("exerciseSubmit");
    button.disabled = true;

    try {
        const { message } = await apiRequest(id ? `/admin/exercises/${id}` : "/admin/exercises", { method: id ? "PUT" : "POST", body });
        resetExerciseForm();
        setStatus(status, message);
        loadExercises();
        loadStats();
    } catch (error) {
        setStatus(status, error.message, true);
    } finally {
        button.disabled = false;
    }
}

async function deleteExercise(id) {
    const exercise = exercisesCache.find(item => item.id === id);
    if (!await confirmDialog({
        title: "Delete this question?",
        text: exercise?.question,
        confirmLabel: "Delete",
        danger: true
    })) return;
    try {
        await apiRequest(`/admin/exercises/${id}`, { method: "DELETE" });
        showToast("Question deleted.");
        if (document.getElementById("exerciseId").value === String(id)) resetExerciseForm();
        loadExercises();
        loadStats();
    } catch (error) {
        showToast(error.message, true);
    }
}
