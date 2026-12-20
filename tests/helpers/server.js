/**
 * Starts the real Express app on a free port, with the pretend Supabase.
 */
const fake = require("./fake-supabase");

// Put the pretend one in place before the app loads the real one
const configPath = require.resolve("../../backend/config/supabase.js");
require.cache[configPath] = { id: configPath, filename: configPath, loaded: true, exports: fake };
const app = require("../../backend/app");

let server;

async function startServer() {
    await new Promise(resolve => { server = app.listen(0, "127.0.0.1", resolve); });
}

function stopServer() {
    server.closeAllConnections();
    return new Promise(resolve => server.close(resolve));
}

/**
 * Sends a request:  await call("PUT", "/api/profile/me", { as: "student", body: { ... } })
 * Leave out `as` to send it without logging in. Returns { status, body }.
 */
async function call(method, path, { as, body, type = "application/json" } = {}) {
    const headers = {};
    if (as) headers.Authorization = `Bearer ${as}`;
    if (body !== undefined) headers["Content-Type"] = type;
    const isRaw = typeof body === "string" || Buffer.isBuffer(body);

    const response = await fetch(`http://127.0.0.1:${server.address().port}${path}`, {
        method, headers, body: body === undefined || isRaw ? body : JSON.stringify(body)
    });
    const text = await response.text();
    const isJson = response.headers.get("content-type")?.includes("json");
    return { status: response.status, body: isJson ? JSON.parse(text) : text };
}

module.exports = { startServer, stopServer, call };
