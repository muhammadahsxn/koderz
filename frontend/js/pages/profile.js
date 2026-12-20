/**
 * profile.html: name, picture and, on a phone, the log out button.
 */
import { apiRequest } from "../core/api.js";
import { initPage } from "../core/page.js";
import { logout } from "../core/session.js";
import { escapeHTML, formatDate, setStatus } from "../ui/html.js";
import { avatarHTML, renderSidebar } from "../ui/sidebar.js";

const PICTURE_SIZE = 400; // pixels, square

async function start() {
    document.getElementById("logoutPhone").addEventListener("click", logout);

    const page = await initPage({ active: "profile" });
    if (!page) return;

    fillProfile(page.profile);
    document.getElementById("profileForm").addEventListener("submit", saveProfile);

    const picker = document.getElementById("pictureFile");
    document.getElementById("uploadPicture").addEventListener("click", () => picker.click());
    document.getElementById("removePicture").addEventListener("click", () =>
        changePicture("Removing...", () => apiRequest("/profile/avatar", { method: "DELETE" })));
    picker.addEventListener("change", () => {
        const file = picker.files[0];
        picker.value = ""; // so the same file can be chosen again
        if (file) changePicture("Uploading...", async () =>
            apiRequest("/profile/avatar", { method: "PUT", body: await preparePicture(file) }));
    });
}

function fillProfile(profile) {
    document.getElementById("fullName").value = profile.full_name || "";
    document.getElementById("email").value = profile.email || "";
    document.querySelectorAll("#profileForm .sk").forEach(input => input.classList.remove("sk"));
    showPicture(profile);

    document.getElementById("profileMeta").innerHTML =
        `<span class="tag ${profile.role === "admin" ? "tag-admin" : ""}">${escapeHTML(profile.role)}</span>`;

    document.getElementById("memberSince").textContent = profile.created_at ? `Member since ${formatDate(profile.created_at)}` : "";
}

async function saveProfile(event) {
    event.preventDefault();

    const status = document.getElementById("profileMessage");
    const fullName = document.getElementById("fullName").value.trim();

    // Frontend validation (the backend checks the same rules again)
    if (fullName.length < 2 || fullName.length > 100) {
        return setStatus(status, "Full name must be between 2 and 100 characters.", true);
    }

    const button = document.getElementById("saveProfileButton");
    button.disabled = true;
    button.textContent = "Saving...";

    try {
        const { profile, message } = await apiRequest("/profile/me", { method: "PUT", body: { full_name: fullName } });
        showPicture(profile);
        setStatus(status, message);
    } catch (error) {
        setStatus(status, error.message, true);
    } finally {
        button.disabled = false;
        button.textContent = "Save changes";
    }
}

// ---------- Profile picture ----------

/** Shows the picture (or first letter) on the card and in the side bar. */
function showPicture(profile) {
    document.getElementById("avatarPreview").innerHTML = avatarHTML(profile);
    document.getElementById("removePicture").hidden = !profile.avatar_url;
    renderSidebar("profile", profile);
}

async function changePicture(busyText, send) {
    const status = document.getElementById("pictureStatus");
    const buttons = [document.getElementById("uploadPicture"), document.getElementById("removePicture")];
    buttons.forEach(button => { button.disabled = true; });
    setStatus(status, busyText);

    try {
        const { profile, message } = await send();
        showPicture(profile);
        setStatus(status, message);
    } catch (error) {
        setStatus(status, error.message, true);
    } finally {
        buttons.forEach(button => { button.disabled = false; });
    }
}

/**
 * Cuts the middle square out of any image the browser can open and makes it a
 * small JPEG. This also drops hidden data, such as where a photo was taken.
 */
async function preparePicture(file) {
    let image;
    try {
        image = await createImageBitmap(file);
    } catch {
        throw new Error("This file can't be opened as a picture. Try a JPG or PNG.");
    }

    const side = Math.min(image.width, image.height);
    const canvas = document.createElement("canvas");
    canvas.width = canvas.height = PICTURE_SIZE;
    const context = canvas.getContext("2d");
    context.fillStyle = "#ffffff"; // behind transparent pictures
    context.fillRect(0, 0, PICTURE_SIZE, PICTURE_SIZE);
    context.imageSmoothingQuality = "high";
    context.drawImage(image, (image.width - side) / 2, (image.height - side) / 2, side, side, 0, 0, PICTURE_SIZE, PICTURE_SIZE);
    image.close();

    const picture = await new Promise(resolve => canvas.toBlob(resolve, "image/jpeg", 0.88));
    if (!picture) throw new Error("This picture could not be prepared. Try another one.");
    return picture;
}

start();
