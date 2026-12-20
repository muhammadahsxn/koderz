/**
 * Small helpers for working with Supabase results.
 */

/** Returns the data of a Supabase result, or throws its error. */
function unwrap({ data, error }) {
    if (error) throw error;
    return data;
}

/** True when a table does not exist, because an SQL file has not been run yet. */
function isMissingTable(error) {
    return error?.code === "PGRST205" || error?.code === "42P01";
}

module.exports = { unwrap, isMissingTable };
