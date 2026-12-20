/**
 * Throw this from a route to answer with a status code and a message that the
 * user may read:  throw new HttpError(404, "Lesson not found.");
 * middleware/errorHandler.js turns it into the response.
 */
class HttpError extends Error {
    constructor(status, message) {
        super(message);
        this.status = status;
    }
}

module.exports = HttpError;
