/**
 * The Express app: the API under /api, and the frontend folder for the rest.
 * server.js starts it, and the tests load it with a fake database.
 */
const path = require("path");
const express = require("express");
const cors = require("cors");
const { notFound, errorHandler } = require("./middleware/errorHandler");

const FRONTEND = path.join(__dirname, "..", "frontend");
const PORT = process.env.PORT || 5000;

const app = express();

// ---------- Middleware ----------

// Allow the frontend to call the API. CLIENT_ORIGIN can be a comma-separated
// list; by default we allow Live Server (5500) and this server itself.
const allowedOrigins = (process.env.CLIENT_ORIGIN ||
    `http://localhost:5500,http://127.0.0.1:5500,http://localhost:${PORT}`)
    .split(",").map(origin => origin.trim());

app.use(cors({ origin: allowedOrigins }));
app.use(express.json({ limit: "200kb" }));

// ---------- API routes (each file is named after its address) ----------

app.get("/api/health", (req, res) => {
    res.json({ message: "Welcome to Koderz API!", status: "Running successfully" });
});

// What the browser needs for the login. Both values may be public; never add the
// secret key here.
app.get("/api/config", (req, res) => {
    res.json({
        supabaseUrl: process.env.SUPABASE_URL,
        supabasePublishableKey: process.env.SUPABASE_PUBLISHABLE_KEY
    });
});

app.use("/api/profile", require("./routes/profile"));
app.use("/api/courses", require("./routes/courses"));
app.use("/api/lessons", require("./routes/lessons"));
app.use("/api/quizzes", require("./routes/quizzes"));
app.use("/api/practice", require("./routes/practice"));
app.use("/api/content", require("./routes/content"));
app.use("/api/dashboard", require("./routes/dashboard"));
app.use("/api/admin", require("./routes/admin"));

// Unknown /api/... URLs get a JSON 404 instead of an HTML page.
app.use("/api", notFound);

// ---------- Frontend ----------

app.use(express.static(FRONTEND));

// Any other page address gets a friendly "not found" page.
app.use((req, res, next) => {
    if (req.method !== "GET" || !req.accepts("html")) return next();
    res.status(404).sendFile(path.join(FRONTEND, "404.html"));
});

// ---------- Errors ----------

app.use(notFound);
app.use(errorHandler);

module.exports = app;
