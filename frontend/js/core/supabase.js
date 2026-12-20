/**
 * The browser's connection to Supabase, used for login only. All other data
 * comes from the Koderz server, see api.js. The project address and publishable
 * key come from the server too, which reads them from .env. (This key may be
 * public. The secret key never leaves the server.)
 */
import { API_BASE } from "./address.js";

// A password reset email brings people back with "type=recovery" after the #.
// Remember that for this tab (Supabase removes it from the address), and send
// them to the right page if Supabase used the Site URL instead.
const linkDetails = new URLSearchParams(window.location.hash.slice(1));
if (linkDetails.get("type") === "recovery") {
    sessionStorage.setItem("koderz-recovery", "1");
    if (!window.location.pathname.endsWith("/reset-password.html")) {
        window.location.replace(`reset-password.html${window.location.hash}`);
    }
} else if (linkDetails.has("error")) {
    sessionStorage.removeItem("koderz-recovery");
}

// Without the server nothing can load or log in. The made-up address lets the
// page scripts start anyway, so that they can show their own error messages.
async function loadSettings() {
    try {
        const response = await fetch(`${API_BASE}/api/config`);
        if (!response.ok) throw new Error(`Request failed (${response.status}).`);
        return await response.json();
    } catch (error) {
        console.error("Could not load the settings from the Koderz server:", error);
        return { supabaseUrl: "http://localhost", supabasePublishableKey: "missing" };
    }
}

const { supabaseUrl, supabasePublishableKey } = await loadSettings();

export const supabaseClient = window.supabase.createClient(supabaseUrl, supabasePublishableKey);
