/**
 * Sounds of the game, made with the Web Audio API (no files).
 */
let soundOn = localStorage.getItem("koderz-sound") !== "0";
let audio;
export function beep(frequency, length = 0.09, delay = 0) {
    if (!soundOn) return;
    audio ??= new AudioContext();
    const at = audio.currentTime + delay;
    const tone = audio.createOscillator();
    const volume = audio.createGain();
    tone.type = "triangle";
    tone.frequency.value = frequency;
    volume.gain.setValueAtTime(0.09, at);
    volume.gain.exponentialRampToValueAtTime(0.001, at + length);
    tone.connect(volume).connect(audio.destination);
    tone.start(at);
    tone.stop(at + length);
}

export function isSoundOn() {
    return soundOn;
}

export function toggleSound() {
    soundOn = !soundOn;
    localStorage.setItem("koderz-sound", soundOn ? "1" : "0");
}
