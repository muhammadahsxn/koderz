/**
 * reset-password.html: choose a new password. Only for people who came from the
 * link in the email (core/supabase.js remembers that).
 */
import { supabaseClient } from "../core/supabase.js";
import { showMessage, checkPassword, setupPasswordHint } from "../ui/auth-form.js";

const resetForm = document.getElementById("resetForm");

async function start() {
    const { data } = await supabaseClient.auth.getSession();
    const intro = document.getElementById("resetIntro");

    if (!data.session || !sessionStorage.getItem("koderz-recovery")) {
        intro.textContent = "This link is not valid or has expired. Reset links work once, for a short time.";
        document.getElementById("newLink").hidden = false;
        return;
    }

    intro.textContent = `For ${data.session.user.email}`;
    resetForm.hidden = false;
    setupPasswordHint();

    resetForm.addEventListener("submit", async (event) => {
        event.preventDefault();
        const password = document.getElementById("password").value;
        const passwordError = checkPassword(password);
        if (passwordError) return showMessage(passwordError, true);
        if (password !== document.getElementById("confirmPassword").value) return showMessage("Passwords do not match.", true);

        const button = document.getElementById("resetButton");
        button.disabled = true;
        button.textContent = "Saving...";

        try {
            const { error } = await supabaseClient.auth.updateUser({ password });
            if (error) throw error;
            sessionStorage.removeItem("koderz-recovery");
            // Log out every other device, in case someone else knew the old password
            await supabaseClient.auth.signOut({ scope: "others" });
            showMessage("Password changed! Taking you to your dashboard...");
            setTimeout(() => { window.location.href = "dashboard.html"; }, 1000);
        } catch (error) {
            showMessage(error.message, true);
            button.disabled = false;
            button.textContent = "Save new password";
        }
    });
}

start();
