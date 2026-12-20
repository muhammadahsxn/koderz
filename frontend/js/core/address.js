/**
 * Where the Koderz server is. Express serves these pages itself, so the API is
 * normally on the same address, whatever the port or domain. Only VS Code Live
 * Server (port 5500) needs the full URL.
 */
export const API_BASE = window.location.port === "5500" ? "http://localhost:5000" : "";
