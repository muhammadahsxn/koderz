/**
 * Small input-validation helpers shared by the routes.
 * Each helper either returns a clean value or throws a 400 HttpError
 * with a message that is safe to show to the user.
 */
const HttpError = require("./httpError");

// Positive whole-number id from a URL parameter, e.g. /lessons/12
function parseId(value, label = "id") {
    const id = Number(value);
    if (!Number.isInteger(id) || id <= 0) {
        throw new HttpError(400, `Invalid ${label}.`);
    }
    return id;
}

// Required text with length limits. Trims whitespace.
function requireText(value, label, { min = 1, max = 1000 } = {}) {
    if (typeof value !== "string") {
        throw new HttpError(400, `${label} is required.`);
    }
    const text = value.trim();
    if (text.length < min) {
        throw new HttpError(400, `${label} must be at least ${min} characters.`);
    }
    if (text.length > max) {
        throw new HttpError(400, `${label} must be at most ${max} characters.`);
    }
    return text;
}

// Optional text: returns "" when missing.
function optionalText(value, label, { max = 1000 } = {}) {
    if (value === undefined || value === null || value === "") return "";
    return requireText(value, label, { min: 0, max });
}

// Optional code. Unlike text it is not trimmed, because spaces and new lines matter.
function optionalCode(value, label, { max = 20000 } = {}) {
    if (value === undefined || value === null) return "";
    if (typeof value !== "string") throw new HttpError(400, `${label} must be text.`);
    const code = value.replace(/\r\n/g, "\n");
    if (code.length > max) throw new HttpError(400, `${label} must be at most ${max} characters.`);
    return code;
}

// Whole number between min and max.
function parseWhole(value, label, min, max) {
    const number = value === "" || value === null ? NaN : Number(value);
    if (!Number.isInteger(number) || number < min || number > max) {
        throw new HttpError(400, `${label} must be a whole number between ${min} and ${max}.`);
    }
    return number;
}

// One value from a fixed list.
function parseChoice(value, label, choices) {
    if (!choices.includes(value)) throw new HttpError(400, `${label} must be one of: ${choices.join(", ")}.`);
    return value;
}

// One of A, B, C, D
function parseOption(value, label = "Answer") {
    const option = String(value || "").trim().toUpperCase();
    if (!["A", "B", "C", "D"].includes(option)) {
        throw new HttpError(400, `${label} must be A, B, C or D.`);
    }
    return option;
}

module.exports = { parseId, parseWhole, parseChoice, parseOption, requireText, optionalText, optionalCode };
