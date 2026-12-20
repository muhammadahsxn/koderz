/**
 * Line icons (24x24), drawn with the current text colour.
 * Use: icon("home"). Add a new icon to ICONS.
 */
const ICONS = {
    play: '<rect x="2.500" y="7" width="19" height="11" rx="5.500"/><path d="M8 10.500v4M6 12.500h4M15.500 11.500v.01M17.500 13.500v.01"/>',
    challenges: '<circle cx="12" cy="12" r="8.500"/><circle cx="12" cy="12" r="4.500"/><path d="M12 12v.01"/>',
    flame: '<path d="M12 3c.5 3.500 5.500 5.500 5.500 10.500a5.500 5.500 0 0 1-11 0c0-2 1-3.500 2-4.500.3 1.500 1 2 1.800 2C11.500 9 10.500 6 12 3z"/>',
    home: '<path d="M4 11 12 4l8 7v8a1 1 0 0 1-1 1h-4v-6H9v6H5a1 1 0 0 1-1-1z"/>',
    courses: '<path d="M12 6.5C10 5 7 4.5 4 5v13c3-.5 6 0 8 1.500 2-1.500 5-2 8-1.500V5c-3-.5-6 0-8 1.500zM12 6.500v13"/>',
    playground: '<path d="m8 8-4 4 4 4M16 8l4 4-4 4M13.500 5l-3 14"/>',
    quizzes: '<path d="m4 6.500 1.500 1.500L8 5M4 16.500 5.500 18 8 15M12 7h8M12 17h8"/>',
    admin: '<path d="M4 7h9M19 7h1M4 17h1M11 17h9"/><circle cx="16" cy="7" r="2.500"/><circle cx="8" cy="17" r="2.500"/>',
    logout: '<path d="M14 5H6a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1h8M10 12h10M16.500 8.500 20 12l-3.500 3.500"/>',
    login: '<path d="M10 5h8a1 1 0 0 1 1 1v12a1 1 0 0 1-1 1h-8M4 12h10M10.500 8.500 14 12l-3.500 3.500"/>',
    signup: '<circle cx="10" cy="8" r="3.500"/><path d="M3.500 20c.5-4 3-6 6.500-6s6 2 6.500 6M18.500 8v6M15.500 11h6"/>',
    all: '<rect x="4" y="4" width="6.500" height="6.500" rx="1.500"/><rect x="13.500" y="4" width="6.500" height="6.500" rx="1.500"/><rect x="4" y="13.500" width="6.500" height="6.500" rx="1.500"/><rect x="13.500" y="13.500" width="6.500" height="6.500" rx="1.500"/>',
    html: '<path d="m8.500 7-5 5 5 5M15.500 7l5 5-5 5"/>',
    css: '<path d="M9 4c-3 0-3 1.500-3 4s0 4-2.500 4C6 12 6 13.500 6 16s0 4 3 4M15 4c3 0 3 1.500 3 4s0 4 2.500 4C18 12 18 13.500 18 16s0 4-3 4"/>',
    javascript: '<path d="M13 3 5 14h6l-1 7 8-11h-6z"/>',
    check: '<path d="m5 12.500 4.500 4.500L19 7.500"/>',
    next: '<path d="m9 5 7 7-7 7"/>'
};

export function icon(name) {
    return `<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${ICONS[name] || ICONS.all}</svg>`;
}
