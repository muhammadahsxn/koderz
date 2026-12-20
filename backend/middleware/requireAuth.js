/**
 * requireAuth: blocks any request that does not carry a valid Supabase
 * access token in the "Authorization: Bearer <token>" header.
 *
 * On success it attaches:
 *   req.user      - the Supabase Auth user (id, email, ...)
 *   req.db        - a Supabase client that acts as this user (RLS applies)
 */
const { supabase, createUserClient } = require("../config/supabase");

async function requireAuth(req, res, next) {
    const authHeader = req.headers.authorization || "";

    if (!authHeader.startsWith("Bearer ")) {
        return res.status(401).json({ message: "Please log in to continue." });
    }

    const token = authHeader.slice("Bearer ".length).trim();

    // Ask Supabase Auth whether this token is genuine and not expired.
    const { data, error } = await supabase.auth.getUser(token);

    if (error || !data?.user) {
        return res.status(401).json({ message: "Your session has expired. Please log in again." });
    }

    req.user = data.user;
    req.db = createUserClient(token);

    next();
}

module.exports = requireAuth;
