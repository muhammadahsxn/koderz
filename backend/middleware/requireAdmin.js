/**
 * requireAdmin: must run AFTER requireAuth.
 * Looks up the user's role in the profiles table and rejects anyone who is
 * not an admin. This is the real protection for admin features; hiding
 * buttons in the frontend is only cosmetic.
 */
const { supabaseAdmin } = require("../config/supabase");
const { unwrap } = require("../utils/database");

async function requireAdmin(req, res, next) {
    const profile = unwrap(await supabaseAdmin
        .from("profiles")
        .select("role")
        .eq("id", req.user.id)
        .maybeSingle());

    if (!profile || profile.role !== "admin") {
        return res.status(403).json({ message: "Admin access only." });
    }

    next();
}

module.exports = requireAdmin;
