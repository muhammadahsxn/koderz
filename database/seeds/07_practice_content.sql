-- =====================================================================
-- 07 - 16 code challenges, 12 Beeline levels and 7 playground templates
-- Run after the migrations (01 to 03). Safe to run again: a row is only
-- added when its id does not exist yet, so changes made on the admin page
-- are kept. (Rows you deleted come back.)
--
-- Never change an id, and never use an old one for something else: saved
-- stars point to them ('challenge-12', 'game-3').
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. CODE CHALLENGES (16)
-- ---------------------------------------------------------------------
-- A test is one JavaScript expression, or several lines that end in "return".
insert into public.challenges
    (id, language, difficulty, title, task, hint, page_html, starter, solution, checks, sort_order)
values
    (1, $k$html$k$, 1, $k$Introduce yourself$k$,
     $k$Make a page with one main heading and a paragraph about you.$k$,
     $k$The main heading is <h1>. Paragraphs use <p>.$k$,
     $k$$k$,
     $k$$k$,
     $k$<h1>Hi, I'm Sara</h1><p>I am learning to build websites.</p>$k$,
     $k$[{"text":"There is exactly one h1 with text in it","test":"document.querySelectorAll(\"h1\").length === 1 && document.querySelector(\"h1\").textContent.trim()"},{"text":"There is a paragraph of at least 20 characters","test":"[...document.querySelectorAll(\"p\")].some(p => p.textContent.trim().length >= 20)"}]$k$::jsonb, 10),
    (2, $k$html$k$, 1, $k$Link it up$k$,
     $k$Link to https://developer.mozilla.org. Open it in a new tab, safely.$k$,
     $k$You need three attributes: href, target="_blank" and rel="noopener".$k$,
     $k$$k$,
     $k$<a>MDN Web Docs</a>$k$,
     $k$<a href="https://developer.mozilla.org" target="_blank" rel="noopener">MDN</a>$k$,
     $k$[{"text":"The link goes to developer.mozilla.org over https","test":"document.querySelector(\"a\")?.href.startsWith(\"https://developer.mozilla.org\")"},{"text":"It opens in a new tab","test":"document.querySelector(\"a\").target === \"_blank\""},{"text":"It uses rel=\"noopener\"","test":"document.querySelector(\"a\").relList.contains(\"noopener\")"}]$k$::jsonb, 20),
    (3, $k$html$k$, 2, $k$A list in a list$k$,
     $k$Build a bulleted list with at least 3 items. Inside one item, put a numbered list with at least 2 steps.$k$,
     $k$The inner <ol> goes inside an <li>, before that li closes.$k$,
     $k$$k$,
     $k$<ul>
    <li>Pack a bag</li>
</ul>$k$,
     $k$<ul><li>a<ol><li>x</li><li>y</li></ol></li><li>b</li><li>c</li></ul>$k$,
     $k$[{"text":"The bulleted list has at least 3 items of its own","test":"[...document.querySelectorAll(\"ul\")].some(ul => ul.querySelectorAll(\":scope > li\").length >= 3)"},{"text":"A numbered list sits inside one of its items","test":"document.querySelector(\"ul > li > ol\")"},{"text":"The numbered list has at least 2 steps","test":"document.querySelectorAll(\"ul > li > ol > li\").length >= 2"}]$k$::jsonb, 30),
    (4, $k$html$k$, 2, $k$Sign-up form$k$,
     $k$Build a form with a required email field, a password of at least 8 characters, and a submit button. Every field needs a label.$k$,
     $k$Match the label's for with the input's id. Look up the required and minlength attributes.$k$,
     $k$$k$,
     $k$<form>
    
</form>$k$,
     $k$<form><label for="e">Email</label><input id="e" type="email" required><label for="p">Pass</label><input id="p" type="password" minlength="8"><button>Go</button></form>$k$,
     $k$[{"text":"There is a required email field","test":"document.querySelector(\"form input[type=email][required]\")"},{"text":"The password needs at least 8 characters","test":"document.querySelector(\"form input[type=password]\").minLength >= 8"},{"text":"Both fields have a label","test":"[...document.querySelectorAll(\"input[type=email], input[type=password]\")].every(input => input.labels.length && input.labels[0].textContent.trim())"},{"text":"There is a submit button","test":"document.querySelector(\"form button:not([type]), form button[type=submit], form input[type=submit]\")"}]$k$::jsonb, 40),
    (5, $k$html$k$, 3, $k$Page skeleton$k$,
     $k$Lay out a blog page using only semantic elements: a header with navigation, a main area with an article, and a footer.$k$,
     $k$Put <nav> inside <header>. The article needs its own <h2>.$k$,
     $k$$k$,
     $k$<!-- No divs needed -->
$k$,
     $k$<header><nav><a href="#a">a</a><a href="#b">b</a><a href="#c">c</a></nav></header><main><article><h2>T</h2><p>x</p></article></main><footer>f</footer>$k$,
     $k$[{"text":"The header has a nav with at least 3 links","test":"document.querySelectorAll(\"header nav a[href]\").length >= 3"},{"text":"There is exactly one main element","test":"document.querySelectorAll(\"main\").length === 1"},{"text":"The main area has an article with an h2 and a paragraph","test":"document.querySelector(\"main article h2\") && document.querySelector(\"main article p\")"},{"text":"The footer comes after main","test":"document.querySelector(\"main ~ footer\")"},{"text":"You used no divs","test":"!document.querySelector(\"div\")"}]$k$::jsonb, 50),
    (6, $k$css$k$, 1, $k$Paint the button$k$,
     $k$Give the button a background colour, rounded corners of at least 8px, and at least 10px of space on every side of the text.$k$,
     $k$You need background, border-radius and padding.$k$,
     $k$<button class="btn">Save</button>$k$,
     $k$.btn {
    
}$k$,
     $k$.btn { background: #bdf0da; border-radius: 10px; padding: 12px 20px; }$k$,
     $k$[{"text":"The background colour has changed","test":"![\"rgb(239, 239, 239)\", \"rgba(0, 0, 0, 0)\", \"rgb(240, 240, 240)\"].includes(getComputedStyle(document.querySelector(\".btn\")).backgroundColor)"},{"text":"The corners are rounded by 8px or more","test":"parseFloat(getComputedStyle(document.querySelector(\".btn\")).borderTopLeftRadius) >= 8"},{"text":"There is at least 10px of padding on every side","test":"[\"Top\", \"Right\", \"Bottom\", \"Left\"].every(side => parseFloat(getComputedStyle(document.querySelector(\".btn\"))[`padding${side}`]) >= 10)"}]$k$::jsonb, 60),
    (7, $k$css$k$, 2, $k$Dead centre$k$,
     $k$Put the box exactly in the middle of the stage, both ways.$k$,
     $k$Make .stage a flex container, then use justify-content and align-items.$k$,
     $k$<style>.stage { height: 220px; background: #f4ebe7; } .box { width: 80px; height: 80px; background: #b4abfb; border-radius: 16px; }</style>
<div class="stage"><div class="box"></div></div>$k$,
     $k$.stage {
    
}$k$,
     $k$.stage { display: flex; justify-content: center; align-items: center; }$k$,
     $k$[{"text":"The box is centred left to right","test":"const s = document.querySelector(\".stage\").getBoundingClientRect(), b = document.querySelector(\".box\").getBoundingClientRect(); return Math.abs(s.left + s.width / 2 - b.left - b.width / 2) < 2;"},{"text":"The box is centred top to bottom","test":"const s = document.querySelector(\".stage\").getBoundingClientRect(), b = document.querySelector(\".box\").getBoundingClientRect(); return Math.abs(s.top + s.height / 2 - b.top - b.height / 2) < 2;"},{"text":"The box is still 80px wide","test":"document.querySelector(\".box\").offsetWidth === 80"}]$k$::jsonb, 70),
    (8, $k$css$k$, 2, $k$Three equal cards$k$,
     $k$Put the three cards side by side with equal widths and a gap of at least 16px.$k$,
     $k$Grid is the short way: grid-template-columns: repeat(3, 1fr).$k$,
     $k$<style>.card { background: #fcdeb8; border-radius: 12px; padding: 12px; }</style>
<div class="row"><div class="card">One</div><div class="card">Two, with more text</div><div class="card">Three</div></div>$k$,
     $k$.row {
    
}$k$,
     $k$.row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; }$k$,
     $k$[{"text":"All three cards are on the same line","test":"new Set([...document.querySelectorAll(\".card\")].map(c => Math.round(c.getBoundingClientRect().top))).size === 1"},{"text":"They are equally wide","test":"const w = [...document.querySelectorAll(\".card\")].map(c => c.getBoundingClientRect().width); return Math.max(...w) - Math.min(...w) < 2;"},{"text":"The gap is at least 16px","test":"const c = [...document.querySelectorAll(\".card\")].map(x => x.getBoundingClientRect()); return c[1].left - c[0].right >= 15.5 && c[2].left - c[1].right >= 15.5;"}]$k$::jsonb, 80),
    (9, $k$css$k$, 3, $k$Lift on hover$k$,
     $k$When the pointer is over the card, move it up smoothly. Use transform, and a transition on the card.$k$,
     $k$Put transition on .card itself, and transform: translateY(-8px) in .card:hover.$k$,
     $k$<style>.card { margin: 40px; padding: 30px; border-radius: 16px; background: #bdf0da; }</style>
<div class="card">Hover over me</div>$k$,
     $k$.card {
    
}
$k$,
     $k$.card { transition: transform 0.3s; }
.card:hover { transform: translateY(-8px); }$k$,
     $k$[{"text":"The card has a transition longer than 0s","test":"getComputedStyle(document.querySelector(\".card\")).transitionDuration.split(\",\").some(time => parseFloat(time) > 0)"},{"text":"There is a .card:hover rule","test":"[...document.styleSheets].some(sheet => [...sheet.cssRules].some(rule => rule.selectorText?.includes(\".card:hover\")))"},{"text":"The hover rule moves the card with transform","test":"[...document.styleSheets].some(sheet => [...sheet.cssRules].some(rule => rule.selectorText?.includes(\".card:hover\") && /translate|matrix/.test(rule.style.transform)))"}]$k$::jsonb, 90),
    (10, $k$css$k$, 3, $k$Small screen first$k$,
     $k$Show the gallery as one column. On screens at least 600px wide, switch to three columns with a media query.$k$,
     $k$Write the one-column grid first. Then add @media (min-width: 600px) { ... } with three columns.$k$,
     $k$<style>.gallery div { background: #f5c8c9; border-radius: 12px; padding: 20px; margin: 4px; }</style>
<div class="gallery"><div>1</div><div>2</div><div>3</div></div>$k$,
     $k$.gallery {
    display: grid;
}
$k$,
     $k$.gallery { display: grid; }
@media (min-width: 600px) { .gallery { grid-template-columns: repeat(3, 1fr); } }$k$,
     $k$[{"text":"The gallery is a grid","test":"getComputedStyle(document.querySelector(\".gallery\")).display === \"grid\""},{"text":"There is a media query for min-width: 600px","test":"[...document.styleSheets].some(sheet => [...sheet.cssRules].some(rule => rule.media && /min-width:\\s*600px|width\\s*>=\\s*600px/.test(rule.media.mediaText)))"},{"text":"Inside it, the gallery gets three columns","test":"const rules = [...document.styleSheets].flatMap(sheet => [...sheet.cssRules]).filter(rule => rule.media).flatMap(rule => [...rule.cssRules]);\nconst columns = rules.find(rule => rule.selectorText === \".gallery\")?.style.gridTemplateColumns || \"\";\nreturn /repeat\\(3,/.test(columns) || columns.trim().split(/\\s+/).length === 3;"}]$k$::jsonb, 100),
    (11, $k$js$k$, 1, $k$Double it$k$,
     $k$Write a function called double that takes a number and returns it times two.$k$,
     $k$Use return. console.log only prints the value, it does not give it back.$k$,
     $k$$k$,
     $k$function double(number) {
    
}
$k$,
     $k$function double(n) { return n * 2; }$k$,
     $k$[{"text":"double(4) returns 8","test":"double(4) === 8"},{"text":"double(-3) returns -6","test":"double(-3) === -6"},{"text":"double(0) returns 0","test":"double(0) === 0"}]$k$::jsonb, 110),
    (12, $k$js$k$, 2, $k$Count the vowels$k$,
     $k$Write countVowels(text). It returns how many vowels (a, e, i, o, u) are in the text. Capital letters count too.$k$,
     $k$Turn the text into lower case, loop over its letters and check "aeiou".includes(letter).$k$,
     $k$$k$,
     $k$function countVowels(text) {
    
}
$k$,
     $k$function countVowels(text) {
    let count = 0;
    for (const letter of text.toLowerCase()) {
        if ("aeiou".includes(letter)) count++;
    }
    return count;
}
$k$,
     $k$[{"text":"countVowels(\"koderz\") returns 2","test":"countVowels(\"koderz\") === 2"},{"text":"countVowels(\"AEIOU\") returns 5","test":"countVowels(\"AEIOU\") === 5"},{"text":"countVowels(\"\") returns 0","test":"countVowels(\"\") === 0"}]$k$::jsonb, 120),
    (13, $k$js$k$, 2, $k$Click counter$k$,
     $k$Make the button add 1 to the number each time it is clicked.$k$,
     $k$Keep the count in a variable outside the click handler, then write it to #count with textContent.$k$,
     $k$<p>Clicks: <strong id="count">0</strong></p>
<button id="add">Add one</button>$k$,
     $k$const button = document.getElementById("add");
$k$,
     $k$const button = document.getElementById("add");
let count = 0;

button.addEventListener("click", () => {
    count++;
    document.getElementById("count").textContent = count;
});
$k$,
     $k$[{"text":"It starts at 0","test":"document.getElementById(\"count\").textContent.trim() === \"0\""},{"text":"One click shows 1","test":"document.getElementById(\"add\").click(); return document.getElementById(\"count\").textContent.trim() === \"1\";"},{"text":"Three clicks show 3","test":"document.getElementById(\"add\").click(); document.getElementById(\"add\").click(); return document.getElementById(\"count\").textContent.trim() === \"3\";"}]$k$::jsonb, 130),
    (14, $k$js$k$, 2, $k$Shopping total$k$,
     $k$Write total(items). Each item looks like { name: "Pen", price: 2, quantity: 3 }. Return the cost of everything.$k$,
     $k$Start a sum at 0 and add price * quantity for each item.$k$,
     $k$$k$,
     $k$function total(items) {
    
}
$k$,
     $k$function total(items) {
    let sum = 0;
    for (const item of items) sum += item.price * item.quantity;
    return sum;
}
$k$,
     $k$[{"text":"Two items add up correctly","test":"total([{ name: \"Pen\", price: 2, quantity: 3 }, { name: \"Book\", price: 10, quantity: 1 }]) === 16"},{"text":"An empty basket costs 0","test":"total([]) === 0"},{"text":"A quantity of 0 adds nothing","test":"total([{ name: \"Pen\", price: 5, quantity: 0 }, { name: \"Cup\", price: 4, quantity: 2 }]) === 8"}]$k$::jsonb, 140),
    (15, $k$js$k$, 3, $k$Top scores$k$,
     $k$Write topNames(players, count). Return the names of the best players, highest score first. Don't change the original array.$k$,
     $k$Copy the array with [...players], then chain sort, slice and map.$k$,
     $k$$k$,
     $k$// players: [{ name: "Ana", score: 40 }, ...]
function topNames(players, count) {
    
}
$k$,
     $k$function topNames(players, count) {
    return [...players]
        .sort((a, b) => b.score - a.score)
        .slice(0, count)
        .map(player => player.name);
}
$k$,
     $k$[{"text":"It returns the best two, in order","test":"JSON.stringify(topNames([{ name: \"Ana\", score: 40 }, { name: \"Bo\", score: 90 }, { name: \"Cy\", score: 65 }], 2)) === '[\"Bo\",\"Cy\"]'"},{"text":"Asking for more than there are is fine","test":"topNames([{ name: \"Ana\", score: 1 }], 5).length === 1"},{"text":"The original array stays the same","test":"const list = [{ name: \"Ana\", score: 1 }, { name: \"Bo\", score: 2 }]; topNames(list, 1); return list.length === 2 && list[0].name === \"Ana\";"}]$k$::jsonb, 150),
    (16, $k$js$k$, 3, $k$Live search$k$,
     $k$While someone types, hide the list items that don't contain the text. Ignore capital letters. An empty box shows everything.$k$,
     $k$Listen for the input event. For each li, set li.hidden to true or false.$k$,
     $k$<input id="search" placeholder="Search fruit">
<ul id="list"><li>Apple</li><li>Banana</li><li>Grape</li><li>Pineapple</li></ul>$k$,
     $k$const search = document.getElementById("search");
const items = document.querySelectorAll("#list li");
$k$,
     $k$const search = document.getElementById("search");
const items = document.querySelectorAll("#list li");

search.addEventListener("input", () => {
    const text = search.value.toLowerCase();
    for (const li of items) li.hidden = !li.textContent.toLowerCase().includes(text);
});
$k$,
     $k$[{"text":"Typing \"apple\" leaves Apple and Pineapple","test":"search.value = \"apple\"; search.dispatchEvent(new Event(\"input\", { bubbles: true })); return [...document.querySelectorAll(\"#list li\")].filter(li => getComputedStyle(li).display !== \"none\").map(li => li.textContent).join() === \"Apple,Pineapple\";"},{"text":"Typing \"BAN\" leaves only Banana","test":"search.value = \"BAN\"; search.dispatchEvent(new Event(\"input\", { bubbles: true })); return [...document.querySelectorAll(\"#list li\")].filter(li => getComputedStyle(li).display !== \"none\").map(li => li.textContent).join() === \"Banana\";"},{"text":"Clearing the box shows all four","test":"search.value = \"\"; search.dispatchEvent(new Event(\"input\", { bubbles: true })); return [...document.querySelectorAll(\"#list li\")].filter(li => getComputedStyle(li).display !== \"none\").length === 4;"}]$k$::jsonb, 160)
on conflict (id) do nothing;


-- ---------------------------------------------------------------------
-- 2. BEELINE GAME LEVELS (12)
-- ---------------------------------------------------------------------
-- Garden: . grass, # hedge, ~ pond, 1-9 a flower that needs that many pollinate() calls.
insert into public.game_levels
    (id, title, teaches, goal, starter, solution, start_x, start_y, direction, par, maps, sort_order)
values
    (1, $k$First flight$k$, $k$Calling functions$k$,
     $k$Fly to the flower and pollinate it. forward(3) moves three tiles.$k$,
     $k$forward(1);
$k$,
     $k$forward(3);
pollinate();
$k$,
     0, 1, 1, 2, $k$[["..~...","...1..","....~~"]]$k$::jsonb, 10),
    (2, $k$Corner flower$k$, $k$Order of steps$k$,
     $k$left() and right() turn the bee on the spot. Reach the flower at the top.$k$,
     $k$forward(4);
$k$,
     $k$forward(4);
left();
forward(2);
pollinate();
$k$,
     0, 2, 1, 4, $k$[["~~..1",".~...","....."]]$k$::jsonb, 20),
    (3, $k$Mind the hedge$k$, $k$Planning a route$k$,
     $k$The bee can't fly through hedges. Go around them.$k$,
     $k$forward(1);
left();
$k$,
     $k$forward(1);
left();
forward(1);
right();
forward(4);
right();
forward(1);
pollinate();
$k$,
     0, 1, 1, 8, $k$[["......","..##.1","..##.."]]$k$::jsonb, 30),
    (4, $k$Thirsty flower$k$, $k$for loops$k$,
     $k$The number is how many times the flower needs pollinate(). Use a loop to repeat it.$k$,
     $k$forward(3);

for (let i = 0; i < 2; i++) {
    pollinate();
}
$k$,
     $k$forward(3);

for (let i = 0; i < 6; i++) {
    pollinate();
}
$k$,
     0, 1, 1, 3, $k$[[".....~","...6..","~~...."]]$k$::jsonb, 40),
    (5, $k$Flower row$k$, $k$Loops with several steps$k$,
     $k$Seven flowers in a row. Put both steps inside one loop.$k$,
     $k$for (let i = 0; i < 7; i++) {
    
}
$k$,
     $k$for (let i = 0; i < 7; i++) {
    forward();
    pollinate();
}
$k$,
     0, 1, 1, 3, $k$[["~.......",".1111111","......~~"]]$k$::jsonb, 50),
    (6, $k$Staircase$k$, $k$Finding a pattern$k$,
     $k$Every step of the stairs is the same. Write it once and repeat it.$k$,
     $k$// What does the bee do for one step?
$k$,
     $k$for (let i = 0; i < 4; i++) {
    forward();
    left();
    forward();
    pollinate();
    right();
}
$k$,
     0, 4, 1, 6, $k$[["#...1","#..1.","#.1.#",".1.##","...##"]]$k$::jsonb, 60),
    (7, $k$Four corners$k$, $k$A loop inside a loop$k$,
     $k$Four corners, three pollinations each. One loop can sit inside another.$k$,
     $k$for (let side = 0; side < 4; side++) {
    forward(3);
    
}
$k$,
     $k$for (let side = 0; side < 4; side++) {
    forward(3);
    for (let i = 0; i < 3; i++) pollinate();
    left();
}
$k$,
     0, 3, 1, 5, $k$[["3..3",".~~.",".~~.","3..3"]]$k$::jsonb, 70),
    (8, $k$How far?$k$, $k$while loops$k$,
     $k$Three gardens, one program. blocked() is true when a hedge or the edge is ahead.$k$,
     $k$while (!blocked()) {
    
}
$k$,
     $k$while (!blocked()) {
    forward();
}
pollinate();
$k$,
     0, 1, 1, 3, $k$[["......","....1#","~....."],["......","..1#..","....~~"],["..~...",".1#...","......"]]$k$::jsonb, 80),
    (9, $k$Wild flowers$k$, $k$if statements$k$,
     $k$Flowers grow in different places each time. onFlower() tells you if the bee is above one.$k$,
     $k$while (!blocked()) {
    forward();
    if (onFlower()) {
        
    }
}
$k$,
     $k$while (!blocked()) {
    forward();
    if (onFlower()) {
        pollinate();
    }
}
$k$,
     0, 1, 1, 4, $k$[["..~.....","..1.11.1","........"],["........",".1..1..1","~~......"],["......~.","..11.1..","........"]]$k$::jsonb, 90),
    (10, $k$Hungry flowers$k$, $k$Using a returned value$k$,
     $k$petals() returns how many more times the flower below needs pollinate(). It is 0 on grass.$k$,
     $k$while (!blocked()) {
    forward();
    
}
$k$,
     $k$while (!blocked()) {
    forward();
    while (petals() > 0) pollinate();
}
$k$,
     0, 1, 1, 4, $k$[[".......","..3.1.2","~~....."],["....~..",".2.4..1","......."]]$k$::jsonb, 100),
    (11, $k$Into the maze$k$, $k$if and else together$k$,
     $k$Turn right whenever the way is blocked. flowersLeft() counts the flowers that still need you.$k$,
     $k$while (flowersLeft() > 0) {
    if (blocked()) {
        
    } else {
        
    }
    
}
$k$,
     $k$while (flowersLeft() > 0) {
    if (blocked()) {
        right();
    } else {
        forward();
    }
    if (onFlower()) pollinate();
}
$k$,
     0, 0, 1, 7, $k$[["...1...","######.","....1#.",".#####1","..1...."],["..1..","####.","..1#.",".###1","....."]]$k$::jsonb, 110),
    (12, $k$The whole garden$k$, $k$Writing your own functions$k$,
     $k$Visit every row. Write a function for flying along one row, then use it again and again.$k$,
     $k$function step() {
    forward();
    if (onFlower()) pollinate();
}

function flyRow() {
    while (!blocked()) step();
}

flyRow();
$k$,
     $k$function step() {
    forward();
    if (onFlower()) pollinate();
}

function flyRow() {
    while (!blocked()) step();
}

for (let i = 0; i < 2; i++) {
    flyRow();
    right();
    step();
    right();
    flyRow();
    left();
    step();
    left();
}
flyRow();
$k$,
     0, 0, 1, 11, $k$[["..1..1","1...1.",".1~...","...1.1","1....1"],[".1...1","..1...","1..~1.","1.....","..1.1."]]$k$::jsonb, 120)
on conflict (id) do nothing;


-- ---------------------------------------------------------------------
-- 3. PLAYGROUND TEMPLATES (7)
-- ---------------------------------------------------------------------
-- The first one is what new visitors see, and what the Reset button opens.
insert into public.playground_templates
    (id, name, about, tone, html, css, js, sort_order)
values
    (1, $k$Hello, Koderz!$k$, $k$The first page: a heading, a button and a click counter.$k$, $k$javascript$k$,
     $k$<h1>Hello, Koderz!</h1>
<p>Edit the code and press <strong>Run</strong>.</p>
<button id="greetBtn">Click me</button>
<p id="message"></p>$k$,
     $k$body {
    font-family: Arial, sans-serif;
    padding: 24px;
    color: #14121a;
}

h1 { color: #6a55e0; }

button {
    padding: 10px 18px;
    border: none;
    border-radius: 999px;
    background: #bdf0da;
    color: #14121a;
    cursor: pointer;
}$k$,
     $k$const button = document.getElementById("greetBtn");
let clicks = 0;

button.addEventListener("click", () => {
    clicks++;
    document.getElementById("message").textContent =
        "You clicked " + clicks + " time(s)!";
    console.log("Button clicked", clicks);
});$k$, 10),
    (2, $k$Star catcher$k$, $k$A 2D canvas game. Move with the arrow keys, A and D, or your pointer.$k$, $k$css$k$,
     $k$<p>Score: <b id="score">0</b> &nbsp; Lives: <b id="lives">3</b></p>
<canvas id="game" width="420" height="320"></canvas>$k$,
     $k$body {
    font-family: Arial, sans-serif;
    text-align: center;
    color: white;
    background: #17141f;
}

canvas {
    max-width: 100%;
    border-radius: 16px;
    background: linear-gradient(#2b2350, #6a4f9e);
    touch-action: none;
}$k$,
     $k$// Change these numbers and press Run!
const BASKET_WIDTH = 80;
const STAR_SPEED = 2;
const SPEED_UP = 0.15;

const canvas = document.getElementById("game");
const pen = canvas.getContext("2d");
const keys = {};

let basketX = 170;
let score = 0;
let lives = 3;
let star = newStar();

function newStar() {
    return { x: 20 + Math.random() * 380, y: -10, speed: STAR_SPEED + score * SPEED_UP };
}

addEventListener("keydown", event => { keys[event.key.toLowerCase()] = true; });
addEventListener("keyup", event => { keys[event.key.toLowerCase()] = false; });
canvas.addEventListener("pointermove", event => {
    const box = canvas.getBoundingClientRect();
    basketX = (event.clientX - box.left) * (canvas.width / box.width) - BASKET_WIDTH / 2;
});

function update() {
    if (keys.arrowleft || keys.a) basketX -= 6;
    if (keys.arrowright || keys.d) basketX += 6;
    basketX = Math.max(0, Math.min(canvas.width - BASKET_WIDTH, basketX));

    star.y += star.speed;
    const caught = star.y > 285 && star.x > basketX && star.x < basketX + BASKET_WIDTH;

    if (caught) {
        score++;
        star = newStar();
    } else if (star.y > canvas.height) {
        lives--;
        star = newStar();
    }
    document.getElementById("score").textContent = score;
    document.getElementById("lives").textContent = lives;
}

function draw() {
    pen.clearRect(0, 0, canvas.width, canvas.height);

    pen.fillStyle = "#ffd76a";
    pen.beginPath();
    for (let i = 0; i < 10; i++) {
        const size = i % 2 ? 6 : 14;
        const angle = (i / 10) * Math.PI * 2 - Math.PI / 2;
        pen.lineTo(star.x + Math.cos(angle) * size, star.y + Math.sin(angle) * size);
    }
    pen.fill();

    pen.fillStyle = "#bdf0da";
    pen.beginPath();
    pen.roundRect(basketX, 292, BASKET_WIDTH, 18, 9);
    pen.fill();
}

function loop() {
    update();
    draw();
    if (lives > 0) {
        requestAnimationFrame(loop);
    } else {
        pen.fillStyle = "white";
        pen.font = "bold 28px Arial";
        pen.textAlign = "center";
        pen.fillText("Game over! Score: " + score, 210, 160);
        console.log("Final score:", score);
    }
}

loop();$k$, 20),
    (3, $k$Confetti button$k$, $k$Click for a burst of confetti, made from plain elements and a CSS animation.$k$, $k$html$k$,
     $k$<button id="party">Celebrate</button>$k$,
     $k$body {
    display: grid;
    place-items: center;
    height: 90vh;
    overflow: hidden;
}

button {
    padding: 16px 32px;
    border: none;
    border-radius: 999px;
    background: #14121a;
    color: white;
    font-size: 20px;
    cursor: pointer;
}

.piece {
    position: fixed;
    width: 10px;
    height: 16px;
    border-radius: 3px;
    animation: fly 1.4s ease-out forwards;
}

@keyframes fly {
    to {
        transform: translate(var(--x), var(--y)) rotate(720deg);
        opacity: 0;
    }
}$k$,
     $k$const PIECES = 60;
const COLORS = ["#f0a0ab", "#b4abfb", "#f7bd7c", "#8be0bd"];

document.getElementById("party").addEventListener("click", event => {
    for (let i = 0; i < PIECES; i++) {
        const piece = document.createElement("span");
        piece.className = "piece";
        piece.style.left = event.clientX + "px";
        piece.style.top = event.clientY + "px";
        piece.style.background = COLORS[i % COLORS.length];
        piece.style.setProperty("--x", Math.random() * 500 - 250 + "px");
        piece.style.setProperty("--y", Math.random() * 500 - 300 + "px");
        piece.addEventListener("animationend", () => piece.remove());
        document.body.append(piece);
    }
});$k$, 30),
    (4, $k$Drawing board$k$, $k$Paint on a canvas with your mouse or finger.$k$, $k$other$k$,
     $k$<div class="tools">
    <input type="color" id="color" value="#8371f0" aria-label="Color">
    <input type="range" id="size" min="2" max="40" value="10" aria-label="Brush size">
    <button id="clear">Clear</button>
</div>
<canvas id="board" width="600" height="380"></canvas>$k$,
     $k$body { font-family: Arial, sans-serif; }

.tools {
    display: flex;
    gap: 12px;
    align-items: center;
    margin-bottom: 12px;
}

canvas {
    max-width: 100%;
    border: 2px solid #e8dbd5;
    border-radius: 16px;
    cursor: crosshair;
    touch-action: none;
}$k$,
     $k$const board = document.getElementById("board");
const pen = board.getContext("2d");
let drawing = false;

function position(event) {
    const box = board.getBoundingClientRect();
    const scale = board.width / box.width;
    return [(event.clientX - box.left) * scale, (event.clientY - box.top) * scale];
}

board.addEventListener("pointerdown", event => {
    drawing = true;
    pen.beginPath();
    pen.moveTo(...position(event));
});

board.addEventListener("pointermove", event => {
    if (!drawing) return;
    pen.strokeStyle = document.getElementById("color").value;
    pen.lineWidth = document.getElementById("size").value;
    pen.lineCap = "round";
    pen.lineJoin = "round";
    pen.lineTo(...position(event));
    pen.stroke();
});

addEventListener("pointerup", () => { drawing = false; });

document.getElementById("clear").addEventListener("click", () => {
    pen.clearRect(0, 0, board.width, board.height);
});$k$, 40),
    (5, $k$To-do list$k$, $k$Add, tick off and delete tasks with the DOM.$k$, $k$javascript$k$,
     $k$<h1>My tasks</h1>
<form id="form">
    <input id="task" placeholder="What needs doing?" aria-label="New task" required>
    <button>Add</button>
</form>
<ul id="list"></ul>$k$,
     $k$body {
    max-width: 420px;
    margin: 30px auto;
    font-family: Arial, sans-serif;
}

form { display: flex; gap: 8px; }
input { flex: 1; padding: 12px; border: 1px solid #ccc; border-radius: 10px; }
button { padding: 12px 18px; border: none; border-radius: 10px; background: #fcdeb8; cursor: pointer; }
ul { padding: 0; list-style: none; }

li {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 10px 0;
}

li.done span { text-decoration: line-through; opacity: 0.5; }
li span { cursor: pointer; }$k$,
     $k$const form = document.getElementById("form");
const input = document.getElementById("task");
const list = document.getElementById("list");

form.addEventListener("submit", event => {
    event.preventDefault();

    const item = document.createElement("li");
    const text = document.createElement("span");
    const remove = document.createElement("button");

    text.textContent = input.value;
    text.addEventListener("click", () => item.classList.toggle("done"));
    remove.textContent = "Delete";
    remove.addEventListener("click", () => item.remove());

    item.append(text, remove);
    list.append(item);
    input.value = "";
});$k$, 50),
    (6, $k$Profile card$k$, $k$Pure HTML and CSS, with a hover effect.$k$, $k$html$k$,
     $k$<article class="card">
    <div class="photo">K</div>
    <h1>Your Name</h1>
    <p>Learning to build for the web.</p>
    <a href="#">Say hello</a>
</article>$k$,
     $k$body {
    display: grid;
    place-items: center;
    min-height: 90vh;
    background: #c1f0db;
    font-family: Arial, sans-serif;
}

.card {
    width: 260px;
    padding: 28px;
    border-radius: 24px;
    background: white;
    text-align: center;
    transition: transform 0.3s;
}

.card:hover { transform: translateY(-8px) rotate(-1deg); }

.photo {
    display: grid;
    place-items: center;
    width: 90px;
    height: 90px;
    margin: 0 auto 16px;
    border-radius: 50%;
    background: #d6d1fe;
    font-size: 36px;
}

h1 { font-size: 22px; }

a {
    display: inline-block;
    margin-top: 8px;
    padding: 10px 22px;
    border-radius: 999px;
    background: #14121a;
    color: white;
    text-decoration: none;
}$k$,
     $k$$k$, 60),
    (7, $k$Digital clock$k$, $k$Shows the time and changes colour every second.$k$, $k$css$k$,
     $k$<h1 id="clock"></h1>
<p id="date"></p>$k$,
     $k$body {
    display: grid;
    place-content: center;
    height: 90vh;
    margin: 0;
    text-align: center;
    font-family: Arial, sans-serif;
    transition: background 1s;
}

h1 { margin: 0; font-size: 18vw; }$k$,
     $k$function tick() {
    const now = new Date();
    document.getElementById("clock").textContent = now.toLocaleTimeString();
    document.getElementById("date").textContent = now.toDateString();
    document.body.style.background = "hsl(" + now.getSeconds() * 6 + ", 80%, 85%)";
}

tick();
setInterval(tick, 1000);$k$, 70)
on conflict (id) do nothing;


-- New rows from the admin page continue after the highest id ever used.
select setval(pg_get_serial_sequence('public.challenges', 'id'),
              greatest(16, (select max(id) from public.challenges), (select last_value from public.challenges_id_seq)));
select setval(pg_get_serial_sequence('public.game_levels', 'id'),
              greatest(12, (select max(id) from public.game_levels), (select last_value from public.game_levels_id_seq)));
select setval(pg_get_serial_sequence('public.playground_templates', 'id'),
              greatest(7, (select max(id) from public.playground_templates), (select last_value from public.playground_templates_id_seq)));

-- What you should see now: 16 challenges, 12 game levels, 7 templates (or more, if you added some).
select 'challenges' as content, count(*) as rows from public.challenges
union all select 'game levels', count(*) from public.game_levels
union all select 'playground templates', count(*) from public.playground_templates;
