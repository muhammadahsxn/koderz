/**
 * skeleton.js - grey shapes that stand in for content while it loads.
 *
 * In the HTML:  <div id="stats" data-skeleton="stats"></div>
 * A page that shows either a list or one item adds data-skeleton-item, which
 * is used when the address has ?id= or ?course=.
 *
 * The page script then puts the real content in the same element, and the
 * shapes are gone. Where something can stay empty after an error, call
 * skeletons.clear().
 *
 * This is the only script that is not a module. It is loaded before all others
 * and needs none of them, so the shapes show at once. The shapes use the same CSS classes as the real
 * content, so that the page doesn't jump when it arrives.
 */
window.skeletons = (() => {
    const line = (width, height = 14) => `<span class="sk sk-line" style="width:${width};height:${height}px"></span>`;
    const circle = (size = 40) => `<span class="sk sk-circle" style="width:${size}px;height:${size}px"></span>`;
    const block = height => `<span class="sk sk-block" style="height:${height}px"></span>`;
    const repeat = (count, html) => Array.from({ length: count }, (_, index) => typeof html === "function" ? html(index) : html).join("");

    const cardTop = `<div class="card-top">${circle()}${line("40%")}</div>`;
    const card = `<div class="card sk-card">${cardTop}<div class="sk-end">${line("70%", 24)}</div>${line("35%")}</div>`;
    const resultRow = `<div class="quiz-result"><div class="sk-lines">${line("40%", 16)}${line("60%", 12)}</div>${line("56px", 28)}</div>`;
    const pageHead = `<div class="page-head"><div class="sk-lines">${line("min(420px, 80%)", 44)}${line("min(520px, 100%)")}</div></div>`;
    const pills = `${line("84px", 48)}${line("116px", 48)}${line("104px", 48)}${line("148px", 48)}`;
    const textLines = ["96%", "100%", "88%", "62%"].map(width => line(width)).join("");
    const table = `<div class="sk-table">${repeat(8, index => `<div>${line("28px")}${line(["55%", "42%", "64%"][index % 3])}${line("18%")}${line("90px", 30)}</div>`)}</div>`;

    const SKELETONS = {
        // Every page
        sidebar: `<span class="logo-mark" aria-hidden="true">K</span>
            <div class="side-links">${repeat(6, `<span class="side-link sk"></span>`)}</div>
            <div class="side-account"><span class="side-link side-logout sk"></span><span class="side-link sk"></span></div>`,

        // Dashboard
        name: line("min(240px, 60%)", 40),
        pills,
        cards: repeat(4, card),
        practice: repeat(2, card),
        stats: repeat(4, `<div class="stat"><div class="sk-lines">${line("50%", 30)}${line("70%")}</div></div>`),
        badges: repeat(8, `<div class="badge-item">${circle()}<div class="sk-lines">${line("50%")}${line("75%", 11)}</div></div>`),
        results: repeat(3, resultRow),
        rail: `<div class="rail-person">${circle(68)}${line("130px", 18)}</div>
            <div class="panel level-panel">${line("45%", 20)}${line("100%", 10)}${line("50%", 12)}</div>
            ${repeat(2, `<div class="rail-row">${circle()}${line("55%")}</div>`)}
            <div class="panel"><div class="sk-lines">${line("35%", 12)}${line("45%", 26)}${block(140)}</div></div>
            <div class="section-title">${line("40%", 16)}</div>
            <div class="rail-courses">${repeat(3, card)}</div>`,

        // Courses and lessons
        courses: `${pageHead}<div class="card-grid courses">${repeat(3, card)}</div>`,
        course: `<div class="breadcrumb">${line("130px")}</div>
            <div class="card sk-card course-banner">${cardTop}<div class="sk-end">${line("45%", 40)}</div>${line("70%")}<div class="card-actions">${line("120px", 44)}${line("110px", 44)}</div></div>
            <div class="level-head">${line("130px", 22)}</div>
            <div class="panel"><div class="lesson-list">${repeat(7, index => `<div class="sk-row">${circle(38)}${line(["45%", "60%", "38%"][index % 3])}</div>`)}</div></div>`,
        lesson: `<div class="breadcrumb">${line("260px")}</div>
            <div class="lesson-layout">
                <div class="sk-lines sk-text">${line("110px")}${line("65%", 44)}${textLines}${textLines}${block(320)}</div>
                <div class="lesson-sidebar"><div class="sk-row">${circle()}${line("40%", 20)}</div>${repeat(10, index => `<div class="sk-row">${circle(32)}${line(["60%", "48%", "72%"][index % 3])}</div>`)}</div>
            </div>`,

        // Quizzes
        quizzes: `${pageHead}<div class="card-grid courses quiz-cards">${repeat(3, card)}</div>`,
        quiz: `<div class="breadcrumb">${line("150px")}</div>${pageHead}<div class="quiz-progress"><div class="sk-lines">${line("130px")}${line("100%", 10)}</div></div>
            ${repeat(3, `<div class="question-card"><div class="sk-lines">${line("90px")}${line("70%", 22)}<div class="options">${repeat(4, block(60))}</div></div></div>`)}`,

        // Challenges and game
        challenges: `${pageHead}<div class="pills">${pills}</div><div class="card-grid courses small-cards">${repeat(8, card)}</div>`,
        challenge: `<div class="breadcrumb">${line("200px")}</div>
            <div class="challenge-layout">
                <div class="sk-lines sk-text">${line("130px", 28)}${line("60%", 36)}${textLines}${repeat(3, block(46))}</div>
                <div class="challenge-work">${block(300)}${line("160px", 44)}${block(290)}</div>
            </div>`,
        levels: repeat(12, block(64)),
        word: line("70px"),
        title: line("60%", 26),
        text: `<span class="sk-lines">${line("100%")}${line("70%")}</span>`,

        // Profile and certificate
        avatar: circle(132),
        certificate: `<div class="card-actions certificate-actions">${line("180px", 44)}${line("160px", 44)}</div>
            <div class="certificate sk-certificate">${line("90px", 22)}${line("160px")}${line("min(340px, 60vw)", 48)}${line("220px")}${line("min(200px, 50vw)", 28)}</div>`,

        // Playground and admin
        templates: repeat(6, `<div class="card sk-card">${line("60%", 18)}${line("90%")}${line("50%")}</div>`),
        "admin-stats": repeat(9, `<div class="stat"><div class="sk-lines">${line("35%", 30)}${line("60%")}</div></div>`),
        table,
        "admin-table": `<div class="panel"><div class="panel-title">${line("150px", 22)}</div>${table}</div>`
    };

    document.querySelectorAll("[data-skeleton]").forEach(box => {
        const params = new URLSearchParams(window.location.search);
        const oneItem = box.dataset.skeletonItem && (params.get("id") || params.get("course"));
        box.innerHTML = SKELETONS[oneItem ? box.dataset.skeletonItem : box.dataset.skeleton];
    });
    // The shapes say nothing to a screen reader, this does
    document.querySelector("main [data-skeleton], main[data-skeleton]")
        ?.insertAdjacentHTML("afterbegin", `<span class="sr-only">Loading...</span>`);

    /** Empties everything that still shows grey shapes, for when loading failed. */
    function clear() {
        document.querySelectorAll("[data-skeleton]").forEach(box => {
            if (box.querySelector(".sk")) box.replaceChildren();
        });
    }

    return { html: kind => SKELETONS[kind], clear };
})();
