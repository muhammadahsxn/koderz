/**
 * Remembers stars from the game and the coding challenges. Always saved in this
 * browser; also saved to the account when logged in.
 * Item ids look like "game-3" and "challenge-12".
 */
import { apiRequest } from "../core/api.js";
import { showToast } from "../ui/toast.js";

export const practice = {
    key: "koderz-practice-guest",
    stars: {},
    times: [], // when each result was saved to the account
    online: false,

    async load(session) {
        if (session) this.key = `koderz-practice-${session.user.id}`;
        try {
            this.stars = JSON.parse(localStorage.getItem(this.key)) || {};
        } catch {
            this.stars = {};
        }
        if (!session) return;

        try {
            const { progress } = await apiRequest("/practice");
            this.online = true;
            this.times = progress.map(row => row.completed_at);
            const saved = Object.fromEntries(progress.map(row => [row.item_id, row.stars]));
            const offline = Object.entries(this.stars).filter(([id, stars]) => stars > (saved[id] || 0));
            for (const [id, stars] of Object.entries(saved)) {
                this.stars[id] = Math.max(stars, this.stars[id] || 0);
            }
            this.store();
            // Anything earned while offline is sent to the account now
            for (const [id, stars] of offline) {
                try {
                    this.stars[id] = (await this.send(id, stars)).stars;
                } catch (error) {
                    if (error.status !== 404) throw error;
                    delete this.stars[id]; // an admin deleted this level or challenge
                }
            }
            this.store();
        } catch (error) {
            console.warn("Practice progress is only saved in this browser:", error.message);
        }
    },

    get(id) {
        return this.stars[id] || 0;
    },

    /** Saves a result if it beats the old one. */
    async save(id, stars) {
        if (stars <= this.get(id)) return;
        this.stars[id] = stars;
        this.store();
        if (this.online) {
            try {
                await this.send(id, stars);
            } catch (error) {
                showToast(error.message, true);
            }
        }
    },

    store() {
        localStorage.setItem(this.key, JSON.stringify(this.stars));
    },

    send(id, stars) {
        return apiRequest(`/practice/${id}`, { method: "PUT", body: { stars } });
    }
};

/** Three stars, with the earned ones filled. */
export function starsHTML(count, total = 3) {
    const star = filled => `<svg class="star ${filled ? "on" : ""}" viewBox="0 0 24 24" aria-hidden="true"><path d="m12 3 2.700 5.700 6.300.8-4.600 4.300 1.200 6.200L12 17l-5.600 3 1.200-6.200L3 9.500l6.300-.8z"/></svg>`;
    return `<span class="stars" role="img" aria-label="${count} of ${total} stars">${Array.from({ length: total }, (_, i) => star(i < count)).join("")}</span>`;
}
