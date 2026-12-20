/**
 * index.html: the small live example, and links that point members to their
 * dashboard and courses instead of the sign-up page.
 */
import { supabaseClient } from "../core/supabase.js";

const demoButton = document.getElementById("demoButton");
demoButton.addEventListener("click", () => { demoButton.textContent = "You ran it!"; });

supabaseClient.auth.getSession().then(({ data }) => {
    if (!data.session) return;

    document.getElementById("landingAuth").innerHTML =
        '<a href="dashboard.html" class="btn btn-primary btn-sm">Dashboard</a>';

    const start = document.getElementById("heroStart");
    start.href = "dashboard.html";
    start.textContent = "Continue learning";

    document.querySelectorAll("[data-member-href]").forEach(card => {
        card.href = card.dataset.memberHref;
    });
});
