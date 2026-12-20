/**
 * play.html: the Beeline game. The levels come from the database. The runner runs
 * the student's program and returns a list of steps, and garden.js plays them.
 */
import { apiRequest } from "../../core/api.js";
import { initPage } from "../../core/page.js";
import { escapeHTML } from "../../ui/html.js";
import { setupEditor, setEditorValue, typeText } from "../../features/code-editor.js";
import { countBlocks, starsFor } from "../../features/game-engine.js";
import { runProgram } from "../../features/game-runner.js";
import { practice, starsHTML } from "../../features/practice.js";
import { startOf, newRun, isCurrentRun, setGarden, animate, playSteps, celebrate, startDrawing } from "./garden.js";
import { beep, isSoundOn, toggleSound } from "./sound.js";

const canvas = document.getElementById("gardenCanvas");
const codeEditor = document.getElementById("gameCode");
const runButton = document.getElementById("runGame");
const statusBox = document.getElementById("gameStatus");

let levels = [];        // from /api/content/game-levels
let levelIndex = 0;

const level = () => levels[levelIndex];
const codeKey = () => `koderz-game-code-${level().id}`;
const starsOf = index => practice.get(`game-${levels[index].id}`);

// ---------- Running a program ----------

function setGameStatus(message, type = "") {
    statusBox.textContent = message;
    statusBox.className = `game-status ${type}`;
}

async function play() {
    const id = newRun();
    const code = codeEditor.value;
    localStorage.setItem(codeKey(), code);
    document.getElementById("winPanel").hidden = true;

    const withoutComments = code.replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*/g, "");
    if (!withoutComments.trim()) return setGameStatus("Write a command first, like forward(2);", "is-bad");

    runButton.textContent = "Stop";
    setGameStatus("Flying...");
    setGarden(level(), 0);

    const { results, error } = await runProgram(code, level().maps, startOf(level()));
    if (!isCurrentRun(id)) return;

    if (error) {
        setGameStatus(error, "is-bad");
    } else {
        for (let index = 0; index < results.length; index++) {
            setGarden(level(), index);
            // A loop that never ends: the start of it is enough to see what happens
            const { steps, endless } = results[index];
            if (!await playSteps(endless ? steps.slice(0, 40) : steps, id)) return;
            if (!results[index].won) {
                setGameStatus(results[index].message, "is-bad");
                runButton.textContent = "Run";
                return;
            }
            await animate(index < results.length - 1 ? 500 : 250, id, () => {});
            if (!isCurrentRun(id)) return;
        }
        win(code);
    }
    runButton.textContent = "Run";
}

function stop() {
    newRun();
    runButton.textContent = "Run";
    setGarden(level(), 0);
    setGameStatus("");
}

function win(code) {
    const blocks = countBlocks(code);
    const stars = starsFor(blocks, level().par);
    [523, 659, 784, 1047].forEach((note, i) => beep(note, 0.2, i * 0.1));
    celebrate();

    const isLast = levelIndex === levels.length - 1;
    const panel = document.getElementById("winPanel");
    panel.innerHTML = `
        ${starsHTML(stars)}
        <h2>${isLast ? "The whole garden is in bloom" : "In full bloom"}</h2>
        <p>You used ${blocks} block${blocks === 1 ? "" : "s"}.${stars < 3 ? ` Use ${level().par} or fewer for three stars.` : ""}</p>
        <div class="card-actions">
            ${isLast ? `<a class="btn btn-primary btn-sm" href="challenges.html">Try a challenge</a>` : `<button type="button" class="btn btn-primary btn-sm" id="nextLevel">Next level</button>`}
            <button type="button" class="btn btn-outline btn-sm" id="stayHere">Keep editing</button>
        </div>`;
    panel.hidden = false;
    setGameStatus("Every flower is pollinated.", "is-good");
    panel.querySelector("#nextLevel")?.addEventListener("click", () => openLevel(levelIndex + 1));
    panel.querySelector("#stayHere").addEventListener("click", () => { panel.hidden = true; codeEditor.focus(); });

    practice.save(`game-${level().id}`, stars);
    renderLevelPicker();
}

// ---------- Levels ----------

const isUnlocked = index => index === 0 || starsOf(index - 1) > 0 || starsOf(index) > 0;

function renderLevelPicker() {
    document.getElementById("levelPicker").innerHTML = levels.map((item, index) => {
        const open = isUnlocked(index);
        const stars = starsOf(index);
        return `<button type="button" class="level-button ${index === levelIndex ? "active" : ""} ${stars ? "done" : ""}" data-level="${index}"
                    ${open ? "" : "disabled"} ${index === levelIndex ? 'aria-current="true"' : ""}
                    aria-label="Level ${index + 1}: ${escapeHTML(item.title)}${open ? `, ${stars} of 3 stars` : ", locked"}">
                    <strong>${index + 1}</strong>${starsHTML(stars)}
                </button>`;
    }).join("");
    const total = levels.reduce((sum, _, index) => sum + starsOf(index), 0);
    document.getElementById("starTotal").textContent = `${total} of ${levels.length * 3} stars`;
}

function openLevel(index) {
    newRun();
    levelIndex = index;
    const item = level();
    document.getElementById("levelTitle").textContent = `${index + 1}. ${item.title}`;
    document.getElementById("levelTeaches").textContent = item.teaches;
    document.getElementById("levelGoal").textContent = item.goal;
    document.getElementById("levelPar").textContent = `Three stars: ${item.par} blocks or fewer`;
    document.getElementById("winPanel").hidden = true;
    canvas.setAttribute("aria-label", `Garden for level ${index + 1}, ${item.title}. ${item.goal}`);
    setEditorValue(codeEditor, localStorage.getItem(codeKey()) ?? item.starter);
    runButton.textContent = "Run";
    setGameStatus("");
    setGarden(level(), 0);
    updateBlockCount();
    renderLevelPicker();
}

function updateBlockCount() {
    const blocks = countBlocks(codeEditor.value);
    document.getElementById("blockCount").textContent = `${blocks} block${blocks === 1 ? "" : "s"}`;
}

function paintSoundButton() {
    const button = document.getElementById("soundButton");
    button.textContent = isSoundOn() ? "Sound off" : "Sound on";
    button.setAttribute("aria-pressed", String(isSoundOn()));
}

// ---------- Start-up ----------

async function start() {
    setupEditor(codeEditor, "js");
    paintSoundButton();
    runButton.disabled = true;

    const page = await initPage({ active: "play", requireLogin: false });
    try {
        const [content] = await Promise.all([apiRequest("/content/game-levels"), practice.load(page?.session)]);
        levels = content.levels;
        if (!levels.length) throw new Error("There are no levels yet.");
    } catch (error) {
        window.skeletons.clear();
        return setGameStatus(error.message, "is-bad");
    }
    runButton.disabled = false;
    // Start at the first level that is not solved yet
    openLevel(Math.max(0, levels.findIndex((_, index) => !starsOf(index))));
    startDrawing();

    runButton.addEventListener("click", () => runButton.textContent === "Stop" ? stop() : play());
    document.getElementById("resetGame").addEventListener("click", () => {
        stop();
        localStorage.removeItem(codeKey());
        setEditorValue(codeEditor, level().starter);
        updateBlockCount();
    });
    document.getElementById("soundButton").addEventListener("click", () => {
        toggleSound();
        paintSoundButton();
        beep(523);
    });
    document.getElementById("levelPicker").addEventListener("click", event => {
        const button = event.target.closest("[data-level]");
        if (button) openLevel(Number(button.dataset.level));
    });
    // Clicking a command writes it at the cursor
    document.getElementById("commandList").addEventListener("click", event => {
        const button = event.target.closest("[data-insert]");
        if (!button) return;
        codeEditor.focus();
        typeText(codeEditor, button.dataset.insert);
    });
    codeEditor.addEventListener("input", updateBlockCount);
    codeEditor.addEventListener("keydown", event => {
        if (event.key === "Enter" && (event.ctrlKey || event.metaKey)) {
            event.preventDefault();
            play();
        }
    });
}

start();
