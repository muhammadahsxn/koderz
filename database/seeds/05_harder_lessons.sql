-- =====================================================================
-- 05 - 9 harder lessons and 18 harder quiz questions
-- Run after 04. Safe to run again: a lesson or question is only added when
-- the course does not have one with the same title.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. LESSONS
-- ---------------------------------------------------------------------

-- HTML lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Audio, Video and Figures$k$, $k$A page can hold more than text and images. HTML has its own elements for sound and video, so you don't need a plugin.

## Playing media
- `<video controls>` shows a video with play, volume and full-screen buttons.
- `<audio controls>` does the same for sound.
- A `<source>` inside them gives the file and its type. You can list several, and the browser plays the first one it understands.
- Text between the tags is shown only when the browser can't play the file.

Leave out `controls` and the visitor has no way to stop the sound, so always include it.

## Captions and figures
- `<track kind="captions" src="captions.vtt">` adds subtitles for people who can't hear the video.
- `<figure>` groups a picture, chart or piece of code with its caption.
- `<figcaption>` is that caption.

## Loading less
Add `loading="lazy"` to images far down the page. The browser then waits to download them until the visitor scrolls near. Setting `width` and `height` stops the page from jumping when they arrive.$k$, $k$<figure>
    <svg viewBox="0 0 200 90" width="300" role="img" aria-label="Bar chart with three rising bars">
        <rect x="20" y="55" width="40" height="30" fill="#f0a0ab"/>
        <rect x="80" y="35" width="40" height="50" fill="#b4abfb"/>
        <rect x="140" y="10" width="40" height="75" fill="#8be0bd"/>
    </svg>
    <figcaption>Lessons finished in weeks 1, 2 and 3.</figcaption>
</figure>

<!-- Point src at a real file to hear something -->
<audio controls>
    <source src="song.mp3" type="audio/mpeg">
    Your browser can't play this file.
</audio>$k$, 8),
    ($k$Accessible Pages$k$, $k$Some people use a screen reader, which reads the page aloud. Others can't use a mouse. Good HTML works for all of them, and most of the work is choosing the right element.

## Start with the right element
- Use `<button>` for actions and `<a href>` for going somewhere. Both can be reached with the Tab key. A clickable `<div>` can't.
- Give every input a `<label>`. Clicking the label also focuses the input.
- Keep headings in order, because many people jump from heading to heading.

## Text for images
- Describe what matters: `alt="Graph showing sales doubling in May"`.
- Use an empty `alt=""` for pure decoration, so it is skipped.

## When HTML is not enough
ARIA attributes add missing information:

- `aria-label="Close"` names a button that only shows an icon.
- `aria-expanded="true"` says that a menu is open.
- `role="status"` reads out a message when it changes.

The first rule of ARIA is to avoid it when a normal element already does the job.

## Try it
Put your mouse away and use only Tab, Shift + Tab and Enter. If you get stuck, so do others.$k$, $k$<form>
    <label for="city">City</label>
    <input id="city" autocomplete="address-level2">

    <!-- An icon button needs a name -->
    <button type="button" aria-label="Clear city" id="clear">✕</button>
    <p role="status" id="message"></p>
</form>

<script>
    document.getElementById("clear").addEventListener("click", () => {
        const city = document.getElementById("city");
        city.value = "";
        city.focus();
        document.getElementById("message").textContent = "City cleared.";
    });
</script>$k$, 9),
    ($k$Details and Dialogs$k$, $k$Some interactive parts are built into HTML. They open, close and work with the keyboard without you writing much code.

## Show and hide
`<details>` hides its content until someone clicks the `<summary>`.

- Add the `open` attribute to start with it open.
- Give several of them the same `name`, and opening one closes the others.

## Pop-up windows
`<dialog>` is a window on top of the page.

- `dialog.showModal()` opens it and blocks the page behind it.
- `dialog.close()` closes it. The Escape key does too.
- A `<form method="dialog">` inside it closes the dialog when it is submitted.
- Style the dark layer behind it with `dialog::backdrop`.

## Suggestions while typing
Connect an input to a `<datalist>` with the `list` attribute. The visitor gets suggestions but can still type anything.

Before you build a widget in JavaScript, check whether HTML already has it.$k$, $k$<details name="faq" open>
    <summary>Is HTML a programming language?</summary>
    <p>No, it is a markup language. It describes structure.</p>
</details>
<details name="faq">
    <summary>Do I need JavaScript for this?</summary>
    <p>Not for opening and closing these.</p>
</details>

<p><button id="open">Open the dialog</button></p>

<dialog id="box">
    <p>This window is a dialog element.</p>
    <button id="close">Close</button>
</dialog>

<script>
    const box = document.getElementById("box");
    document.getElementById("open").addEventListener("click", () => box.showModal());
    document.getElementById("close").addEventListener("click", () => box.close());
</script>$k$, 10)
) as v(title, content, code_example, lesson_order)
where c.slug = 'html'
  and not exists (select 1 from public.lessons l where l.course_id = c.id and l.title = v.title);

-- CSS lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Transitions and Animations$k$, $k$Movement can show people what changed on the page. CSS gives you two tools for it.

## Transitions
A transition moves smoothly between two states, for example normal and hover.

- `transition: transform 0.3s ease;` goes on the normal state, not on `:hover`. That way it also plays on the way back.
- The parts are the property, the duration and the timing.

## Animations
An animation has its own steps and doesn't need a hover or click.

- `@keyframes` describes the steps, from `0%` to `100%`.
- `animation: bounce 1s infinite alternate;` runs them.

## Keep it smooth
Animate `transform` and `opacity`. The browser can do those cheaply. Animating `width`, `top` or `margin` makes it recalculate the layout on every frame.

## Respect people's settings
Some people get dizzy from movement and turn it off on their device. Check for that with `@media (prefers-reduced-motion: reduce)` and remove your animation there.$k$, $k$<style>
    .card {
        width: 160px;
        margin: 30px;
        padding: 24px;
        border-radius: 16px;
        background: #d6d1fe;
        transition: transform 0.3s ease, background 0.3s ease;
    }
    .card:hover {
        transform: translateY(-10px) rotate(-2deg);
        background: #b4abfb;
    }
    .ball {
        width: 40px;
        height: 40px;
        margin-left: 30px;
        border-radius: 50%;
        background: #f0a0ab;
        animation: slide 1.2s ease-in-out infinite alternate;
    }
    @keyframes slide {
        from { transform: translateX(0); }
        to { transform: translateX(180px); }
    }
    @media (prefers-reduced-motion: reduce) {
        .ball { animation: none; }
        .card { transition: none; }
    }
</style>

<div class="card">Hover over me</div>
<div class="ball"></div>$k$, 10),
    ($k$CSS Variables$k$, $k$A CSS variable stores a value under a name. Change it in one place and it changes everywhere it is used. The official name is custom property.

## Making and using one
- Make it with two dashes: `--brand: #8371f0;`
- Use it with `var()`: `color: var(--brand);`
- Add a backup value: `var(--brand, black)`.

## Where they live
Variables on `:root` work on the whole page. Set the same variable on another element, and everything inside that element gets the new value.

That makes themes easy. The components never change, only the variables do.

## Calculations
`calc()` mixes units: `width: calc(100% - 40px)`. It also works with variables: `padding: calc(var(--space) * 2)`.

`clamp(16px, 4vw, 32px)` gives a size that grows with the screen but stays between a smallest and a largest value.

## With JavaScript
`element.style.setProperty("--brand", "tomato")` changes a variable while the page is open. The Koderz course colours are made with variables too.$k$, $k$<style>
    :root {
        --background: #fdf8f5;
        --text: #14121a;
        --accent: #bdf0da;
        --space: 16px;
    }
    .dark {
        --background: #17141f;
        --text: #ece8f4;
        --accent: #8371f0;
    }
    .panel {
        padding: calc(var(--space) * 1.5);
        border-radius: var(--space);
        background: var(--background);
        color: var(--text);
        border: 1px solid #e8dbd5;
    }
    .panel button {
        padding: 10px 18px;
        border: none;
        border-radius: 999px;
        background: var(--accent);
        color: var(--text);
        cursor: pointer;
    }
</style>

<div class="panel" id="panel">
    <p>One class changes every colour.</p>
    <button id="theme">Switch theme</button>
</div>

<script>
    document.getElementById("theme").addEventListener("click", () => {
        document.getElementById("panel").classList.toggle("dark");
    });
</script>$k$, 11),
    ($k$Position and Layers$k$, $k$Normally, elements sit one after another. The `position` property takes one out of that order.

## The values
- `static` is the normal behaviour.
- `relative` moves an element from its normal place, and its old space stays empty.
- `absolute` places it inside the nearest parent that has a position. It no longer takes up space.
- `fixed` keeps it in the same spot on the screen while you scroll.
- `sticky` scrolls normally until it reaches an edge, then stays there.

Use `top`, `right`, `bottom` and `left` to say where. `inset: 0` sets all four to zero, so the element fills its parent.

## The usual pattern
Give the parent `position: relative` and the child `position: absolute`. Forget the parent, and the child is placed on the whole page instead.

## Layers
When elements overlap, a higher `z-index` is on top. It works on positioned elements and on flex and grid items.

A high `z-index` can't lift a child out of a parent that sits below something else. If your number seems to do nothing, look at the parent.$k$, $k$<style>
    .photo {
        position: relative;
        width: 260px;
        height: 160px;
        border-radius: 16px;
        background: linear-gradient(135deg, #f5c8c9, #b4abfb);
    }
    .label {
        position: absolute;
        left: 12px;
        bottom: 12px;
        padding: 6px 12px;
        border-radius: 999px;
        background: white;
    }
    .count {
        position: absolute;
        top: -10px;
        right: -10px;
        display: grid;
        place-items: center;
        width: 36px;
        height: 36px;
        border-radius: 50%;
        background: #14121a;
        color: white;
        z-index: 1;
    }
</style>

<br>
<div class="photo">
    <span class="label">Sunset</span>
    <span class="count">3</span>
</div>$k$, 12)
) as v(title, content, code_example, lesson_order)
where c.slug = 'css'
  and not exists (select 1 from public.lessons l where l.course_id = c.id and l.title = v.title);

-- JAVASCRIPT lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Array Methods$k$, $k$You already know `map()` and `filter()`. A few more methods replace most of the loops you would write by hand.

## Finding things
- `find()` returns the first item that passes the test, or `undefined`.
- `some()` is true when at least one item passes.
- `every()` is true when all of them do.
- `includes()` checks for an exact value.

## One result from many items
`reduce()` carries a value from item to item. For a sum:

`prices.reduce((total, price) => total + price, 0)`

The `0` is the starting value. Without it, an empty array causes an error.

## Sorting
- `sort()` compares values as text, so 10 comes before 9. For numbers, use `sort((a, b) => a - b)`.
- It changes the original array. Copy first: `[...scores].sort((a, b) => a - b)`.

## Chaining
Each of `filter`, `map` and `slice` returns a new array, so you can put them in a row. Read the chain from top to bottom, like a recipe.$k$, $k$<ol id="top"></ol>
<p id="sum"></p>

<script>
    const players = [
        { name: "Ana", score: 72 },
        { name: "Bo", score: 95 },
        { name: "Cy", score: 41 },
        { name: "Di", score: 88 }
    ];

    const best = [...players]
        .sort((a, b) => b.score - a.score)
        .slice(0, 3)
        .map(player => player.name + ": " + player.score);

    for (const text of best) {
        const item = document.createElement("li");
        item.textContent = text;
        document.getElementById("top").append(item);
    }

    const total = players.reduce((sum, player) => sum + player.score, 0);
    const allPassed = players.every(player => player.score >= 50);
    document.getElementById("sum").textContent =
        "Average: " + total / players.length + ". Everyone passed: " + allPassed;
</script>$k$, 10),
    ($k$Promises and Async Code$k$, $k$Some work takes time, like loading data from a server. JavaScript doesn't stop and wait. It carries on and comes back when the answer is ready.

## Timers
- `setTimeout(work, 1000)` runs a function once, after one second.
- `setInterval(work, 1000)` runs it every second, until you call `clearInterval()`.

## Promises
A promise stands for a value that will arrive later. It ends up either fulfilled or rejected.

## async and await
`await` pauses the function until the promise is done. It works inside a function marked `async`. The rest of the page keeps working meanwhile.

## Loading data
`fetch()` asks a server for data:

- `const response = await fetch("/api/courses");`
- `if (!response.ok) throw new Error("Could not load");`
- `const data = await response.json();`

`fetch()` only fails by itself when the network does. For a 404 you have to check `response.ok`.

## When it goes wrong
Put the code in `try { }` and handle the problem in `catch (error) { }`. Always tell the visitor what happened. A page that stays on "Loading..." helps nobody.$k$, $k$<button id="load">Load the score</button>
<p id="status">Nothing loaded yet.</p>

<script>
    // Pretends to be a slow server that fails now and then
    function getScore() {
        return new Promise((resolve, reject) => {
            setTimeout(() => {
                if (Math.random() < 0.3) reject(new Error("The server is busy."));
                else resolve(Math.round(Math.random() * 100));
            }, 1000);
        });
    }

    const button = document.getElementById("load");
    const status = document.getElementById("status");

    button.addEventListener("click", async () => {
        button.disabled = true;
        status.textContent = "Loading...";
        try {
            const score = await getScore();
            status.textContent = "Your score is " + score;
        } catch (error) {
            status.textContent = error.message + " Try again.";
        } finally {
            button.disabled = false;
        }
    });
</script>$k$, 11),
    ($k$Drawing on a Canvas$k$, $k$The `<canvas>` element is an empty drawing area. JavaScript paints on it, which makes it the starting point for 2D games. The garden in Beeline is a canvas.

## Getting started
- `const pen = canvas.getContext("2d");` gives you the drawing tools.
- The point 0, 0 is the top left corner. `x` grows to the right and `y` grows down.
- `pen.fillStyle = "tomato";` picks a colour.
- `pen.fillRect(x, y, width, height)` draws a filled rectangle.
- For a circle: `beginPath()`, then `arc(x, y, radius, 0, Math.PI * 2)`, then `fill()`.

## Making it move
A canvas is like paper. It doesn't remember shapes, so you can't move one. Clear everything and draw it again in the new place.

A game loop does this about 60 times per second:

- Update the positions.
- Clear the canvas.
- Draw everything.
- Call `requestAnimationFrame(loop)` to do it again.

## Bouncing
When the ball reaches an edge, flip its speed: `speedX = -speedX`.

## Try it
Open this example in the playground and change the speed. Then add a second ball.$k$, $k$<canvas id="board" width="320" height="190" style="background:#17141f; border-radius:16px"></canvas>

<script>
    const canvas = document.getElementById("board");
    const pen = canvas.getContext("2d");
    const radius = 16;
    let x = 60, y = 60;
    let speedX = 2.4, speedY = 1.8;

    function loop() {
        // 1. Update
        x += speedX;
        y += speedY;
        if (x < radius || x > canvas.width - radius) speedX = -speedX;
        if (y < radius || y > canvas.height - radius) speedY = -speedY;

        // 2. Clear
        pen.clearRect(0, 0, canvas.width, canvas.height);

        // 3. Draw
        pen.fillStyle = "#8be0bd";
        pen.beginPath();
        pen.arc(x, y, radius, 0, Math.PI * 2);
        pen.fill();

        // 4. Again
        requestAnimationFrame(loop);
    }

    loop();
</script>$k$, 12)
) as v(title, content, code_example, lesson_order)
where c.slug = 'javascript'
  and not exists (select 1 from public.lessons l where l.course_id = c.id and l.title = v.title);


-- ---------------------------------------------------------------------
-- 2. QUIZ QUESTIONS
-- ---------------------------------------------------------------------

-- HTML quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$An image is pure decoration. What should its alt attribute be?$k$, $k$alt="decoration"$k$, $k$Leave the alt attribute out$k$, $k$alt="" (empty)$k$, $k$alt="image"$k$, $k$C$k$, $k$An empty alt tells screen readers to skip the image. Without any alt, some of them read the file name aloud.$k$),
    ($k$Why is <button> better than a clickable <div>?$k$, $k$It loads faster$k$, $k$It can be reached and pressed with the keyboard$k$, $k$It is always blue$k$, $k$A div can't have a click listener$k$, $k$B$k$, $k$A button gets keyboard focus, reacts to Enter and Space, and is announced as a button. A div does none of that by itself.$k$),
    ($k$What connects a <label> to an input somewhere else on the page?$k$, $k$The label's for attribute and the input's id$k$, $k$The same class on both$k$, $k$The input's name attribute$k$, $k$The label's id and the input's for$k$, $k$A$k$, $k$The for attribute holds the id of the input. Clicking the label then focuses that input.$k$),
    ($k$What does loading="lazy" do on an image?$k$, $k$Lowers its quality$k$, $k$Fades it in slowly$k$, $k$Loads it only after a click$k$, $k$Waits to download it until it is close to being visible$k$, $k$D$k$, $k$The browser skips images that are far down the page until the visitor scrolls near them.$k$),
    ($k$How do you open a <dialog> so that the page behind it is blocked?$k$, $k$dialog.show()$k$, $k$dialog.showModal()$k$, $k$dialog.open()$k$, $k$<dialog modal>$k$, $k$B$k$, $k$showModal() blocks the rest of the page and adds a backdrop. show() opens the dialog without blocking anything.$k$),
    ($k$Which input sends nothing for itself when the form is submitted?$k$, $k$An input with type="hidden"$k$, $k$An input with a default value$k$, $k$An empty text input with a name$k$, $k$An input without a name attribute$k$, $k$D$k$, $k$Form data is sent as name and value pairs. Without a name, the input is left out.$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'html'
  and not exists (select 1 from public.exercises e where e.course_id = c.id and e.question = v.question);

-- CSS quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$Which selector wins when all of them set the colour of the same element?$k$, $k$#title$k$, $k$.card .title$k$, $k$h1.title$k$, $k$main h1$k$, $k$A$k$, $k$An id counts for more than any number of classes or element names.$k$),
    ($k$An element has width: 200px, padding: 20px and box-sizing: border-box. How wide is it?$k$, $k$160px$k$, $k$220px$k$, $k$200px$k$, $k$240px$k$, $k$C$k$, $k$With border-box the width already includes padding and border, so the element stays 200px wide.$k$),
    ($k$Where does an element with position: absolute get its position from?$k$, $k$Always from the screen$k$, $k$From the nearest parent with a position other than static$k$, $k$Always from its direct parent$k$, $k$From the element before it$k$, $k$B$k$, $k$The browser looks upwards for a positioned parent. If there is none, it uses the page.$k$),
    ($k$Which two properties are cheapest for the browser to animate?$k$, $k$width and height$k$, $k$top and left$k$, $k$margin and padding$k$, $k$transform and opacity$k$, $k$D$k$, $k$Changing transform or opacity does not force the browser to work out the layout again.$k$),
    ($k$What does grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)) do?$k$, $k$Fits as many columns of at least 200px as there is room for$k$, $k$Always makes 200 columns$k$, $k$Makes every column exactly 200px wide$k$, $k$Makes one column on every screen$k$, $k$A$k$, $k$The number of columns changes with the space, and they share what is left over. No media query is needed.$k$),
    ($k$In a flex container with flex-direction: column, what does justify-content control?$k$, $k$Left and right alignment$k$, $k$The gap between lines of text$k$, $k$Alignment from top to bottom$k$, $k$The order of the items$k$, $k$C$k$, $k$justify-content works along the main axis. In a column, that axis runs from top to bottom.$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'css'
  and not exists (select 1 from public.exercises e where e.course_id = c.id and e.question = v.question);

-- JAVASCRIPT quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$What does [10, 9, 1].sort() return?$k$, $k$[1, 9, 10]$k$, $k$[1, 10, 9]$k$, $k$[10, 9, 1]$k$, $k$An error$k$, $k$B$k$, $k$Without a compare function, sort() compares the values as text, and "10" comes before "9". Use sort((a, b) => a - b) for numbers.$k$),
    ($k$const list = [1, 2]; list.push(3); What happens?$k$, $k$An error, because list is a const$k$, $k$Nothing, the array stays the same$k$, $k$list becomes 3$k$, $k$list is now [1, 2, 3]$k$, $k$D$k$, $k$const stops you from giving the variable a new value. The array it points to can still change.$k$),
    ($k$What does [1, 2, 3].reduce((sum, n) => sum + n, 10) return?$k$, $k$16$k$, $k$6$k$, $k$[11, 12, 13]$k$, $k$10$k$, $k$A$k$, $k$reduce() starts at 10 and adds every number: 10 + 1 + 2 + 3 = 16.$k$),
    ($k$console.log("A"); setTimeout(() => console.log("B"), 0); console.log("C"); What is the order?$k$, $k$A, B, C$k$, $k$B, A, C$k$, $k$A, C, B$k$, $k$It is different every time$k$, $k$C$k$, $k$Even with 0 milliseconds, the timer waits until the running code has finished.$k$),
    ($k$A server answers fetch() with a 404. What happens?$k$, $k$The promise is rejected$k$, $k$The promise is fulfilled and response.ok is false$k$, $k$The browser tries again$k$, $k$fetch() returns null$k$, $k$B$k$, $k$fetch() is only rejected when the network fails. For errors such as 404 you check response.ok yourself.$k$),
    ($k$How do you listen for clicks on list items that are added later?$k$, $k$Reload the page after adding one$k$, $k$It is not possible$k$, $k$Use querySelectorAll("li") once at the start$k$, $k$Put one listener on the list and check event.target$k$, $k$D$k$, $k$Clicks bubble up from the item to the list, so one listener on the list catches them all. This is called event delegation.$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'javascript'
  and not exists (select 1 from public.exercises e where e.course_id = c.id and e.question = v.question);
