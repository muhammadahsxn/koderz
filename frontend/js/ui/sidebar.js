/**
 * The round-icon side bar and the profile picture.
 * A new page gets its button in the two lists below.
 */
import { logout } from "../core/session.js";
import { escapeHTML } from "./html.js";
import { icon } from "./icons.js";

// Profile picture, or the first letter of the name when there is none.
export function avatarHTML(profile) {
    const letter = escapeHTML((profile.full_name || profile.email || "?").charAt(0).toUpperCase());
    const url = /^https?:\/\//i.test(profile.avatar_url || "") ? profile.avatar_url : "";
    return `<span class="avatar" data-letter="${letter}">${url ? `<img src="${escapeHTML(url)}" alt="">` : letter}</span>`;
}

// A picture that fails to load is swapped for the letter.
document.addEventListener("error", event => {
    const avatar = event.target.closest?.(".avatar");
    if (avatar) avatar.textContent = avatar.dataset.letter;
}, true);

/**
 * Draws the round-icon navigation into <nav id="sidebar">.
 * `active` is the key of the current page so its icon is highlighted.
 * Logged-out visitors (game, challenges, playground) see Log in / Sign up instead.
 */
export function renderSidebar(active, profile) {
    const sidebar = document.getElementById("sidebar");
    if (!sidebar) return;

    const links = profile
        ? [
            ["dashboard", "dashboard.html", "Dashboard", "home"],
            ["courses", "courses.html", "Courses", "courses"],
            ["play", "play.html", "Beeline game", "play"],
            ["challenges", "challenges.html", "Challenges", "challenges"],
            ["playground", "playground.html", "Playground", "playground"],
            ["quizzes", "quizzes.html", "Quizzes", "quizzes"],
            ...(profile.role === "admin" ? [["admin", "admin.html", "Admin", "admin"]] : [])
        ]
        : [
            ["home", "index.html", "Home", "home"],
            ["play", "play.html", "Beeline game", "play"],
            ["challenges", "challenges.html", "Challenges", "challenges"],
            ["playground", "playground.html", "Playground", "playground"]
        ];

    const linkHTML = ([key, href, label, iconName]) => `
        <a href="${href}" class="side-link ${key === active ? "active" : ""}" ${key === active ? 'aria-current="page"' : ""} aria-label="${label}">
            ${icon(iconName)}<span class="side-label">${label}</span>
        </a>`;

    const accountHTML = profile
        ? `<button id="logoutButton" class="side-link side-logout" type="button" aria-label="Log out">${icon("logout")}<span class="side-label">Log out</span></button>
           <a href="profile.html" class="side-link ${active === "profile" ? "active" : ""}" ${active === "profile" ? 'aria-current="page"' : ""} aria-label="My profile">
               ${avatarHTML(profile)}<span class="side-label">My profile</span>
           </a>`
        : linkHTML(["login", "login.html", "Log in", "login"]) + linkHTML(["signup", "signup.html", "Sign up", "signup"]);

    sidebar.innerHTML = `
        <a href="${profile ? "dashboard.html" : "index.html"}" class="logo-mark" aria-label="Koderz home">K</a>
        <div class="side-links">${links.map(linkHTML).join("")}</div>
        <div class="side-account">${accountHTML}</div>`;

    sidebar.querySelector("#logoutButton")?.addEventListener("click", logout);
}
