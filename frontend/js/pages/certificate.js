/**
 * certificate.html?course=1
 * The server decides whether the certificate is earned (every lesson done and
 * at least 70% on the quiz). This page only shows and prints it.
 */
import { apiRequest } from "../core/api.js";
import { initPage } from "../core/page.js";
import { courseTone } from "../ui/courses.js";
import { escapeHTML, getQueryParam, formatDate, showError } from "../ui/html.js";

async function start() {
    const page = await initPage({ active: "dashboard" });
    if (!page) return;
    const main = document.getElementById("certificateMain");

    try {
        const data = await apiRequest("/dashboard");
        const course = data.courses.find(item => String(item.id) === getQueryParam("course"));
        if (!course) return showError(main, "Course not found.");

        if (!course.certificate_date) {
            main.innerHTML = `
                <section class="panel empty-state">
                    <h1>Not earned yet</h1>
                    <p>You need every ${escapeHTML(course.title)} lesson and at least 70% on the quiz.
                       So far: ${course.completed_count} of ${course.lesson_count} lessons, best quiz ${course.best_quiz_score ?? 0}%.</p>
                    <a class="btn btn-primary" href="courses.html?id=${course.id}">Go to the course</a>
                </section>`;
            return;
        }

        const name = data.profile?.full_name?.trim();
        document.title = `${course.title} certificate | Koderz`;
        main.innerHTML = `
            <div class="card-actions no-print certificate-actions">
                <button type="button" class="btn btn-primary" id="printCertificate">Print or save as PDF</button>
                <a class="btn btn-outline" href="dashboard.html">Back to dashboard</a>
            </div>
            ${name ? "" : `<p class="alert alert-error no-print">Add your name on <a href="profile.html">your profile</a> first, so it appears here.</p>`}
            <section class="certificate ${courseTone(course.slug)}">
                <p class="logo">Koderz</p>
                <p>This certifies that</p>
                <h1>${escapeHTML(name || "Your name")}</h1>
                <p>finished all ${course.lesson_count} lessons of the</p>
                <h2>${escapeHTML(course.title)} course</h2>
                <p>with a best quiz score of ${course.best_quiz_score}%.</p>
                <p class="certificate-date">${formatDate(course.certificate_date)}</p>
            </section>`;
        document.getElementById("printCertificate").addEventListener("click", () => window.print());
    } catch (error) {
        showError(main, error.message);
    }
}

start();
