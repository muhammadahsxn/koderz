/**
 * One helper for every call to the Koderz server. It picks the right address,
 * sends the login token, and turns error answers into normal JavaScript errors
 * with a readable message.
 */
import { API_BASE } from "./address.js";
import { supabaseClient } from "./supabase.js";

// `body` is sent as JSON, except a Blob (a picture), which is sent as it is.
export async function apiRequest(path, { method = "GET", body } = {}) {
    const { data } = await supabaseClient.auth.getSession();
    const token = data.session?.access_token;

    const headers = {};
    if (token) headers.Authorization = `Bearer ${token}`;
    const isFile = body instanceof Blob;
    if (body !== undefined) headers["Content-Type"] = isFile ? body.type : "application/json";

    let response;
    try {
        response = await fetch(`${API_BASE}/api${path}`, {
            method,
            headers,
            body: body === undefined || isFile ? body : JSON.stringify(body)
        });
    } catch {
        throw new Error("Cannot reach the Koderz server. Is it running (npm run dev)?");
    }

    const payload = await response.json().catch(() => ({}));

    if (response.status === 401) {
        // Session is missing or expired: send the user back to login.
        await supabaseClient.auth.signOut();
        window.location.href = "login.html";
        throw new Error(payload.message || "Please log in again.");
    }

    if (!response.ok) {
        const error = new Error(payload.message || `Request failed (${response.status}).`);
        error.status = response.status;
        throw error;
    }

    return payload;
}
