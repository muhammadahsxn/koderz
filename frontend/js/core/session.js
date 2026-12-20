/**
 * Logging out, and sending people who are already logged in to their dashboard.
 */
import { supabaseClient } from "./supabase.js";

export async function logout() {
    await supabaseClient.auth.signOut();
    window.location.href = "login.html";
}

// Logged-in users do not need to see login/signup.
export async function redirectIfLoggedIn() {
    const { data } = await supabaseClient.auth.getSession();
    if (data.session) window.location.href = "dashboard.html";
}
