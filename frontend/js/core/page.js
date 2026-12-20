/**
 * Start-up that every page with a side bar shares.
 */
import { apiRequest } from "./api.js";
import { supabaseClient } from "./supabase.js";
import { escapeHTML } from "../ui/html.js";
import { renderSidebar } from "../ui/sidebar.js";
import { showToast } from "../ui/toast.js";

/**
 * Runs at the start of every app page.
 *   requireLogin: redirect to login.html when there is no session
 *   adminOnly:    show an "admin only" message for non-admins
 * Returns { session, profile } (profile is null for logged-out visitors).
 */
export async function initPage({ active, requireLogin = true, adminOnly = false } = {}) {
    const { data } = await supabaseClient.auth.getSession();
    const session = data.session;

    if (!session) {
        if (requireLogin) {
            window.location.href = "login.html";
            return null;
        }
        renderSidebar(active, null);
        return { session: null, profile: null };
    }

    let profile;
    let profileError = null;
    try {
        profile = (await apiRequest("/profile/me")).profile;
    } catch (error) {
        // Fall back to the auth user so the page still renders its navigation.
        profileError = error;
        profile = { full_name: session.user.user_metadata?.full_name || "", email: session.user.email, role: "student" };
        if (requireLogin) showToast(error.message, true);
    }

    renderSidebar(active, profile);

    if (adminOnly && profile.role !== "admin") {
        const main = document.querySelector("main");
        main.innerHTML = `
            <section class="panel empty-state">
                <h1>${profileError ? "Could not check your account" : "Admins only"}</h1>
                <p>${escapeHTML(profileError ? profileError.message : "Your account does not have administrator access.")}</p>
                <a class="btn btn-primary" href="dashboard.html">Back to dashboard</a>
            </section>`;
        return null;
    }

    return { session, profile };
}
