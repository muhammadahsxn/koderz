/**
 * login.html: logs in, and carries the typed email to the "forgot password" page.
 */
import { redirectIfLoggedIn } from "../core/session.js";
import { supabaseClient } from "../core/supabase.js";
import { EMAIL_PATTERN, showMessage } from "../ui/auth-form.js";

const loginForm = document.getElementById("loginForm");

loginForm.addEventListener("submit", async (event) => {
    event.preventDefault();

    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value;

    if (!EMAIL_PATTERN.test(email)) return showMessage("Please enter a valid email address.", true);
    if (!password) return showMessage("Please enter your password.", true);

    const button = document.getElementById("loginButton");
    button.disabled = true;
    button.textContent = "Logging in...";

    try {
        const { error } = await supabaseClient.auth.signInWithPassword({ email, password });
        if (error) throw error;

        showMessage("Login successful!");
        window.location.href = "dashboard.html";
    } catch (error) {
        showMessage(error.message, true);
        button.disabled = false;
        button.textContent = "Log in";
    }
});

// Carry the typed email over to the "forgot password" page
document.getElementById("forgotLink").addEventListener("click", () => {
    sessionStorage.setItem("koderz-reset-email", document.getElementById("email").value.trim());
});

redirectIfLoggedIn();
