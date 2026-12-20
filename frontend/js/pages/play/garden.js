/**
 * Draws Beeline on a 2D canvas and plays the steps of a program.
 */
import { beep } from "./sound.js";

const canvas = document.getElementById("gardenCanvas");
const context = canvas.getContext("2d");

const PETAL_COLOURS = ["#f0a0ab", "#b4abfb", "#f7bd7c"];
const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)").matches;

let map = [];           // the rows of the garden that is shown
let playId = 0;         // changes whenever a run is cancelled
let bee = null;         // { x, y, angle, hop }
let flowers = new Map(); // "x,y" -> { need, left, bloom }
let trail = [];
let sparks = [];

export const startOf = level => [level.start_x, level.start_y, level.direction];

/** Cancels the program that is playing. Returns the id of the new run. */
export function newRun() {
    return ++playId;
}

export const isCurrentRun = id => id === playId;

// ---------- Drawing ----------

function circle(x, y, radius, colour) {
    context.fillStyle = colour;
    context.beginPath();
    context.arc(x, y, radius, 0, Math.PI * 2);
    context.fill();
}

function ellipse(x, y, radiusX, radiusY, rotation, colour) {
    context.fillStyle = colour;
    context.beginPath();
    context.ellipse(x, y, radiusX, radiusY, rotation, 0, Math.PI * 2);
    context.fill();
}

function drawHedge(x, y, size) {
    context.fillStyle = "rgba(20, 70, 50, 0.16)";
    context.beginPath();
    context.roundRect(x + size * 0.1, y + size * 0.18, size * 0.86, size * 0.8, size * 0.24);
    context.fill();
    context.fillStyle = "#2f8c66";
    context.beginPath();
    context.roundRect(x + size * 0.06, y + size * 0.06, size * 0.88, size * 0.86, size * 0.26);
    context.fill();
    [[0.3, 0.28, 0.2], [0.66, 0.26, 0.22], [0.48, 0.54, 0.24], [0.22, 0.62, 0.13], [0.78, 0.6, 0.15]]
        .forEach(([dx, dy, r]) => circle(x + size * dx, y + size * dy, size * r, "#43a57c"));
    [[0.27, 0.22, 0.07], [0.62, 0.2, 0.08], [0.46, 0.46, 0.08]]
        .forEach(([dx, dy, r]) => circle(x + size * dx, y + size * dy, size * r, "#74c8a3"));
}

function drawFlower(x, y, size, flower, colour, time) {
    const cx = x + size / 2, cy = y + size / 2;
    const sway = reducedMotion ? 0 : Math.sin(time / 700 + x) * 0.06;
    ellipse(cx - size * 0.2, cy + size * 0.28, size * 0.17, size * 0.08, 0.5, "#3f9d76");
    ellipse(cx + size * 0.2, cy + size * 0.28, size * 0.17, size * 0.08, -0.5, "#3f9d76");

    const open = 0.8 + flower.bloom * 0.2;
    for (let i = 0; i < 6; i++) {
        const angle = (i / 6) * Math.PI * 2 + sway;
        const reach = size * 0.21 * open;
        ellipse(cx + Math.cos(angle) * reach, cy + Math.sin(angle) * reach,
            size * 0.17 * open, size * 0.115 * open, angle, flower.left ? "#ffffff" : colour);
    }
    circle(cx, cy, size * 0.14, flower.left ? "#f4d9a8" : "#fff3cf");

    if (flower.left && flower.need > 1) {
        context.fillStyle = "#14121a";
        context.font = `700 ${size * 0.22}px "DM Sans", sans-serif`;
        context.textAlign = "center";
        context.textBaseline = "middle";
        context.fillText(flower.left, cx, cy + size * 0.01);
    }
}

function drawBee(size, time) {
    const hover = reducedMotion ? 0 : Math.sin(time / 180) * size * 0.03;
    const cx = (bee.x + 0.5) * size, cy = (bee.y + 0.5) * size;
    ellipse(cx + size * 0.06, cy + size * 0.24, size * 0.2, size * 0.08, 0, "rgba(20, 60, 45, 0.22)");

    context.save();
    context.translate(cx + bee.hop[0] * size, cy - size * 0.08 + hover + bee.hop[1] * size);
    context.rotate(bee.angle);
    const flap = reducedMotion ? 0.8 : 0.65 + Math.abs(Math.sin(time / 45)) * 0.35;
    ellipse(-size * 0.04, -size * 0.2, size * 0.12, size * 0.19 * flap, -0.35, "rgba(255, 255, 255, 0.88)");
    ellipse(-size * 0.04, size * 0.2, size * 0.12, size * 0.19 * flap, 0.35, "rgba(255, 255, 255, 0.88)");
    ellipse(0, 0, size * 0.27, size * 0.185, 0, "#ffc94d");

    context.save();
    context.beginPath();
    context.ellipse(0, 0, size * 0.27, size * 0.185, 0, 0, Math.PI * 2);
    context.clip();
    context.fillStyle = "#2a2433";
    context.fillRect(-size * 0.2, -size * 0.2, size * 0.075, size * 0.4);
    context.fillRect(-size * 0.05, -size * 0.2, size * 0.075, size * 0.4);
    context.restore();

    circle(size * 0.2, 0, size * 0.125, "#2a2433");
    circle(size * 0.25, -size * 0.055, size * 0.035, "#ffffff");
    circle(size * 0.25, size * 0.055, size * 0.035, "#ffffff");
    context.strokeStyle = "#2a2433";
    context.lineWidth = size * 0.025;
    context.lineCap = "round";
    context.beginPath();
    context.moveTo(size * 0.29, -size * 0.05);
    context.quadraticCurveTo(size * 0.38, -size * 0.07, size * 0.4, -size * 0.14);
    context.moveTo(size * 0.29, size * 0.05);
    context.quadraticCurveTo(size * 0.38, size * 0.07, size * 0.4, size * 0.14);
    context.stroke();
    context.restore();
}

function draw(time) {
    const columns = map[0].length, rows = map.length;
    const box = canvas.parentElement.getBoundingClientRect();
    const size = Math.floor(Math.min(box.width / columns, box.height / rows));
    const width = size * columns, height = size * rows;
    const ratio = window.devicePixelRatio || 1;

    if (canvas.width !== Math.round(width * ratio) || canvas.height !== Math.round(height * ratio)) {
        canvas.width = Math.round(width * ratio);
        canvas.height = Math.round(height * ratio);
        canvas.style.width = `${width}px`;
        canvas.style.height = `${height}px`;
    }
    context.setTransform(ratio, 0, 0, ratio, 0, 0);
    context.clearRect(0, 0, width, height);

    map.forEach((row, y) => [...row].forEach((tile, x) => {
        context.fillStyle = (x + y) % 2 ? "#a9e6c9" : "#b9eed4";
        context.fillRect(x * size, y * size, size, size);
        if (tile === "~") {
            context.fillStyle = "#8fd3ee";
            context.beginPath();
            context.roundRect(x * size + size * 0.05, y * size + size * 0.08, size * 0.9, size * 0.84, size * 0.3);
            context.fill();
            const drift = reducedMotion ? 0 : Math.sin(time / 900 + x * 2) * size * 0.06;
            ellipse(x * size + size * 0.4 + drift, y * size + size * 0.38, size * 0.16, size * 0.03, 0, "#d5f1fb");
            ellipse(x * size + size * 0.6 - drift, y * size + size * 0.62, size * 0.12, size * 0.03, 0, "#d5f1fb");
        } else if (tile === "." && (x * 7 + y * 5) % 3 === 0) {
            context.strokeStyle = "#86cfac";
            context.lineWidth = Math.max(1.5, size * 0.03);
            context.lineCap = "round";
            context.beginPath();
            context.moveTo(x * size + size * 0.3, y * size + size * 0.72);
            context.lineTo(x * size + size * 0.26, y * size + size * 0.6);
            context.moveTo(x * size + size * 0.36, y * size + size * 0.72);
            context.lineTo(x * size + size * 0.4, y * size + size * 0.57);
            context.stroke();
        }
    }));

    // Dotted line showing where the bee has been
    if (trail.length > 1) {
        context.strokeStyle = "rgba(20, 18, 26, 0.4)";
        context.lineWidth = size * 0.045;
        context.lineCap = "round";
        context.setLineDash([0.1, size * 0.14]);
        context.beginPath();
        trail.forEach(([x, y], i) => context[i ? "lineTo" : "moveTo"]((x + 0.5) * size, (y + 0.5) * size));
        context.stroke();
        context.setLineDash([]);
    }

    let colourIndex = 0;
    map.forEach((row, y) => [...row].forEach((tile, x) => {
        if (tile === "#") drawHedge(x * size, y * size, size);
        const flower = flowers.get(`${x},${y}`);
        if (flower) {
            const target = flower.left ? (1 - flower.left / flower.need) * 0.5 : 1;
            flower.bloom += (target - flower.bloom) * 0.15;
            drawFlower(x * size, y * size, size, flower, PETAL_COLOURS[colourIndex++ % 3], time);
        }
    }));

    sparks = sparks.filter(spark => spark.life > 0);
    sparks.forEach(spark => {
        spark.x += spark.vx;
        spark.y += spark.vy;
        spark.vy += 0.0016;
        spark.life -= 0.022;
        context.globalAlpha = Math.max(0, spark.life);
        circle((spark.x + 0.5) * size, (spark.y + 0.5) * size, size * 0.05, spark.colour);
        context.globalAlpha = 1;
    });

    drawBee(size, time);
    requestAnimationFrame(draw);
}

function burst(x, y, count) {
    if (reducedMotion) return;
    for (let i = 0; i < count; i++) {
        const angle = Math.random() * Math.PI * 2, speed = 0.012 + Math.random() * 0.03;
        sparks.push({ x, y, vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed - 0.015, life: 1, colour: [...PETAL_COLOURS, "#ffc94d"][i % 4] });
    }
}

// ---------- Playing the steps ----------

const angleOf = direction => (direction - 1) * Math.PI / 2;

/** Puts the bee at the start of one garden of a level. */
export function setGarden(level, index) {
    map = level.maps[index];
    const [x, y, direction] = startOf(level);
    bee = { x, y, angle: angleOf(direction), hop: [0, 0] };
    trail = [[x, y]];
    sparks = [];
    flowers = new Map();
    map.forEach((row, rowY) => [...row].forEach((tile, tileX) => {
        if (/[1-9]/.test(tile)) flowers.set(`${tileX},${rowY}`, { need: Number(tile), left: Number(tile), bloom: 0 });
    }));
    document.getElementById("gardenLabel").textContent =
        level.maps.length > 1 ? `Garden ${index + 1} of ${level.maps.length}` : "";
}

// Calls update(0..1) every frame for `duration` ms. Resolves false if cancelled.
export function animate(duration, id, update) {
    return new Promise(resolve => {
        const began = performance.now();
        const frame = now => {
            if (id !== playId) return resolve(false);
            const progress = Math.min(1, Math.max(0, (now - began) / duration));
            update(progress * (2 - progress));
            if (progress < 1) requestAnimationFrame(frame);
            else resolve(true);
        };
        requestAnimationFrame(frame);
    });
}

export async function playSteps(steps, id) {
    // Long programs play faster, so nobody waits for half a minute
    const pace = Math.max(60, Math.min(260, 9000 / Math.max(steps.length, 1)));

    for (const step of steps) {
        const from = { ...bee };
        let alive = true;
        if (step.type === "move") {
            trail.push([from.x, from.y]);
            alive = await animate(pace, id, t => {
                bee.x = from.x + (step.x - from.x) * t;
                bee.y = from.y + (step.y - from.y) * t;
                trail[trail.length - 1] = [bee.x, bee.y];
            });
        } else if (step.type === "turn") {
            alive = await animate(pace * 0.8, id, t => { bee.angle = from.angle + step.by * t * Math.PI / 2; });
        } else if (step.type === "pollinate") {
            flowers.get(`${step.x},${step.y}`).left = step.left;
            beep(step.left ? 440 : 660);
            burst(step.x, step.y, step.left ? 4 : 12);
            alive = await animate(pace, id, t => { bee.hop = [0, -Math.sin(t * Math.PI) * 0.16]; });
        } else { // bump or miss
            beep(150, 0.2);
            const dx = Math.cos(from.angle) * 0.22, dy = Math.sin(from.angle) * 0.22;
            alive = await animate(320, id, t => {
                bee.hop = step.type === "bump"
                    ? [Math.sin(t * Math.PI) * dx, Math.sin(t * Math.PI) * dy]
                    : [Math.sin(t * Math.PI * 4) * 0.08, 0];
            });
        }
        if (!alive) return false;
        bee.hop = [0, 0];
    }
    return true;
}

/** Sparks from every flower, for a solved level. */
export function celebrate() {
    for (const key of flowers.keys()) burst(...key.split(",").map(Number), 14);
}

export function startDrawing() {
    requestAnimationFrame(draw);
}
