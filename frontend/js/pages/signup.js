/**
 * signup.html: makes a new account.
 */
import { redirectIfLoggedIn } from "../core/session.js";
import { supabaseClient } from "../core/supabase.js";
import { EMAIL_PATTERN, showMessage, checkPassword, setupPasswordHint } from "../ui/auth-form.js";

const signupForm = document.getElementById("signupForm");

signupForm.addEventListener("submit", async (event) => {
    event.preventDefault();

    const fullName = document.getElementById("fullName").value.trim();
    const email = document.getElementById("email").value.trim();
    const password = document.getElementById("password").value;
    const confirmPassword = document.getElementById("confirmPassword").value;

    // Frontend validation (the backend and Supabase validate again).
    if (fullName.length < 2) return showMessage("Please enter your full name.", true);
    if (!EMAIL_PATTERN.test(email)) return showMessage("Please enter a valid email address.", true);
    const passwordError = checkPassword(password);
    if (passwordError) return showMessage(passwordError, true);
    if (password !== confirmPassword) return showMessage("Passwords do not match.", true);

    const button = document.getElementById("signupButton");
    button.disabled = true;
    button.textContent = "Creating account...";

    try {
        const { data, error } = await supabaseClient.auth.signUp({
            email,
            password,
            options: { data: { full_name: fullName } }
        });

        if (error) throw error;

        if (data.session) {
            showMessage("Account created! Taking you to your dashboard...");
            setTimeout(() => { window.location.href = "dashboard.html"; }, 800);
        } else {
            showMessage("Account created! Check your email to confirm your address, then log in.");
            signupForm.reset();
        }
    } catch (error) {
        showMessage(error.message, true);
    } finally {
        button.disabled = false;
        button.textContent = "Create account";
    }
});

setupPasswordHint();

redirectIfLoggedIn();
