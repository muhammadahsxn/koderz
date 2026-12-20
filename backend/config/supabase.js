/**
 * Supabase clients used by the backend.
 *
 * In plain English: we keep three ways of talking to Supabase.
 *   1. `supabase`        - public client, only used to verify login tokens.
 *   2. createUserClient  - acts AS the logged-in student, so every query is
 *                          filtered by Row Level Security (RLS) policies.
 *   3. `supabaseAdmin`   - uses the secret (service-role) key and skips RLS.
 *                          Only used for things students must never do
 *                          directly: reading quiz answer keys and saving scores.
 *
 * The secret key lives ONLY in the backend .env file, never in frontend code.
 */
const { createClient } = require("@supabase/supabase-js");

const supabaseUrl = process.env.SUPABASE_URL;
const publishableKey = process.env.SUPABASE_PUBLISHABLE_KEY;
// Newer Supabase projects call it the "secret" key, older ones "service_role".
const secretKey =
    process.env.SUPABASE_SECRET_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !publishableKey || !secretKey) {
    throw new Error(
        "Missing Supabase environment variables. Copy .env.example to .env " +
        "and fill in SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY and SUPABASE_SECRET_KEY."
    );
}

// Server-side clients never store sessions.
const serverAuthOptions = {
    persistSession: false,
    autoRefreshToken: false,
    detectSessionInUrl: false
};

const supabase = createClient(supabaseUrl, publishableKey, {
    auth: serverAuthOptions
});

const supabaseAdmin = createClient(supabaseUrl, secretKey, {
    auth: serverAuthOptions
});

/**
 * Creates a client that sends the student's own access token with every
 * request, so Supabase applies RLS as that student.
 */
function createUserClient(accessToken) {
    return createClient(supabaseUrl, publishableKey, {
        global: { headers: { Authorization: `Bearer ${accessToken}` } },
        auth: serverAuthOptions
    });
}

module.exports = { supabase, supabaseAdmin, createUserClient };
