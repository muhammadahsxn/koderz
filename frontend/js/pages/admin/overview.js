/**
 * Admin tabs "Overview" and "Users".
 */
import { apiRequest } from "../../core/api.js";
import { escapeHTML, formatDate, showError } from "../../ui/html.js";

export async function loadStats() {
    const box = document.getElementById("adminStats");
    try {
        const { stats } = await apiRequest("/admin/stats");
        const cards = [
            ["Registered users", stats.users],
            ["Lessons", stats.lessons],
            ["Quiz questions", stats.exercises],
            ["Courses", stats.courses],
            ["Challenges", stats.challenges ?? "–"],
            ["Game levels", stats.game_levels ?? "–"],
            ["Templates", stats.templates ?? "–"],
            ["Lesson completions", stats.lesson_completions],
            ["Quiz attempts", stats.quiz_attempts]
        ];
        box.innerHTML = cards.map(([label, value]) =>
            `<article class="stat"><strong>${value}</strong><span>${label}</span></article>`).join("");
    } catch (error) {
        showError(box, error.message);
    }
}

export async function loadUsers() {
    const box = document.getElementById("usersTable");
    try {
        const { users } = await apiRequest("/admin/users");
        document.getElementById("userCount").textContent = `${users.length} total`;
        box.innerHTML = `
            <table class="data-table">
                <thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Lessons done</th><th>Quizzes</th><th>Avg score</th><th>Joined</th></tr></thead>
                <tbody>
                    ${users.map(u => `
                        <tr>
                            <td><strong>${escapeHTML(u.full_name || "—")}</strong></td>
                            <td>${escapeHTML(u.email)}</td>
                            <td><span class="tag ${u.role === "admin" ? "tag-admin" : ""}">${escapeHTML(u.role)}</span></td>
                            <td>${u.lessons_completed}</td>
                            <td>${u.quiz_attempts}</td>
                            <td>${u.average_score === null ? "—" : u.average_score + "%"}</td>
                            <td>${formatDate(u.created_at)}</td>
                        </tr>`).join("")}
                </tbody>
            </table>`;
    } catch (error) {
        showError(box, error.message);
    }
}
