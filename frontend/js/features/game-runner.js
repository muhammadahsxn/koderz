/**
 * Runs a Beeline program safely, for the game and the admin page.
 *
 * In plain English: the program runs inside a Web Worker, inside a sandboxed
 * iframe, so it can't touch Koderz and an endless loop can't freeze the page.
 * It sends back a list of steps for every garden.
 */
import { simulateGarden } from "./game-engine.js";

const RUNNER_PAGE = `<script>
const source = ${JSON.stringify(`${simulateGarden.toString()}
onmessage = event => {
    const { code, maps, start } = event.data;
    postMessage(maps.map(map => simulateGarden(code, map, start)));
};`).replace(/</g, "\\u003c")};
let worker;
addEventListener("message", event => {
    if (event.source !== parent) return;
    worker?.terminate();
    worker = new Worker(URL.createObjectURL(new Blob([source], { type: "text/javascript" })));
    const { id } = event.data;
    const reply = data => { clearTimeout(timer); worker.terminate(); parent.postMessage({ source: "koderz-game", id, ...data }, "*"); };
    const timer = setTimeout(() => reply({ error: "Your loop never stops, so the bee never took off." }), 2000);
    worker.onmessage = message => reply({ results: message.data });
    worker.onerror = () => reply({ error: "The program could not start. Check it for typos." });
    worker.postMessage(event.data);
});
parent.postMessage({ source: "koderz-game", ready: true }, "*");
<\/script>`;

const runnerFrame = document.createElement("iframe");
runnerFrame.setAttribute("sandbox", "allow-scripts");
runnerFrame.hidden = true;
runnerFrame.title = "Program runner";

const runnerReady = new Promise(resolve => {
    addEventListener("message", event => {
        if (event.source === runnerFrame.contentWindow && event.data?.ready) resolve();
    });
});
runnerFrame.srcdoc = RUNNER_PAGE;
document.body.append(runnerFrame);

let runCounter = 0;
export async function runProgram(code, maps, start) {
    await runnerReady;
    const id = ++runCounter;
    return new Promise(resolve => {
        const listen = event => {
            if (event.source !== runnerFrame.contentWindow || event.data?.id !== id) return;
            removeEventListener("message", listen);
            resolve(event.data);
        };
        addEventListener("message", listen);
        runnerFrame.contentWindow.postMessage({ id, code, maps, start }, "*");
    });
}
