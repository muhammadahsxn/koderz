/**
 * admin.html: the tabs, and starting each of them.
 * The page hides itself from students (initPage adminOnly), but the real
 * protection is on the server: every /api/admin route checks the role.
 */
import { apiRequest } from "../../core/api.js";
import { initPage } from "../../core/page.js";
import { escapeHTML } from "../../ui/html.js";
import { showToast } from "../../ui/toast.js";
import { setupContentTabs } from "./content.js";
import { setupExercises } from "./exercises.js";
import { setupLessons } from "./lessons.js";
import { loadStats, loadUsers } from "./overview.js";

async function start() {
    const page = await initPage({ active: "admin", adminOnly: true });
    if (!page) return;

    setupTabs();

    try {
        // The course list feeds every course dropdown on the page.
        fillCourseSelects((await apiRequest("/courses")).courses);
    } catch (error) {
        showToast(error.message, true);
    }

    loadStats();
    loadUsers();
    setupLessons();
    setupExercises();
    setupContentTabs();
}

function setupTabs() {
    document.querySelectorAll(".tab").forEach(tab => {
        tab.addEventListener("click", () => {
            document.querySelectorAll(".tab").forEach(t => t.classList.toggle("active", t === tab));
            document.querySelectorAll(".tab-panel").forEach(panel => {
                panel.hidden = panel.dataset.panel !== tab.dataset.tab;
            });
        });
    });
}

function fillCourseSelects(courses) {
    const options = courses.map(c => `<option value="${c.id}">${escapeHTML(c.title)}</option>`).join("");
    document.getElementById("lessonCourse").innerHTML = options;
    document.getElementById("exerciseCourse").innerHTML = options;
    document.getElementById("lessonFilter").innerHTML = `<option value="">All courses</option>${options}`;
    document.getElementById("exerciseFilter").innerHTML = `<option value="">All courses</option>${options}`;
}

start();
