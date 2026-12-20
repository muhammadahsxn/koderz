/**
 * Admin tab "Lessons": the table and the form.
 */
import { apiRequest } from "../../core/api.js";
import { confirmDialog } from "../../ui/dialogs.js";
import { escapeHTML, setStatus, showError } from "../../ui/html.js";
import { showToast } from "../../ui/toast.js";
import { loadStats } from "./overview.js";

let lessonsCache = [];

export function setupLessons() {
    document.getElementById("lessonForm").addEventListener("submit", saveLesson);
    document.getElementById("cancelEdit").addEventListener("click", resetLessonForm);
    document.getElementById("lessonFilter").addEventListener("change", loadLessons);
    loadLessons();
}

async function loadLessons() {
    const box = document.getElementById("lessonsTable");
    const courseId = document.getElementById("lessonFilter").value;
    try {
        const { lessons } = await apiRequest(`/admin/lessons${courseId ? `?course_id=${courseId}` : ""}`);
        lessonsCache = lessons;

        if (!lessons.length) {
            box.innerHTML = `<p class="muted">No lessons yet. Add one with the form.</p>`;
            return;
        }

        box.innerHTML = `
            <table class="data-table">
                <thead><tr><th>#</th><th>Title</th><th>Course</th><th></th></tr></thead>
                <tbody>
                    ${lessons.map(l => `
                        <tr>
                            <td>${l.lesson_order}</td>
                            <td><a href="lesson.html?id=${l.id}" target="_blank" rel="noopener">${escapeHTML(l.title)}</a></td>
                            <td>${escapeHTML(l.courses?.title || "")}</td>
                            <td class="actions">
                                <button class="btn btn-outline btn-sm" data-edit="${l.id}" type="button">Edit</button>
                                <button class="btn btn-danger btn-sm" data-delete="${l.id}" type="button">Delete</button>
                            </td>
                        </tr>`).join("")}
                </tbody>
            </table>`;

        box.querySelectorAll("[data-edit]").forEach(btn =>
            btn.addEventListener("click", () => startEditLesson(Number(btn.dataset.edit))));
        box.querySelectorAll("[data-delete]").forEach(btn =>
            btn.addEventListener("click", () => deleteLesson(Number(btn.dataset.delete))));
    } catch (error) {
        showError(box, error.message);
    }
}

function startEditLesson(id) {
    const lesson = lessonsCache.find(l => l.id === id);
    if (!lesson) return;

    document.getElementById("lessonId").value = lesson.id;
    document.getElementById("lessonCourse").value = lesson.course_id;
    document.getElementById("lessonOrder").value = lesson.lesson_order;
    document.getElementById("lessonTitle").value = lesson.title;
    document.getElementById("lessonContent").value = lesson.content;
    document.getElementById("lessonCode").value = lesson.code_example || "";

    document.getElementById("lessonFormTitle").textContent = "Edit lesson";
    document.getElementById("lessonSubmit").textContent = "Save changes";
    document.getElementById("cancelEdit").classList.remove("hidden");
    setStatus(document.getElementById("lessonStatus"), "");
    document.getElementById("lessonTitle").focus();
}

function resetLessonForm() {
    document.getElementById("lessonForm").reset();
    document.getElementById("lessonId").value = "";
    document.getElementById("lessonFormTitle").textContent = "Add lesson";
    document.getElementById("lessonSubmit").textContent = "Add lesson";
    document.getElementById("cancelEdit").classList.add("hidden");
}

async function saveLesson(event) {
    event.preventDefault();
    const status = document.getElementById("lessonStatus");
    const id = document.getElementById("lessonId").value;

    const body = {
        course_id: Number(document.getElementById("lessonCourse").value),
        lesson_order: Number(document.getElementById("lessonOrder").value),
        title: document.getElementById("lessonTitle").value.trim(),
        content: document.getElementById("lessonContent").value.trim(),
        code_example: document.getElementById("lessonCode").value
    };

    // Frontend validation (mirrors the backend rules)
    if (!body.course_id) return setStatus(status, "Please choose a course.", true);
    if (!Number.isInteger(body.lesson_order) || body.lesson_order < 1) return setStatus(status, "Order must be 1 or more.", true);
    if (body.title.length < 3) return setStatus(status, "Title must be at least 3 characters.", true);
    if (body.content.length < 10) return setStatus(status, "Content must be at least 10 characters.", true);

    const button = document.getElementById("lessonSubmit");
    button.disabled = true;

    try {
        const { message } = await apiRequest(id ? `/admin/lessons/${id}` : "/admin/lessons", {
            method: id ? "PUT" : "POST",
            body
        });
        resetLessonForm();
        setStatus(status, message);
        loadLessons();
        loadStats();
    } catch (error) {
        setStatus(status, error.message, true);
    } finally {
        button.disabled = false;
    }
}

async function deleteLesson(id) {
    const lesson = lessonsCache.find(l => l.id === id);
    if (!await confirmDialog({
        title: `Delete the lesson "${lesson?.title}"?`,
        text: "Student progress for it will also be removed.",
        confirmLabel: "Delete",
        danger: true
    })) return;

    try {
        await apiRequest(`/admin/lessons/${id}`, { method: "DELETE" });
        showToast("Lesson deleted.");
        if (document.getElementById("lessonId").value === String(id)) resetLessonForm();
        loadLessons();
        loadStats();
    } catch (error) {
        showToast(error.message, true);
    }
}
