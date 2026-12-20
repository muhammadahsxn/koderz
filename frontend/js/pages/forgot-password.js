/**
 * forgot-password.html: asks Supabase to email a reset link.
 */
import { supabaseClient } from "../core/supabase.js";
import { EMAIL_PATTERN, showMessage } from "../ui/auth-form.js";

const forgotForm = document.getElementById("forgotForm");

const emailInput = document.getElementById("email");
const button = document.getElementById("forgotButton");
emailInput.value = sessionStorage.getItem("koderz-reset-email") || "";
sessionStorage.removeItem("koderz-reset-email");

// Supabase allows one email per minute, so count down before the next one
const waitToResend = () => {
    let seconds = 60;
    const tick = () => {
        button.textContent = seconds ? `Send again in ${seconds}s` : "Send again";
        button.disabled = seconds > 0;
        if (seconds-- > 0) setTimeout(tick, 1000);
    };
    tick();
};

forgotForm.addEventListener("submit", async (event) => {
    event.preventDefault();
    const email = emailInput.value.trim();
    if (!EMAIL_PATTERN.test(email)) return showMessage("Please enter a valid email address.", true);

    button.disabled = true;
    button.textContent = "Sending...";

    try {
        const { error } = await supabaseClient.auth.resetPasswordForEmail(email, {
            redirectTo: new URL("reset-password.html", window.location.href).href
        });
        if (error) throw error;
        // Same message whether or not the account exists, so nobody can test emails here
        showMessage("If that email has an account, a reset link is on its way. Check your spam folder too.");
        waitToResend();
    } catch (error) {
        console.error("Reset email failed:", error);
        showMessage(error.status === 429
            ? "Too many emails were sent. Please wait a while and try again."
            : "The email could not be sent. Please try again later.", true);
        button.disabled = false;
        button.textContent = "Send reset link";
    }
});
