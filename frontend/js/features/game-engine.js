/**
 * The rules of Beeline, the Koderz coding game. No drawing here:
 * simulateGarden() runs a program on one garden and returns the list of things
 * the bee did, which pages/play/garden.js then shows.
 *
 * The levels are in the database (game_levels) and edited on the admin page.
 *
 * Garden map:  .  grass    #  hedge (blocks the bee)    ~  pond (fly over it)
 *              1-9  a flower that needs that many pollinate() calls
 */
/**
 * Runs `code` on one garden. Returns { steps, won, message, endless }.
 * This function is also copied into a Web Worker as text, so it must not use
 * anything defined outside itself.
 */
export function simulateGarden(code, map, start) {
    const DIRECTIONS = [[0, -1], [1, 0], [0, 1], [-1, 0]]; // up, right, down, left
    const MAX_ACTIONS = 600;
    const MAX_QUESTIONS = 20000;

    const flowers = {};
    map.forEach((row, y) => [...row].forEach((tile, x) => {
        if (/[1-9]/.test(tile)) flowers[`${x},${y}`] = Number(tile);
    }));

    let [x, y, direction] = start;
    let questions = 0;
    const steps = [];

    class Stop extends Error {}
    const add = step => {
        steps.push({ ...step, x, y, direction });
        if (steps.length >= MAX_ACTIONS) throw new Stop("The bee got tired. Does your loop ever stop?");
    };
    const ask = answer => () => {
        if (++questions > MAX_QUESTIONS) throw new Stop("Your loop never stops. Does the bee move inside it?");
        return answer();
    };
    const isBlocked = () => {
        const [dx, dy] = DIRECTIONS[direction];
        const tile = map[y + dy]?.[x + dx];
        return tile === undefined || tile === "#";
    };
    const need = () => flowers[`${x},${y}`] || 0;
    const remaining = () => Object.values(flowers).filter(count => count > 0).length;

    const commands = {
        forward(count = 1) {
            if (!Number.isInteger(count) || count < 0) throw new Stop("forward() needs a whole number, like forward(2).");
            for (let i = 0; i < count; i++) {
                if (isBlocked()) {
                    add({ type: "bump" });
                    throw new Stop("Bump! Something is in the way.");
                }
                x += DIRECTIONS[direction][0];
                y += DIRECTIONS[direction][1];
                add({ type: "move" });
            }
        },
        left() { direction = (direction + 3) % 4; add({ type: "turn", by: -1 }); },
        right() { direction = (direction + 1) % 4; add({ type: "turn", by: 1 }); },
        pollinate() {
            if (!need()) {
                add({ type: "miss" });
                throw new Stop("There is no flower here that needs pollen.");
            }
            flowers[`${x},${y}`]--;
            add({ type: "pollinate", left: need() });
        },
        blocked: ask(isBlocked),
        onFlower: ask(() => need() > 0),
        petals: ask(need),
        flowersLeft: ask(remaining)
    };

    let message = "";
    try {
        new Function(...Object.keys(commands), `"use strict";\n${code}`)(...Object.values(commands));
    } catch (error) {
        message = error instanceof Stop ? error.message : `${error.name}: ${error.message}`;
    }

    const left = remaining();
    const won = !message && left === 0;
    if (!message && left) message = `${left} flower${left === 1 ? " still needs" : "s still need"} you.`;
    return { steps, won, message, endless: steps.length >= MAX_ACTIONS };
}

/** How many building blocks the program uses: commands, loops, ifs and functions. */
export function countBlocks(code) {
    const bare = code.replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*/g, "").replace(/"[^"\n]*"|'[^'\n]*'/g, "");
    return (bare.match(/\b(forward|left|right|pollinate)\s*\(|\b(for|while|if|else|function)\b|=>/g) || []).length;
}

export function starsFor(blocks, par) {
    if (blocks <= par) return 3;
    return blocks <= Math.ceil(par * 1.5) ? 2 : 1;
}
