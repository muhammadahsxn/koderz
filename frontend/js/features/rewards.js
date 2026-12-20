/**
 * Works out XP, level, streak and badges from real activity.
 * Nothing is stored: the numbers always follow from what the student did.
 *
 *   XP:    10 per lesson, up to 50 per course quiz (best score), 5 per practice star
 *   Level: 2 starts at 50 XP, 3 at 200, 4 at 450, 5 at 800 ...
 */
import { COURSE_SLUGS } from "../ui/courses.js";
import { practice } from "./practice.js";

function xpForLevel(level) {
    return 50 * (level - 1) ** 2;
}

/** Days in a row with activity, ending today (or yesterday, so it isn't lost at midnight). */
function countStreak(times) {
    const days = new Set(times.map(time => new Date(time).toDateString()));
    const day = new Date();
    if (!days.has(day.toDateString())) day.setDate(day.getDate() - 1);
    let streak = 0;
    while (days.has(day.toDateString())) {
        streak++;
        day.setDate(day.getDate() - 1);
    }
    return streak;
}

export function computeRewards({ stats, courses, activity, practice: available }) {
    // Stars of one kind, without items that an admin has deleted since
    const starsFor = (kind, ids) => Object.entries(practice.stars)
        .filter(([id, stars]) => stars && id.startsWith(`${kind}-`) && (!ids || ids.includes(Number(id.split("-")[1]))))
        .map(([, stars]) => stars);
    const add = list => list.reduce((total, stars) => total + stars, 0);

    const game = starsFor("game", available.level_ids);
    const solved = starsFor("challenge", available.challenge_ids);
    const levels = game.length;
    const gameStars = add(game);
    const challenges = solved.length;
    const levelTotal = available.level_ids?.length || 0;
    const bestScores = courses.map(course => course.best_quiz_score || 0);

    const xp = stats.completed_lessons * 10
        + bestScores.reduce((total, score) => total + Math.round(score / 2), 0)
        + (gameStars + add(solved)) * 5;
    const level = Math.floor(Math.sqrt(xp / 50)) + 1;
    const streak = countStreak([...activity.lessons, ...activity.quizzes, ...practice.times]);

    const badges = [
        { name: "First steps", about: "Finish a lesson", icon: "courses", tone: "html", earned: stats.completed_lessons > 0 },
        { name: "On a roll", about: "Learn 3 days in a row", icon: "flame", tone: "javascript", earned: streak >= 3 },
        { name: "Quiz ace", about: "Score 100% on a quiz", icon: "quizzes", tone: "css", earned: bestScores.includes(100) },
        { name: "Problem solver", about: "Solve 5 challenges", icon: "challenges", tone: "css", earned: challenges >= 5 },
        { name: "Beekeeper", about: "Finish every Beeline level", icon: "play", tone: "javascript", earned: levelTotal > 0 && levels >= levelTotal },
        ...courses.map(course => ({
            name: `${course.title} certificate`,
            about: course.certificate_date ? "View and print it" : "All lessons, and 70% on the quiz",
            icon: COURSE_SLUGS.includes(course.slug) ? course.slug : "courses",
            tone: course.slug,
            earned: Boolean(course.certificate_date),
            href: course.certificate_date ? `certificate.html?course=${course.id}` : ""
        }))
    ];

    return {
        xp, level, streak, badges, levels, levelTotal, gameStars, challenges,
        challengeTotal: available.challenge_ids?.length || 0,
        nextLevelAt: xpForLevel(level + 1),
        levelProgress: Math.round(((xp - xpForLevel(level)) / (xpForLevel(level + 1) - xpForLevel(level))) * 100)
    };
}
