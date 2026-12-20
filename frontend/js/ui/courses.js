/**
 * How a course looks: its colour, icon, levels and quiz score.
 */
import { icon } from "./icons.js";

// Each course has its own pastel colour (see "tone-" classes in css/base/tokens.css).
export const COURSE_SLUGS = ["html", "css", "javascript"];

export function courseTone(slug) {
    return `tone-${COURSE_SLUGS.includes(slug) ? slug : "other"}`;
}

// White round icon for a course.
export function courseIcon(slug) {
    return `<span class="round-icon">${icon(COURSE_SLUGS.includes(slug) ? slug : "courses")}</span>`;
}

// Colour class for a quiz percentage
export function scoreClass(percent) {
    if (percent >= 70) return "score-high";
    if (percent >= 50) return "score-mid";
    return "score-low";
}

// The order number of a lesson also sets its level. Returns only the levels
// that have lessons, each lesson with its number in the whole course.
const LEVELS = [
    { name: "Beginner", from: 1 },
    { name: "Intermediate", from: 100 },
    { name: "Advanced", from: 200 }
];

export function groupByLevel(lessons) {
    const numbered = lessons.map((lesson, index) => ({ ...lesson, number: index + 1 }));
    return LEVELS.map((level, i) => {
        const end = LEVELS[i + 1]?.from ?? Infinity;
        const items = numbered.filter(l => l.lesson_order >= level.from && l.lesson_order < end);
        return { name: level.name, lessons: items, done: items.filter(l => l.completed).length };
    }).filter(level => level.lessons.length);
}
