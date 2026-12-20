/**
 * Profile routes - the logged-in user's own account.
 *   GET    /api/profile/me      -> view profile
 *   PUT    /api/profile/me      -> update name
 *   PUT    /api/profile/avatar  -> save a new picture (the request body is the JPEG itself)
 *   DELETE /api/profile/avatar -> remove the picture
 *
 * Pictures are in the public Supabase Storage bucket "avatars", in one folder
 * per user. Only this server writes there, so the bucket needs no policies.
 */
const express = require("express");
const requireAuth = require("../middleware/requireAuth");
const { supabaseAdmin } = require("../config/supabase");
const HttpError = require("../utils/httpError");
const { unwrap } = require("../utils/database");
const { requireText } = require("../utils/validation");

const router = express.Router();

const PROFILE_COLUMNS = "id, full_name, email, avatar_url, role, created_at";
const BUCKET = "avatars";
const MAX_PICTURE_BYTES = 1024 * 1024;

router.use(requireAuth);

router.get("/me", async (req, res) => {
    const profile = unwrap(await req.db
        .from("profiles")
        .select(PROFILE_COLUMNS)
        .eq("id", req.user.id)
        .maybeSingle());
    if (!profile) throw new HttpError(404, "Profile not found. Try logging out and in again.");

    res.json({ profile });
});

router.put("/me", async (req, res) => {
    const fullName = requireText(req.body?.full_name, "Full name", { min: 2, max: 100 });
    const profile = await updateOwnProfile(req, { full_name: fullName });
    res.json({ message: "Profile updated successfully.", profile });
});

router.put("/avatar", express.raw({ type: "image/jpeg", limit: MAX_PICTURE_BYTES }), async (req, res) => {
    const picture = req.body;
    // Every JPEG starts with these three bytes. Don't trust the header alone.
    if (!Buffer.isBuffer(picture) || picture.subarray(0, 3).toString("hex") !== "ffd8ff") {
        throw new HttpError(400, "The picture must be a JPEG image.");
    }

    // A new name every time, so browsers never show the old picture.
    const path = `${req.user.id}/${Date.now()}.jpg`;
    await uploadPicture(path, picture);

    const { data } = supabaseAdmin.storage.from(BUCKET).getPublicUrl(path);
    const profile = await updateOwnProfile(req, { avatar_url: data.publicUrl });
    await removePictures(req.user.id, path);

    res.json({ message: "Profile picture saved.", profile });
});

router.delete("/avatar", async (req, res) => {
    const profile = await updateOwnProfile(req, { avatar_url: null });
    await removePictures(req.user.id);
    res.json({ message: "Profile picture removed.", profile });
});

// RLS + column grants mean this can only ever change the caller's
// own name and avatar, never their role.
async function updateOwnProfile(req, changes) {
    const profile = unwrap(await req.db
        .from("profiles")
        .update(changes)
        .eq("id", req.user.id)
        .select(PROFILE_COLUMNS)
        .single());
    return profile;
}

async function uploadPicture(path, picture) {
    const upload = () => supabaseAdmin.storage.from(BUCKET)
        .upload(path, picture, { contentType: "image/jpeg", cacheControl: "31536000" });

    let { error } = await upload();
    if (/bucket not found/i.test(error?.message || "")) {
        // First picture ever: create the bucket. If someone else just did, the retry works too.
        await supabaseAdmin.storage.createBucket(BUCKET, {
            public: true,
            fileSizeLimit: MAX_PICTURE_BYTES,
            allowedMimeTypes: ["image/jpeg"]
        });
        ({ error } = await upload());
    }
    if (error) throw error;
}

/** Deletes the user's stored pictures, except `keepPath`. A failure here only leaves an unused file. */
async function removePictures(userId, keepPath) {
    const bucket = supabaseAdmin.storage.from(BUCKET);
    const { data: files } = await bucket.list(userId);
    const old = (files || []).map(file => `${userId}/${file.name}`).filter(path => path !== keepPath);
    if (!old.length) return;
    const { error } = await bucket.remove(old);
    if (error) console.error("Could not delete old profile pictures:", error.message);
}

module.exports = router;
