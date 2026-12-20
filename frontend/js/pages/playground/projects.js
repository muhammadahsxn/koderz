/**
 * Saved projects. They are kept in this browser only.
 */
const PROJECTS_KEY = "koderz-projects";

export function getProjects() {
    try {
        return JSON.parse(localStorage.getItem(PROJECTS_KEY)) || [];
    } catch {
        return [];
    }
}

export function storeProject(project) {
    localStorage.setItem(PROJECTS_KEY, JSON.stringify([project, ...getProjects().filter(item => item.id !== project.id)]));
}

export function deleteProject(id) {
    localStorage.setItem(PROJECTS_KEY, JSON.stringify(getProjects().filter(item => item.id !== id)));
}
