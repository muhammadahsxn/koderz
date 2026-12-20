/**
 * Practice routes: stars from the Beeline game and the coding challenges.
 *   GET /api/practice           -> everything this student has solved
 *   PUT /api/practice/:itemId   -> save a result, body { stars: 1-3 }
 *
 * The game and challenges run in the browser, so these stars are reported by
 * the browser. They are for motivation only. Quiz scores and certificates
 * never depend on them.
 */
const express = require("express");
const requireAuth = require("../middleware/requireAuth");
const { supabaseAdmin } = require("../config/supabase");
const HttpError = require("../utils/httpError");
const { unwrap } = require("../utils/database");

const router = express.Router();

// The most stars an item can give, or 0 when it does not exist.
async function maxStars(kind, id) {
    const { data, error } = kind === "game"
        ? await supabaseAdmin.from("game_levels").select("id").eq("id", id).maybeSingle()
        : await supabaseAdmin.from("challenges").select("id, difficulty").eq("id", id).maybeSingle();
    if (error) throw error;
    if (!data) return 0;
    return kind === "game" ? 3 : data.difficulty;
}

router.use(requireAuth);

router.get("/", async (req, res) => {
    const progress = unwrap(await req.db
        .from("practice_progress")
        .select("item_id, stars, completed_at")
        .eq("user_id", req.user.id));
    res.json({ progress });
});

router.put("/:itemId", async (req, res) => {
    const { itemId } = req.params;
    const reported = req.body?.stars;

    const [, kind, id] = itemId.match(/^(game|challenge)-([1-9]\d{0,8})$/) || [];
    if (!kind) throw new HttpError(400, "Unknown practice item.");
    if (!Number.isInteger(reported) || reported < 1 || reported > 3) throw new HttpError(400, "Stars must be 1, 2 or 3.");

    const most = await maxStars(kind, Number(id));
    if (!most) throw new HttpError(404, "This practice item no longer exists.");
    const stars = Math.min(reported, most);

    const old = unwrap(await req.db
        .from("practice_progress")
        .select("stars")
        .eq("user_id", req.user.id).eq("item_id", itemId)
        .maybeSingle());

    // A worse result never replaces a better one.
    if (old && old.stars >= stars) return res.json({ message: "Already saved.", stars: old.stars });

    unwrap(await req.db.from("practice_progress").upsert(
        { user_id: req.user.id, item_id: itemId, stars, completed_at: new Date().toISOString() },
        { onConflict: "user_id,item_id" }
    ));
    res.json({ message: "Progress saved.", stars });
});

module.exports = router;
