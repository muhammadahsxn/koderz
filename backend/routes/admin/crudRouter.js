/**
 * The same four routes for lessons and quiz questions:
 *   GET    /       -> all rows (optionally ?course_id=)
 *   POST   /       -> add one
 *   PUT    /:id    -> edit one
 *   DELETE /:id    -> delete one
 *
 * Options:
 *   table      the database table
 *   columns    what GET returns
 *   order      the columns that GET sorts by
 *   one, many  the names in the JSON answers, like { lesson } and { lessons }
 *   label      the name in messages, like "Lesson not found."
 *   added      the message after adding one
 *   read       checks the request body and returns a clean row
 *   client     gets the request, returns the Supabase client to use
 */
const express = require("express");
const HttpError = require("../../utils/httpError");
const { unwrap } = require("../../utils/database");
const { parseId } = require("../../utils/validation");

// Postgres code 23503: the course_id does not exist.
function unwrapSaved(result) {
    if (result.error?.code === "23503") throw new HttpError(400, "That course does not exist.");
    return unwrap(result);
}

function createCrudRouter({ table, columns, order, one, many, label, added, read, client }) {
    const router = express.Router();
    const idLabel = `${label.toLowerCase()} id`;

    router.get("/", async (req, res) => {
        let query = client(req).from(table).select(columns);
        for (const column of order) query = query.order(column);
        if (req.query.course_id) query = query.eq("course_id", parseId(req.query.course_id, "course"));
        res.json({ [many]: unwrap(await query) });
    });

    router.post("/", async (req, res) => {
        const row = unwrapSaved(await client(req).from(table).insert(read(req.body)).select().single());
        res.status(201).json({ message: added, [one]: row });
    });

    router.put("/:id", async (req, res) => {
        const id = parseId(req.params.id, idLabel);
        const row = unwrapSaved(await client(req).from(table).update(read(req.body)).eq("id", id).select().maybeSingle());
        if (!row) throw new HttpError(404, `${label} not found.`);
        res.json({ message: `${label} updated.`, [one]: row });
    });

    router.delete("/:id", async (req, res) => {
        const id = parseId(req.params.id, idLabel);
        const deleted = unwrap(await client(req).from(table).delete().eq("id", id).select("id"));
        if (!deleted.length) throw new HttpError(404, `${label} not found.`);
        res.json({ message: `${label} deleted.` });
    });

    return router;
}

module.exports = createCrudRouter;
