/**
 * What the login, signup and password pages share. Passwords are handled
 * entirely by Supabase Auth; Koderz never stores them.
 */
export function showMessage(message, isError = false) {
    const authMessage = document.getElementById("authMessage");
    authMessage.textContent = message;
    authMessage.className = `form-status ${isError ? "is-error" : "is-success"}`;
}

export const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/**
 * Password rule: at least 8 characters with at least one letter and one number.
 * Returns an error message, or "" when the password is fine.
 */
export function checkPassword(password) {
    if (password.length < 8) return "Password must be at least 8 characters.";
    if (!/[A-Za-z]/.test(password) || !/[0-9]/.test(password)) {
        return "Password must contain at least one letter and one number.";
    }
    return "";
}

// Live hint under the password field (signup and new password)
export function setupPasswordHint() {
    const passwordInput = document.getElementById("password");
    const hint = document.getElementById("passwordHint");
    passwordInput.addEventListener("input", () => {
        const problem = passwordInput.value ? checkPassword(passwordInput.value) : "";
        hint.textContent = problem || (passwordInput.value ? "Strong enough ✓" : "At least 8 characters, with a letter and a number.");
        hint.classList.toggle("is-ok", Boolean(passwordInput.value) && !problem);
    });
}
