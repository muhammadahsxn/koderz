/**
 * Starts Koderz (Node.js + Express).
 *
 * Start with:  npm run dev   (restarts when a backend file changes)
 *        or:   npm start
 *
 * The server also serves the frontend folder, so the whole app runs at
 * http://localhost:5000 . Opening the pages with Live Server also works.
 */
require("dotenv").config(); // first, because the other files read the settings

const app = require("./app");

const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
    console.log(`Koderz running at http://localhost:${PORT}`);
});
