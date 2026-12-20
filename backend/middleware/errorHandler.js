/**
 * Central error handling.
 * Express 5 automatically forwards errors thrown inside async route handlers
 * here, so routes do not need their own try/catch blocks.
 */
const HttpError = require("../utils/httpError");
const { isMissingTable } = require("../utils/database");

// Which SQL file creates a table. All other tables are in 01_core_tables.sql.
const MIGRATIONS = [
    [/challenges|game_levels|playground_templates/, "03_practice_content_tables.sql"],
    [/practice_progress/, "02_practice_progress.sql"]
];

function notFound(req, res) {
    res.status(404).json({ message: `Route not found: ${req.method} ${req.originalUrl}` });
}

// Express only sees a function with four parameters as an error handler.
function errorHandler(err, req, res, next) {
    // Malformed JSON body sent by the client
    if (err.type === "entity.parse.failed") {
        return res.status(400).json({ message: "Request body must be valid JSON." });
    }

    if (err.type === "entity.too.large") {
        return res.status(413).json({ message: "That is too large to save." });
    }

    if (err instanceof HttpError) {
        return res.status(err.status).json({ message: err.message });
    }

    // Anything else is unexpected: log details on the server, keep the
    // response generic so we never leak database internals to the browser.
    console.error("Unexpected error:", err);

    // Missing table permissions: a setup step was skipped, so say which one.
    if (err.code === "42501") {
        return res.status(503).json({
            message: "The database is not set up yet. Run database/fix-permissions.sql in the Supabase SQL Editor."
        });
    }

    // Missing table: say which SQL file creates it.
    if (isMissingTable(err)) {
        const file = MIGRATIONS.find(([tables]) => tables.test(err.message))?.[1] || "01_core_tables.sql";
        return res.status(503).json({
            message: `A database table is missing. Run database/migrations/${file} in the Supabase SQL Editor.`
        });
    }

    res.status(500).json({ message: "Something went wrong on the server. Please try again." });
}

module.exports = { notFound, errorHandler };
