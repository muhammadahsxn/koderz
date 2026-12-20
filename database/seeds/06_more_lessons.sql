-- =====================================================================
-- 06 - 83 more lessons and 48 quiz questions, from beginner to advanced
-- Run after 05. Safe to run again: a lesson or question is only added when
-- the course does not have one with the same title. Nothing is deleted, and
-- student progress is kept.
--
-- lesson_order also sets the level shown on the course page:
--   1-99 Beginner, 100-199 Intermediate, 200 and up Advanced
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. MOVE SOME EXISTING LESSONS TO THE LEVEL WHERE THEY FIT
--    (only when they still have their first, low order number)
-- ---------------------------------------------------------------------
update public.lessons l
set lesson_order = v.new_order
from public.courses c
cross join (values
    ('html', 'Accessible Pages', 110),
    ('html', 'Details and Dialogs', 111),
    ('css', 'Transitions and Animations', 110),
    ('css', 'CSS Variables', 111),
    ('css', 'Position and Layers', 112),
    ('javascript', 'Array Methods', 110),
    ('javascript', 'Promises and Async Code', 210),
    ('javascript', 'Drawing on a Canvas', 220)
) as v(slug, title, new_order)
where c.slug = v.slug
  and l.course_id = c.id
  and l.title = v.title
  and l.lesson_order < 100;


-- ---------------------------------------------------------------------
-- 2. NEW LESSONS
-- ---------------------------------------------------------------------

-- HTML lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Text Formatting and Quotes$k$, $k$Some words need more weight than others. HTML has elements that say why a piece of text is special.

## Importance and stress
- `<strong>` marks text that is important, such as a warning.
- `<em>` marks a word you would stress when speaking.
- `<mark>` highlights text that matters right now, like a search result.
- `<small>` is for side comments and legal text.

`<b>` and `<i>` only change the look. Use them when there is no special meaning, and use CSS for most styling.

## Quotes and code
- `<blockquote>` holds a longer quote, and `<q>` a short one inside a sentence.
- `<cite>` names the work you are quoting.
- `<code>` shows computer code, and `<pre>` keeps every space and line break.

## Small details
- `<sub>` and `<sup>` put text below or above the line.
- `<del>` and `<ins>` show what was removed and added.
- `<abbr title="HyperText Markup Language">` explains a short form.
- `<time datetime="2026-12-19">` gives a date in a form that computers can read.$k$, $k$<p><strong>Warning:</strong> save your work <em>before</em> you close the tab.</p>
<p>Water is H<sub>2</sub>O and 3<sup>2</sup> is 9.</p>
<p>Price: <del>$20</del> <ins>$15</ins></p>
<p>Learn <abbr title="HyperText Markup Language">HTML</abbr> by <time datetime="2026-12-31">the end of December</time>.</p>

<blockquote>
    <p>Practice a little every day.</p>
</blockquote>

<pre><code>let x = 1;
let y = 2;</code></pre>$k$, 20),
    ($k$Entities and Comments$k$, $k$Some characters have a job in HTML. A `<` starts a tag, so the browser gets confused when you want to show one as text.

## Entities
An entity is a code that starts with `&` and ends with `;`.

- `&lt;` shows a less-than sign.
- `&gt;` shows a greater-than sign.
- `&amp;` shows an ampersand.
- `&quot;` shows a double quote, useful inside an attribute.
- `&copy;` shows the copyright sign.
- `&nbsp;` is a space where the line may not break.

Other characters, such as é, € or emoji, can be typed directly as long as the page has `<meta charset="UTF-8">`.

## Spaces
The browser turns many spaces and line breaks into a single space. Don't add rows of `&nbsp;` to push things around. That is a job for CSS.

## Comments
Anything between `<!--` and `-->` is hidden from the page. Use it for notes to yourself.

Visitors can still read comments in the page source, so never put a password in one.$k$, $k$<!-- This note is not shown on the page -->
<p>Write a paragraph with &lt;p&gt; and &lt;/p&gt;.</p>
<p>Salt &amp; pepper &copy; 2026</p>

<p>These     extra     spaces     disappear.</p>
<p>These&nbsp;&nbsp;&nbsp;&nbsp;stay.</p>$k$, 21),
    ($k$Attributes, Ids and Classes$k$, $k$Attributes give an element extra information. They go in the opening tag as a name and a value.

## Global attributes
These work on every element:

- `id` is a unique name. Use each id only once on a page.
- `class` puts an element in a group. Many elements can share one, and one element can have several, separated by spaces.
- `title` shows a small tip on hover. Touch screens don't show it, so don't hide anything important there.
- `lang` gives the language of the text.
- `hidden` hides the element completely.

## Attributes without a value
Some attributes are simply on or off, like `disabled`, `checked`, `required` and `hidden`. Being there means on. Even `disabled="false"` still disables the element.

## Id or class?
- Use a class for styling.
- Use an id for links to a part of the page, for labels, and for a single element you need in JavaScript.

Choose names that describe the purpose, such as `price`, rather than the look, such as `red-text`.$k$, $k$<style>
    .note { padding: 10px; border-radius: 8px; background: #efe9ff; }
    .big { font-size: 24px; }
</style>

<p class="note">One class.</p>
<p class="note big">Two classes: note and big.</p>
<p id="intro" lang="fr" title="It means hello">Bonjour</p>
<p hidden>You can't see me.</p>

<button>Works</button>
<button disabled>Disabled</button>$k$, 22),
    ($k$Links in Depth$k$, $k$The `href` of a link can point to more than another website.

## Paths
- `https://example.com/page` is an absolute address. It works from anywhere.
- `about.html` is a file in the same folder.
- `images/cat.jpg` goes into a folder.
- `../index.html` goes up one folder.
- `/index.html` starts at the root of the site.

## Other destinations
- `#contact` jumps to the element with `id="contact"` on this page.
- `mailto:hello@example.com` starts an email.
- `tel:+15550100` starts a call on a phone.
- The `download` attribute saves the file instead of opening it.

## New tabs
`target="_blank"` opens a new tab. Add `rel="noopener"` so that the new page can't control yours. Modern browsers already do this, but older ones don't. Use new tabs rarely, because people expect the Back button to work.

## Good link text
"Read the Flexbox lesson" is clear on its own. "Click here" isn't, and screen reader users often jump from link to link without hearing the text in between.$k$, $k$<nav>
    <a href="#breakfast">Breakfast</a> |
    <a href="#dinner">Dinner</a>
</nav>

<h2 id="breakfast">Breakfast</h2>
<p>Served from 7 to 10.</p>
<p style="height: 180px">Scroll down or use the links above.</p>

<h2 id="dinner">Dinner</h2>
<p>Served from 18 to 21.</p>
<p>
    <a href="mailto:hello@example.com">Send an email</a> or
    <a href="tel:+15550100">call the kitchen</a>.
</p>$k$, 23),
    ($k$Block and Inline Elements$k$, $k$Why do two paragraphs sit below each other while two links sit side by side? Every element has a default way of taking up space.

## Block elements
They start on a new line and use the full width. Examples are `<p>`, `<h1>`, `<ul>`, `<div>` and `<section>`.

## Inline elements
They flow along with the text and are only as wide as their content. Examples are `<a>`, `<strong>`, `<em>` and `<span>`.

## Generic containers
`<div>` and `<span>` have no meaning of their own. A `<div>` groups blocks, and a `<span>` wraps a few words so that you can style them. Look for a better element first, such as `<nav>` or `<button>`.

## Nesting rules
- Close tags in the opposite order to how you opened them.
- A `<p>` can't contain another block. The browser closes it early when it meets a `<div>`, `<ul>` or heading.
- A link can contain blocks, but never another link or a button.

CSS can change how an element is displayed, but it doesn't change these rules.$k$, $k$<style>
    div, p { background: #dff5ea; padding: 6px; }
    span, strong { background: #ffd9a8; }
</style>

<div>A block uses the full width.</div>
<div>So the next one starts on a new line.</div>

<p>
    Inline elements like <span>this span</span> and
    <strong>this strong</strong> stay in the line.
</p>$k$, 24),
    ($k$Responsive Images$k$, $k$A photo for a large screen can be several megabytes. A phone doesn't need all of it. HTML lets the browser choose the right file.

## Same picture, different sizes
List the files in `srcset` with their real width, and say in `sizes` how wide the image will be shown.

- `srcset="cat-400.jpg 400w, cat-800.jpg 800w"` lists two files.
- `sizes="(max-width: 600px) 100vw, 400px"` means full width on small screens and 400px on the rest.
- `src` stays as the fallback.

The browser also looks at how sharp the screen is, so you don't choose the file yourself.

## Different pictures
Use `<picture>` when you want to decide:

- `<source media="(max-width: 600px)">` shows another crop on small screens.
- `<source type="image/avif">` offers a newer, smaller format to browsers that know it.
- The `<img>` at the end is required. It holds the `alt` text and is the fallback.

## Formats
- JPEG or AVIF for photos.
- PNG for screenshots or images with transparency.
- SVG for logos and icons, because it stays sharp at any size.
- WebP works for almost everything and is smaller than JPEG and PNG.

In the example, make the output narrower in the playground to see the other picture.$k$, $k$<style> img { max-width: 100%; height: auto; } </style>

<picture>
    <!-- Wide screens get a wide picture -->
    <source media="(min-width: 500px)"
            srcset="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='480' height='140'%3E%3Crect width='480' height='140' fill='%23b4abfb'/%3E%3Ctext x='150' y='80' font-size='28'%3EWide picture%3C/text%3E%3C/svg%3E">
    <!-- All others get the square one -->
    <img alt="A colored box that names its own shape" width="200" height="200"
         src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='200' height='200'%3E%3Crect width='200' height='200' fill='%238be0bd'/%3E%3Ctext x='40' y='108' font-size='24'%3ESquare one%3C/text%3E%3C/svg%3E">
</picture>$k$, 100),
    ($k$Input Types in Depth$k$, $k$One `<input>` element can become a date picker, a slider or a color chooser. The right type also brings up the right keyboard on a phone.

## Text types
- `email` and `url` check the format and show a keyboard with the characters you need.
- `tel` shows a number pad. It doesn't check anything, because phone numbers differ per country.
- `password` hides the letters.
- `search` adds a button to clear the text in many browsers.

## Pickers
- `number` takes `min`, `max` and `step`. Use it for amounts, not for things like card numbers or postal codes.
- `range` is a slider for when the exact value matters less.
- `date`, `time` and `color` open a picker.
- `file` lets people choose a file. `accept="image/*"` suggests images only.

## Helpful attributes
- `autocomplete="email"` lets the browser fill in what it knows.
- `inputmode="numeric"` shows the number pad for a normal text input.
- `placeholder` is an example, not a label. It disappears as soon as someone types.

The value of an input is always text in JavaScript, even for `type="number"`.$k$, $k$<style> label { display: block; margin: 10px 0; } </style>

<label>Email <input type="email" autocomplete="email" placeholder="you@example.com"></label>
<label>Tickets <input type="number" min="1" max="8" value="2"></label>
<label>Date <input type="date" min="2026-01-01"></label>
<label>Favorite color <input type="color" value="#b4abfb"></label>
<label>
    Volume <input type="range" id="volume" min="0" max="100" value="40">
    <output id="level">40</output>
</label>

<script>
    const volume = document.getElementById("volume");
    volume.addEventListener("input", () => {
        document.getElementById("level").textContent = volume.value;
    });
</script>$k$, 101),
    ($k$Form Validation$k$, $k$Checking input early saves people from errors later. The browser can do a lot of it without JavaScript.

## Rules in HTML
- `required` means the field can't be empty.
- `minlength` and `maxlength` limit the length of text.
- `min` and `max` limit numbers and dates.
- `pattern="[0-9]{5}"` needs an exact format, here five digits. Explain the format in the label or in `title`.
- `type="email"` and `type="url"` check the format.

The form isn't sent while a field is invalid. The browser shows a message next to the first problem.

## Style the state
`:user-invalid` matches a field only after the visitor has used it. `:invalid` matches at once, so an empty form would start out red.

## Your own rules
In JavaScript, `input.setCustomValidity("Passwords do not match.")` marks a field as invalid with your message. Set it to an empty text when the problem is fixed, or the form stays blocked.

## Never trust the browser
Anyone can remove these rules with the developer tools. The server must check everything again. Validation in the page is there for comfort, not for safety.$k$, $k$<style>
    label { display: block; margin: 10px 0; }
    input:user-invalid { outline: 2px solid #d6336c; }
</style>

<form id="signup">
    <label>Username (3 to 12 letters)
        <input name="username" required pattern="[A-Za-z]{3,12}" title="3 to 12 letters">
    </label>
    <label>Age <input name="age" type="number" min="13" max="120" required></label>
    <button type="button" id="check">Check the form</button>
</form>
<p id="result" role="status"></p>

<script>
    document.getElementById("check").addEventListener("click", () => {
        // Shows the browser's messages and returns true or false
        const ok = document.getElementById("signup").reportValidity();
        document.getElementById("result").textContent = ok ? "Everything is fine!" : "Please fix the form.";
    });
</script>$k$, 102),
    ($k$Grouping Form Controls$k$, $k$Long forms are easier when related fields sit together.

## Fieldset and legend
`<fieldset>` draws a group and `<legend>` gives it a title. Use it for radio buttons in particular. Without it, a screen reader reads "Small" without saying what is small. Adding `disabled` to the fieldset disables everything inside.

## Radio buttons and checkboxes
- Radio buttons with the same `name` form one group, and only one can be chosen.
- Checkboxes are independent of each other.
- Give each one a `value`, or the form sends the word "on".
- `checked` selects one at the start.

## Dropdowns
- `<select>` with `<option>` saves space when there are many choices.
- `<optgroup label="Asia">` groups options under a title.
- An empty first option together with `required` forces a real choice.

For fewer than about five choices, radio buttons are usually better, because all of them are visible.

## More text
`<textarea rows="4">` holds several lines. Its start text goes between the tags, not in a `value` attribute.$k$, $k$<style> fieldset { margin-bottom: 12px; border: 1px solid #ccc; border-radius: 8px; } </style>

<form>
    <fieldset>
        <legend>Size</legend>
        <label><input type="radio" name="size" value="s"> Small</label>
        <label><input type="radio" name="size" value="m" checked> Medium</label>
        <label><input type="radio" name="size" value="l"> Large</label>
    </fieldset>

    <fieldset>
        <legend>Extras</legend>
        <label><input type="checkbox" name="extra" value="cheese"> Cheese</label>
        <label><input type="checkbox" name="extra" value="olives"> Olives</label>
    </fieldset>

    <label>City
        <select name="city" required>
            <option value="">Choose one</option>
            <optgroup label="Asia"><option>Lahore</option><option>Tokyo</option></optgroup>
            <optgroup label="Europe"><option>Paris</option><option>Rome</option></optgroup>
        </select>
    </label>
</form>$k$, 103),
    ($k$Advanced Tables$k$, $k$A table is for data that has both rows and columns. These parts make a larger table easy to read for everyone.

## Structure
- `<caption>` is the title of the table and comes first inside it.
- `<thead>`, `<tbody>` and `<tfoot>` group the rows. When printed, the header can repeat on every page.
- `<colgroup>` with `<col>` styles a whole column.

## Header cells
Use `<th>` for headers and tell which cells they belong to:

- `<th scope="col">` is the header of a column.
- `<th scope="row">` is the header of a row.

A screen reader can then say "Tuesday, Visitors, 98" rather than only "98".

## Joining cells
- `colspan="2"` makes a cell two columns wide.
- `rowspan="2"` makes it two rows high.

Leave out the cells that are covered, or the row becomes too long.

## Small screens
Put a wide table in a `<div style="overflow-x: auto">`. The table then scrolls sideways without moving the rest of the page. Never use a table for the layout of a page.$k$, $k$<style>
    table { border-collapse: collapse; }
    caption { font-weight: bold; padding: 8px; }
    th, td { border: 1px solid #ccc; padding: 8px 12px; text-align: left; }
    thead, tfoot { background: #efe9ff; }
</style>

<div style="overflow-x: auto">
    <table>
        <caption>Visitors this week</caption>
        <thead>
            <tr><th scope="col">Day</th><th scope="col">Visitors</th><th scope="col">Sales</th></tr>
        </thead>
        <tbody>
            <tr><th scope="row">Monday</th><td>120</td><td>14</td></tr>
            <tr><th scope="row">Tuesday</th><td>98</td><td>9</td></tr>
            <tr><th scope="row">Wednesday</th><td colspan="2">Closed</td></tr>
        </tbody>
        <tfoot>
            <tr><th scope="row">Total</th><td>218</td><td>23</td></tr>
        </tfoot>
    </table>
</div>$k$, 104),
    ($k$Embedding with Iframes$k$, $k$An `<iframe>` shows another page inside yours. Maps, videos and payment forms often work this way.

## The basics
- `src` is the address of the page.
- `srcdoc` holds the HTML itself, without a separate file.
- `title` is needed, because a screen reader reads it to explain what is inside.
- `loading="lazy"` waits until the visitor scrolls near it.

## Staying safe
A page in an iframe comes from someone else, so limit what it can do with `sandbox`. An empty `sandbox` blocks almost everything, and you then allow what is needed:

- `allow-scripts` lets it run JavaScript.
- `allow-forms` lets it send forms.
- `allow-same-origin` lets it use its own stored data.

Don't combine `allow-scripts` and `allow-same-origin` for a page from your own site. It could then remove the sandbox.

The playground on Koderz runs your code in a sandboxed iframe. It can do what it likes in there without touching the rest of the site.

## When it stays empty
Many sites refuse to be shown in an iframe. They do this so that nobody can put an invisible button on top of their page.$k$, $k$<h3>My page</h3>

<iframe
    title="A small sandboxed page"
    width="100%" height="120"
    sandbox
    srcdoc="<h4>I am another page</h4><p>My scripts are blocked.</p><script>document.body.innerHTML = 'The script ran';</script>">
</iframe>

<p>The page above can't run its script, because its sandbox is empty.</p>$k$, 105),
    ($k$Metadata and the Head$k$, $k$Visitors don't see the `<head>`, but browsers, search engines and social apps all read it.

## What every page needs
- `<meta charset="UTF-8">` comes first, so that all characters show correctly.
- `<meta name="viewport" content="width=device-width, initial-scale=1">` makes the page fit on a phone.
- `<title>` is the text in the tab and in search results. Make it different for every page.
- `<meta name="description">` is a short summary that search engines may show.

## Links to files
- `<link rel="stylesheet" href="style.css">` loads CSS.
- `<link rel="icon" href="favicon.svg">` sets the tab icon.
- `<link rel="canonical" href="...">` names the main address when a page has several.

## Sharing
When someone posts your link, apps read the Open Graph tags to build a preview:

- `<meta property="og:title" content="...">`
- `<meta property="og:description" content="...">`
- `<meta property="og:image" content="...">` with a full address.

## Colors
`<meta name="theme-color" content="#bff0da">` colors the browser bar on some phones.$k$, $k$<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Bean There | Coffee in Lahore</title>
    <meta name="description" content="Fresh coffee and cake, open every day from 8 to 20.">
    <meta property="og:title" content="Bean There">
    <meta property="og:description" content="Fresh coffee and cake in Lahore.">
</head>
<body>
    <h1>Bean There</h1>
    <p id="info"></p>

    <script>
        // Read the metadata back
        const description = document.querySelector('meta[name="description"]').content;
        document.getElementById("info").textContent = `${document.title}: ${description}`;
    </script>
</body>
</html>$k$, 106),
    ($k$Drawing with SVG$k$, $k$SVG draws shapes with tags. It stays sharp at any size, and you can style it with CSS and change it with JavaScript.

## The drawing area
`<svg viewBox="0 0 200 100">` sets up a grid of 200 by 100. The top left is 0, 0. The `viewBox` is the inner grid, while `width` is the size on the page. The drawing scales to fit.

## Shapes
- `<rect x y width height rx>` is a rectangle, and `rx` rounds the corners.
- `<circle cx cy r>` is a circle around a center point.
- `<line x1 y1 x2 y2>` is a line.
- `<polygon points="...">` joins points into a closed shape.
- `<text x y>` writes text.
- `<path d="...">` draws anything. `M` moves, `L` draws a line, `Q` draws a curve and `Z` closes the shape.

## Style
- `fill` is the inside color and `stroke` the outline.
- `fill="currentColor"` uses the text color around it, which is perfect for icons.
- `<g>` groups shapes so that you can move or color them together.

## Accessible pictures
Add `role="img"` and an `aria-label` when the picture has meaning. Add `aria-hidden="true"` when it is decoration.$k$, $k$<style>
    .sun { transition: r 0.3s; }
    svg:hover .sun { r: 24px; }
</style>

<svg viewBox="0 0 200 120" width="320" role="img" aria-label="A house under the sun">
    <rect width="200" height="120" fill="#d7f0ff"/>
    <rect y="95" width="200" height="25" fill="#8be0bd"/>
    <circle class="sun" cx="165" cy="30" r="16" fill="#ffc857"/>

    <g stroke="#333" stroke-width="2">
        <rect x="50" y="55" width="60" height="42" fill="#f7c9cc"/>
        <polygon points="42,55 80,25 118,55" fill="#d6604d"/>
        <rect x="72" y="72" width="16" height="25" fill="#8a5a44"/>
    </g>

    <path d="M 120 30 q 5 -6 10 0 q 5 -6 10 0" fill="none" stroke="#333" stroke-width="2"/>
</svg>
<p>Move your mouse over the picture.</p>$k$, 200),
    ($k$Data Attributes$k$, $k$Sometimes an element needs to carry information that HTML has no attribute for, like a price or a product number. Names that start with `data-` are yours to use.

## In HTML
`<button data-id="42" data-product-name="Lamp">` stores two values. They don't change how the element looks.

## In JavaScript
Every element has a `dataset` object:

- `button.dataset.id` is `"42"`.
- `button.dataset.productName` is `"Lamp"`. Dashes become capital letters.
- `button.dataset.count = 3` writes the attribute.

Values are always text, so use `Number(button.dataset.id)` for calculations.

## In CSS
- `[data-state="open"]` selects elements with that value.
- `content: attr(data-label)` shows the value before or after an element.

This keeps the state in one place. JavaScript sets `data-state`, and CSS decides what it looks like.

## Not for secrets
Anyone can read and change these values in the browser. A price in `data-price` is fine for display, but the server must look up the real one.$k$, $k$<style>
    li { cursor: pointer; padding: 6px; }
    li[data-state="picked"] { background: #dff5ea; font-weight: bold; }
</style>

<ul id="menu">
    <li data-price="4">Tea</li>
    <li data-price="5">Coffee</li>
    <li data-price="7">Cake</li>
</ul>
<p>Total: $<span id="total">0</span></p>

<script>
    const items = document.querySelectorAll("#menu li");

    items.forEach(item => item.addEventListener("click", () => {
        item.dataset.state = item.dataset.state === "picked" ? "" : "picked";

        let total = 0;
        items.forEach(i => {
            if (i.dataset.state === "picked") total += Number(i.dataset.price);
        });
        document.getElementById("total").textContent = total;
    }));
</script>$k$, 201),
    ($k$The Template Element$k$, $k$Many pages repeat the same block with different data, like cards or comments. `<template>` holds that block once, ready to be copied.

## How it works
The browser reads the content of a `<template>` but doesn't show it. Images inside aren't loaded and scripts don't run until you put a copy on the page.

- Find it: `const template = document.getElementById("card");`
- Copy it: `const copy = template.content.cloneNode(true);`
- Fill it: `copy.querySelector("h3").textContent = item.name;`
- Add it: `list.append(copy);`

The `true` in `cloneNode(true)` copies everything inside as well.

## Why not build a string?
Joining HTML strings with `innerHTML` is risky when the data comes from users, because a name could contain a `<script>` or an `onerror`. With a template you set `textContent`, and the text stays text.

## Good habits
- Use classes inside a template, not ids. Every copy would get the same id.
- Keep the template next to the list that it fills.$k$, $k$<style>
    .card { border: 1px solid #ddd; border-radius: 10px; padding: 12px; margin: 8px 0; }
    .card h3 { margin: 0 0 4px; }
</style>

<div id="list"></div>

<template id="cardTemplate">
    <article class="card">
        <h3 class="name"></h3>
        <p class="job"></p>
    </article>
</template>

<script>
    const people = [
        { name: "Sana", job: "Designer" },
        { name: "Omar", job: "Developer" },
        { name: "<b>Not bold</b>", job: "Shows that text stays text" }
    ];
    const template = document.getElementById("cardTemplate");

    for (const person of people) {
        const copy = template.content.cloneNode(true);
        copy.querySelector(".name").textContent = person.name;
        copy.querySelector(".job").textContent = person.job;
        document.getElementById("list").append(copy);
    }
</script>$k$, 202),
    ($k$Custom Elements$k$, $k$You can teach the browser a new tag. This is part of a set of features called Web Components, and it needs no library.

## Define one
Write a class that extends `HTMLElement` and register it:

- `customElements.define("user-badge", UserBadge);`
- The name must contain a dash, so that it never clashes with a future HTML element.
- `connectedCallback()` runs when the element is put on the page.
- Read attributes with `this.getAttribute("name")`.

## Shadow DOM
`this.attachShadow({ mode: "open" })` gives the element its own private part of the page. Styles inside don't leak out, and styles outside don't reach in.

`<slot>` marks the place where the content between the tags appears.

## Reacting to changes
List the names in `static observedAttributes = ["count"]`. The browser then calls `attributeChangedCallback()` whenever one of them changes.

## When to use them
They are a good fit for small parts that you need in many places, such as a rating or a badge. For something that appears only once, normal HTML is simpler.$k$, $k$<user-badge role-name="Teacher">Sana</user-badge>
<user-badge role-name="Student">Omar</user-badge>

<script>
    class UserBadge extends HTMLElement {
        connectedCallback() {
            const shadow = this.attachShadow({ mode: "open" });
            shadow.innerHTML = `
                <style>
                    p { display: inline-block; padding: 8px 14px; border-radius: 99px; background: #efe9ff; }
                    small { color: #555; }
                </style>
                <p><slot></slot> <small></small></p>`;
            shadow.querySelector("small").textContent = this.getAttribute("role-name");
        }
    }

    customElements.define("user-badge", UserBadge);
</script>

<p>This paragraph is not a badge. The style stays inside the element.</p>$k$, 203),
    ($k$Popovers$k$, $k$Menus, tips and small messages float above the page and close when you click somewhere else. The `popover` attribute does this without any JavaScript.

## Open and close
- Put `popover` and an `id` on the element that should float.
- Put `popovertarget="that-id"` on a button.

The button now opens and closes it. Escape or a click outside closes it too, and it always sits on top of everything else.

## Two kinds
- `popover` or `popover="auto"` closes when you click outside, and only one is open at a time.
- `popover="manual"` stays open until you close it. Use it for messages.

In JavaScript there are `showPopover()`, `hidePopover()` and `togglePopover()`.

## Style
- `:popover-open` matches while it is visible.
- `::backdrop` is the layer behind it.

## Popover or dialog?
Use a popover for small extras that people may ignore. Use `<dialog>` with `showModal()` when they must answer before going on.$k$, $k$<style>
    [popover] { border: 0; border-radius: 12px; padding: 16px; box-shadow: 0 10px 30px rgb(0 0 0 / 0.2); }
    [popover]::backdrop { background: rgb(0 0 0 / 0.15); }
</style>

<button popovertarget="menu">Open menu</button>

<div id="menu" popover>
    <p>Click outside or press Escape to close me.</p>
    <button popovertarget="menu" popovertargetaction="hide">Close</button>
</div>

<button id="save">Save</button>
<div id="message" popover="manual">Saved!</div>

<script>
    const message = document.getElementById("message");
    document.getElementById("save").addEventListener("click", () => {
        message.showPopover();
        setTimeout(() => message.hidePopover(), 1500);
    });
</script>$k$, 204),
    ($k$Search Engines and Structured Data$k$, $k$Search engines read your HTML to understand what a page is about. Clear HTML helps them and your visitors at the same time.

## The basics of SEO
- Give each page its own `<title>` and one clear `<h1>`.
- Use headings in order and write link text that describes the target.
- Add `alt` text to images with meaning.
- Make the page fast and easy to use on a phone.
- Write for people. Repeating a word fifty times doesn't help.

## Structured data
You can describe the content in a form made for computers, called JSON-LD. It goes in a `<script type="application/ld+json">` and uses the names from schema.org.

- `"@type"` says what it is, such as `Recipe`, `Event` or `Article`.
- The other names depend on the type.

Search engines may use it to show extra details, like the cooking time of a recipe. Only describe what is really on the page.

## Steering search engines
- `<meta name="robots" content="noindex">` asks them to leave a page out.
- A `robots.txt` file says which parts they should not visit.
- A `sitemap.xml` file lists your pages.

These are requests, not locks. Private pages need a login.$k$, $k$<article>
    <h1>Quick Lentil Soup</h1>
    <p>Ready in <time datetime="PT30M">30 minutes</time>, for 4 people.</p>
</article>

<script type="application/ld+json">
{
    "@context": "https://schema.org",
    "@type": "Recipe",
    "name": "Quick Lentil Soup",
    "totalTime": "PT30M",
    "recipeYield": "4 servings"
}
</script>

<p>What a search engine reads:</p>
<pre id="data"></pre>

<script>
    const json = document.querySelector('script[type="application/ld+json"]').textContent;
    document.getElementById("data").textContent = JSON.stringify(JSON.parse(json), null, 2);
</script>$k$, 205),
    ($k$Faster Page Loading$k$, $k$Visitors leave slow pages. The order in which a page loads its files makes a big difference.

## Scripts
A normal `<script src>` stops the browser from reading the rest of the page until the file has loaded and run.

- `defer` loads it in the background and runs it when the HTML is ready, in order. This is the best choice for most scripts.
- `async` runs it as soon as it arrives, in any order. It suits scripts that need nothing else, like statistics.
- `type="module"` behaves like `defer`.

## Images
- Set `width` and `height`, so that the page doesn't jump when they load.
- Use `loading="lazy"` further down the page, but not for the large image at the top.
- `fetchpriority="high"` asks for an important image first.

## Getting a head start
- `<link rel="preconnect" href="...">` opens a connection to another site early.
- `<link rel="preload" href="font.woff2" as="font" type="font/woff2" crossorigin>` loads a file the page is sure to need.

Use these for one or two files. When everything is important, nothing is.

## Measure it
Open the developer tools and look at the Network tab, or run Lighthouse. Test with a slow connection, because yours may be faster than most.$k$, $k$<!-- In a real page, these lines go in the head:
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<script src="app.js" defer></script>
-->

<h3>When did things happen?</h3>
<ol id="log"></ol>

<script>
    const log = text => {
        const li = document.createElement("li");
        li.textContent = `${Math.round(performance.now())} ms: ${text}`;
        document.getElementById("log").append(li);
    };

    log("this script runs while the page is still being read");
    document.addEventListener("DOMContentLoaded", () => log("all of the HTML is ready"));
    window.addEventListener("load", () => log("images and styles are ready too"));
</script>

<p>The page goes on after the script.</p>$k$, 206),
    ($k$Project: A Complete Page$k$, $k$Time to combine what you know. A good page starts with a plan, not with tags.

## Plan first
- What is the page for, and who reads it?
- Which parts does it have? Name each one.
- Which HTML element fits each part?

## A checklist
- `lang`, `charset`, `viewport`, a `<title>` and a description.
- One `<h1>`, with the other headings in order.
- `<header>`, `<nav>`, `<main>` and `<footer>` for the main areas.
- A link that skips the menu, for people who use the keyboard.
- Labels on every field, and `alt` text on every image with meaning.

## Check your work
- Turn the CSS off. The page should still make sense from top to bottom.
- Use only the keyboard.
- Paste your code into the validator at validator.w3.org. It finds tags that you forgot to close.

## Your turn
Open the example in the playground and change it into a page about something you like. Add a table, a `<details>` element and one more section.$k$, $k$<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>City Garden Club</title>
    <meta name="description" content="We grow vegetables together every Saturday.">
    <style>
        body { font-family: system-ui, sans-serif; max-width: 600px; margin: auto; padding: 16px; line-height: 1.6; }
        .skip:not(:focus) { position: absolute; left: -999px; }
    </style>
</head>
<body>
    <a class="skip" href="#main">Skip to content</a>

    <header>
        <h1>City Garden Club</h1>
        <nav aria-label="Main"><a href="#when">When</a> | <a href="#join">Join</a></nav>
    </header>

    <main id="main">
        <section id="when">
            <h2>When we meet</h2>
            <p>Every Saturday at <time datetime="09:00">9:00</time>.</p>
        </section>

        <section id="join">
            <h2>Join us</h2>
            <form>
                <label for="mail">Email</label>
                <input id="mail" type="email" name="email" autocomplete="email" required>
                <button type="button">Sign up</button>
            </form>
        </section>
    </main>

    <footer><small>&copy; 2026 City Garden Club</small></footer>
</body>
</html>$k$, 207)
) as v(title, content, code_example, lesson_order)
where c.slug = 'html'
  and not exists (select 1 from public.lessons l where l.course_id = c.id and l.title = v.title);

-- CSS lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Units and Sizes$k$, $k$CSS has many ways to say how big something is. Choosing the right unit makes a page that adapts by itself.

## Fixed
`px` is the basic unit. It suits small things like borders and shadows.

## Based on text
- `rem` is the font size of the whole page, usually 16px. `1.5rem` is then 24px.
- `em` is the font size of the element itself. Padding in `em` grows along with the text.
- `ch` is the width of a zero. `max-width: 65ch` gives lines that are easy to read.

Use `rem` for font sizes. People who choose larger text in their browser then get larger text on your page too.

## Based on space
- `%` is a part of the parent element.
- `vw` and `vh` are one percent of the width and height of the window.
- `dvh` takes the moving address bar of a phone into account, so `100dvh` really fills the screen.

## Limits
`min-width`, `max-width`, `min-height` and `max-height` keep a size within bounds. `width: 100%; max-width: 600px;` is a classic: full width on a phone, never wider than 600px.$k$, $k$<style>
    .box { background: #d7d0ff; padding: 10px; margin-bottom: 8px; }
    .px { width: 200px; }
    .percent { width: 50%; }
    .limit { width: 100%; max-width: 300px; }
    .text { max-width: 30ch; }
    .em { font-size: 24px; padding: 1em; }
</style>

<div class="box px">200px</div>
<div class="box percent">50% of the parent</div>
<div class="box limit">100%, but never more than 300px</div>
<div class="box text">About thirty characters fit on each line of this box.</div>
<div class="box em">1em of padding is 24px here</div>$k$, 20),
    ($k$Borders, Corners and Shadows$k$, $k$These three turn a plain box into a card, a button or a badge.

## Borders
`border: 2px solid #333;` sets the width, style and color at once. Other styles are `dashed`, `dotted` and `double`. You can also set one side, for example `border-left`.

An `outline` looks similar but takes up no space. Browsers use it to show which element has keyboard focus, so never remove it without putting something else in its place.

## Rounded corners
- `border-radius: 12px` rounds all four corners.
- `border-radius: 50%` turns a square into a circle.
- `border-radius: 999px` gives a pill shape.

## Shadows
`box-shadow: 0 4px 12px rgb(0 0 0 / 0.15);` takes four values: how far right, how far down, the blur and the color.

- A fourth length makes the shadow larger or smaller.
- `inset` puts it on the inside.
- Separate several shadows with commas.

Soft, light shadows look natural. A black shadow without any blur looks like a sticker, which can be fun as well.

`text-shadow` works the same way for letters.$k$, $k$<style>
    .row { display: flex; flex-wrap: wrap; gap: 16px; }
    .row div { width: 110px; height: 90px; display: grid; place-items: center; background: #fff; }
    .card { border-radius: 16px; box-shadow: 0 6px 18px rgb(0 0 0 / 0.15); }
    .sticker { border: 2px solid #222; box-shadow: 5px 5px 0 #222; }
    .row .circle { width: 90px; border-radius: 50%; border: 3px dashed #7a5cff; }
    .inset { border-radius: 12px; box-shadow: inset 0 3px 8px rgb(0 0 0 / 0.25); }
</style>

<div class="row">
    <div class="card">Card</div>
    <div class="sticker">Sticker</div>
    <div class="circle">Circle</div>
    <div class="inset">Inset</div>
</div>$k$, 21),
    ($k$Display and Visibility$k$, $k$The `display` property decides how an element takes part in the layout.

## The main values
- `block` starts on a new line and fills the width.
- `inline` flows with the text. Width, height, and top and bottom margin have no effect on it.
- `inline-block` flows with the text but accepts a width and height.
- `flex` and `grid` arrange the children.
- `none` removes the element from the page.

## Three ways to hide something
- `display: none` hides it and closes the gap. Screen readers skip it.
- `visibility: hidden` hides it but keeps its space. Screen readers skip it too.
- `opacity: 0` makes it see-through. It can still be clicked and read aloud.

## Too much content
`overflow` says what happens when the content doesn't fit:

- `visible` lets it stick out, which is the default.
- `hidden` cuts it off.
- `auto` adds a scroll bar only when one is needed.

To end one long line with three dots you need three rules together: `overflow: hidden`, `white-space: nowrap` and `text-overflow: ellipsis`.$k$, $k$<style>
    .tag { background: #ffd9a8; width: 120px; padding: 6px; }
    .inline-block { display: inline-block; }
    .gone { display: none; }
    .invisible { visibility: hidden; }
    .dots { width: 200px; overflow: hidden; white-space: nowrap; text-overflow: ellipsis; }
</style>

<p><span class="tag">inline ignores the width</span></p>
<p><span class="tag inline-block">inline-block</span> <span class="tag inline-block">uses it</span></p>

<p>
    <span class="tag inline-block">A</span>
    <span class="tag inline-block gone">B</span>
    <span class="tag inline-block invisible">C</span>
    <span class="tag inline-block">D</span>
</p>
<p>B is gone. C left its space behind.</p>

<p class="dots">This sentence is far too long for such a small box.</p>$k$, 22),
    ($k$Styling Links and Buttons$k$, $k$Links and buttons are what people click, so they need to look clickable and react to the mouse and keyboard.

## The states of a link
- `:link` is not visited yet and `:visited` is visited before.
- `:hover` means the mouse is over it.
- `:focus-visible` means it was reached with the keyboard.
- `:active` means it is being pressed.

Write them in this order, because later rules win.

## A good button
- Give it enough padding. About 44px high is easy to press with a thumb.
- `cursor: pointer` shows the hand.
- `font: inherit` is needed because buttons don't take over the font of the page.
- Keep a clear `:focus-visible` style.
- Make `:disabled` look different, for example with less opacity.

## Links in text
Underlined links are easy to recognize, also for people who can't see the color well. You can adjust the line with `text-decoration-color`, `text-decoration-thickness` and `text-underline-offset`.

## Same look, right element
You can give a link and a button the same class. Choose the element by what it does: a link goes somewhere, a button does something.$k$, $k$<style>
    a { color: #5b3fd6; text-underline-offset: 4px; }
    a:hover { text-decoration-thickness: 3px; }

    .btn {
        display: inline-block; padding: 12px 22px; border: 0; border-radius: 999px;
        background: #17131f; color: #fff; font: inherit; text-decoration: none; cursor: pointer;
    }
    .btn:hover { background: #3a3350; }
    .btn:focus-visible { outline: 3px solid #7a5cff; outline-offset: 3px; }
    .btn:active { transform: scale(0.97); }
    .btn:disabled { opacity: 0.4; cursor: not-allowed; }
</style>

<p>Read <a href="#more">more about buttons</a>, or press Tab to see the focus style.</p>
<button class="btn">Save</button>
<button class="btn" disabled>Can't save</button>
<a class="btn" href="#more">Looks the same</a>$k$, 23),
    ($k$Styling Lists and Tables$k$, $k$Browsers give lists and tables a plain look. A few rules make them much nicer to read.

## Lists
- `list-style: none` removes the bullets. Also set `padding: 0` to remove the space they used.
- `list-style-type` changes them, for example to `square` or `upper-roman`.
- `li::marker` styles only the bullet or number.

Menus are usually lists without bullets, laid out with Flexbox.

## Tables
- `border-collapse: collapse` joins the borders of neighboring cells into one line.
- Padding on `th` and `td` gives the text some air.
- `text-align: right` lines up numbers, so that they are easy to compare.
- `font-variant-numeric: tabular-nums` makes all digits equally wide.

## Every other row
`tr:nth-child(even)` selects rows 2, 4, 6 and so on. Light stripes help the eye to follow a long row, and a `:hover` color does the same for the mouse.

Less is more here. Thin lines between rows are often enough, without any vertical lines.$k$, $k$<style>
    ul { list-style-type: square; }
    li::marker { color: #e8590c; }

    .menu { list-style: none; padding: 0; display: flex; gap: 20px; }

    table { border-collapse: collapse; width: 100%; }
    th, td { padding: 10px 12px; text-align: left; border-bottom: 1px solid #ddd; }
    td:last-child, th:last-child { text-align: right; font-variant-numeric: tabular-nums; }
    tbody tr:nth-child(even) { background: #f6f3ff; }
    tbody tr:hover { background: #ffe9cf; }
</style>

<ul class="menu"><li>Home</li><li>Shop</li><li>Contact</li></ul>
<ul><li>Milk</li><li>Bread</li></ul>

<table>
    <thead><tr><th>Item</th><th>Price</th></tr></thead>
    <tbody>
        <tr><td>Notebook</td><td>4.50</td></tr>
        <tr><td>Pen</td><td>1.20</td></tr>
        <tr><td>Backpack</td><td>38.00</td></tr>
    </tbody>
</table>$k$, 24),
    ($k$Pseudo-classes$k$, $k$A pseudo-class selects an element because of its state or its position. It starts with one colon.

## Position among the children
- `:first-child` and `:last-child`.
- `:nth-child(3)` is the third one.
- `:nth-child(odd)` and `:nth-child(even)` are every other one.
- `:nth-child(3n)` is every third one: 3, 6, 9.
- `:nth-child(-n + 3)` is the first three.
- `:only-child` has no brothers or sisters.

`:nth-of-type()` counts only elements of the same kind, so a heading in between doesn't change the count.

## State
- `:checked`, `:disabled` and `:required` for form fields.
- `:focus-within` matches a parent while something inside has focus.
- `:empty` matches an element without any content.
- `:target` matches the element that the address points to with `#`.

## Leaving something out
`:not(.active)` selects everything that doesn't have the class. A useful example is `li:not(:last-child)`, which adds a line after every item except the last one.$k$, $k$<style>
    ol { list-style: none; padding: 0; display: flex; flex-wrap: wrap; gap: 8px; }
    li { width: 40px; height: 40px; display: grid; place-items: center; background: #eee; border-radius: 8px; }
    li:nth-child(3n) { background: #bff0da; }
    li:first-child { background: #ffd9a8; }
    li:not(:nth-child(-n + 9)) { opacity: 0.4; }

    label { display: block; padding: 10px; border-radius: 8px; }
    label:focus-within { background: #efe9ff; }
    input:checked + span { text-decoration: line-through; }
</style>

<ol>
    <li>1</li><li>2</li><li>3</li><li>4</li><li>5</li><li>6</li>
    <li>7</li><li>8</li><li>9</li><li>10</li><li>11</li><li>12</li>
</ol>

<label><input type="checkbox"> <span>Learn pseudo-classes</span></label>
<label><input type="checkbox"> <span>Use one in a project</span></label>$k$, 100),
    ($k$Pseudo-elements$k$, $k$A pseudo-element styles a part of an element, or adds something that isn't in the HTML. It starts with two colons.

## Adding decoration
`::before` and `::after` put an extra box inside the element, before or after its content.

- They need the `content` property, even when it is empty: `content: "";`
- They are inline at first. Set `display` or `position` to give them a size.
- They don't work on `<img>` and `<input>`, because those have no inside.

Use them only for decoration. Text in `content` can't be selected, and screen readers may skip it.

## Styling a part
- `::first-letter` makes a large first letter, as in a book.
- `::first-line` follows the first line, even when the window changes size.
- `::selection` is the text someone has selected.
- `::placeholder` is the example text in a field.
- `::marker` is the bullet of a list item.

## A classic trick
Put `position: relative` on the element and `position: absolute` on its `::after`. You can then place a line, badge or shape anywhere on it without extra HTML.$k$, $k$<style>
    h2 { position: relative; display: inline-block; }
    h2::after {
        content: ""; position: absolute; left: 0; bottom: -6px;
        width: 100%; height: 4px; border-radius: 4px; background: #7a5cff;
        transform: scaleX(0.3); transform-origin: left; transition: transform 0.3s;
    }
    h2:hover::after { transform: scaleX(1); }

    .story::first-letter { font-size: 3em; float: left; line-height: 0.9; margin-right: 8px; color: #e8590c; }
    .external::after { content: " ↗"; }
    ::selection { background: #ffd9a8; }
</style>

<h2>Hover over this title</h2>
<p class="story">Once upon a time there was a paragraph that wanted to look like the first page of a book. One rule was all it needed. Select some of this text as well.</p>
<a class="external" href="#top">A link with an arrow</a>$k$, 101),
    ($k$Cascade, Specificity and Inheritance$k$, $k$Two rules want to set the color of the same title. Which one wins? The browser always decides in the same way.

## How a winner is chosen
- A rule with `!important` beats a normal one.
- Next, the more specific selector wins.
- If they are equal, the last one in the code wins.

## Specificity
Count three numbers for each selector:

- Ids, such as `#title`.
- Classes, attributes and pseudo-classes, such as `.card` or `:hover`.
- Elements and pseudo-elements, such as `h1` or `::before`.

Compare from left to right. `#title` is 1-0-0 and beats `.page .card .title`, which is 0-3-0. A `style` attribute on the element beats both.

## Inheritance
Text properties, like `color`, `font-family` and `line-height`, pass from parent to child. Box properties, like `border`, `margin` and `padding`, don't.

- `inherit` takes the value of the parent.
- `initial` goes back to the standard value of CSS.
- `unset` picks whichever of the two fits the property.

## Keep it simple
Style with single classes and you will rarely have to fight the cascade. If you reach for `!important`, first look for the selector that is too strong.$k$, $k$<style>
    #title { color: purple; }                 /* 1-0-0 wins */
    .page .card .title { color: green; }      /* 0-3-0 */
    h2 { color: red; }                        /* 0-0-1 */

    .text { color: steelblue; }
    .text { color: darkorange; }              /* equal, so the last one wins */

    .box { color: teal; border: 2px solid teal; padding: 10px; }
</style>

<div class="page">
    <div class="card"><h2 class="title" id="title">I am purple</h2></div>
</div>

<p class="text">I am dark orange.</p>

<div class="box">
    <p>I inherit the color, but not the border.</p>
</div>$k$, 102),
    ($k$Flexbox in Depth$k$, $k$You know how to put items in a row. This lesson is about how they share the space.

## Grow, shrink and basis
- `flex-basis` is the size an item starts with.
- `flex-grow` says how much of the free space it takes. Zero means none.
- `flex-shrink` says how much it gives up when space is short.

The short form is `flex: 1 1 200px`: start at 200px, and grow or shrink as needed. `flex: 1` gives all items an equal share.

## Wrapping
`flex-wrap: wrap` moves items to a new line when they don't fit. Together with `flex: 1 1 200px` you get cards that adapt without a media query.

## Pushing items apart
`margin-left: auto` takes all the free space on one side. It is the easiest way to move the login button to the right end of a menu.

## One item on its own
- `align-self` overrides `align-items` for one item.
- `order` changes the visual order. The Tab key still follows the HTML, so use it with care.

## When text won't shrink
A flex item doesn't get smaller than its longest word. Add `min-width: 0` to the item when long text pushes it out of its container.$k$, $k$<style>
    nav { display: flex; gap: 16px; align-items: center; background: #efe9ff; padding: 12px; border-radius: 12px; }
    nav .login { margin-left: auto; }

    .cards { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 16px; }
    .cards div { flex: 1 1 140px; background: #bff0da; padding: 20px; border-radius: 12px; }

    .row { display: flex; gap: 12px; margin-top: 16px; }
    .row div { background: #ffd9a8; padding: 12px; border-radius: 12px; }
    .one { flex: 1; }
    .two { flex: 2; }
</style>

<nav><strong>Shop</strong><span>New</span><span>Sale</span><span class="login">Log in</span></nav>

<div class="cards"><div>Card 1</div><div>Card 2</div><div>Card 3</div><div>Card 4</div></div>

<div class="row"><div class="one">1 part</div><div class="two">2 parts</div></div>$k$, 103),
    ($k$Grid Areas and Placement$k$, $k$Grid can do more than equal columns. You can draw a whole page layout as text.

## Named areas
Give each child a name with `grid-area`, then draw the layout on the parent:

- `grid-template-areas: "head head" "menu main";`
- Each text in quotes is a row and each word a cell.
- Repeat a name to let it cover more cells, and use a dot for an empty cell.

For a phone you only need to draw a different picture in a media query.

## Placing by line
Grid lines are numbered from 1, starting at the left and the top.

- `grid-column: 1 / 3` goes from line 1 to line 3, so it covers two columns.
- `grid-column: span 2` is two columns wide, wherever it lands.
- `grid-column: 1 / -1` covers the full width.

## Rows you didn't define
- `grid-auto-rows: 80px` sets the height of rows that are added automatically.
- `grid-auto-flow: dense` fills gaps with later items. The visual order then changes.

## Lining up with the parent
`grid-template-columns: subgrid` lets a child use the columns of its parent, so that parts of different cards line up.$k$, $k$<style>
    .page {
        display: grid; gap: 10px;
        grid-template-columns: 120px 1fr;
        grid-template-areas:
            "head head"
            "menu main"
            "foot foot";
    }
    .page > * { padding: 14px; border-radius: 10px; }
    header { grid-area: head; background: #d7d0ff; }
    nav { grid-area: menu; background: #ffd9a8; }
    main { grid-area: main; background: #bff0da; min-height: 70px; }
    footer { grid-area: foot; background: #f7c9cc; }

    @media (max-width: 400px) {
        .page { grid-template-columns: 1fr; grid-template-areas: "head" "main" "menu" "foot"; }
    }

    .photos { display: grid; grid-template-columns: repeat(4, 1fr); grid-auto-rows: 50px; gap: 8px; margin-top: 16px; }
    .photos div { background: #ccc; border-radius: 8px; }
    .photos .big { grid-column: span 2; grid-row: span 2; background: #7a5cff; }
</style>

<div class="page"><header>Header</header><nav>Menu</nav><main>Main</main><footer>Footer</footer></div>

<div class="photos"><div class="big"></div><div></div><div></div><div></div><div></div></div>$k$, 104),
    ($k$Gradients$k$, $k$A gradient is an image that the browser draws for you. It needs no file and stays sharp at any size.

## Three kinds
- `linear-gradient(to right, gold, tomato)` goes along a line. You can also use an angle, like `135deg`.
- `radial-gradient(circle, white, skyblue)` goes outward from the center.
- `conic-gradient(red, yellow, red)` goes around like a clock.

## Color stops
`linear-gradient(gold 30%, tomato 70%)` keeps the color pure until 30% and reaches the next one at 70%. With two stops at the same place you get a hard edge, and that is how stripes and pie charts are made.

`repeating-linear-gradient()` repeats the pattern for as long as there is space.

## Where to use them
A gradient is a `background-image`, so `background-size` and `background-position` work too. Separate several with commas, and the first one lies on top.

- Put `linear-gradient(rgb(0 0 0 / 0.5), rgb(0 0 0 / 0.5))` over a photo to make white text readable.
- For gradient text, use `background-clip: text` with `color: transparent`.

Colors that are close to each other look calm. If the middle looks gray, try `linear-gradient(in oklch, blue, gold)`.$k$, $k$<style>
    .row { display: flex; flex-wrap: wrap; gap: 12px; }
    .row div { width: 120px; height: 90px; border-radius: 12px; }
    .linear { background: linear-gradient(135deg, #ffd9a8, #f58ea8); }
    .radial { background: radial-gradient(circle at 30% 30%, #fff, #7a5cff); }
    .stripes { background: repeating-linear-gradient(45deg, #222 0 10px, #ffc857 10px 20px); }
    .row .pie { width: 90px; border-radius: 50%; background: conic-gradient(#7a5cff 0 60%, #8be0bd 60% 85%, #ffc857 85%); }

    h1 {
        background: linear-gradient(90deg, #7a5cff, #e8590c);
        background-clip: text; color: transparent;
    }
</style>

<h1>Gradient text</h1>
<div class="row">
    <div class="linear"></div>
    <div class="radial"></div>
    <div class="stripes"></div>
    <div class="pie"></div>
</div>$k$, 105),
    ($k$Images and Aspect Ratio$k$, $k$Photos come in every shape, and your design usually wants one. CSS can fit them without squeezing anyone's face.

## Images that fit
`img { max-width: 100%; height: auto; }` should be in every project. Images then never get wider than their container and keep their shape.

## Cropping
When you set both a width and a height, `object-fit` decides what happens:

- `cover` fills the box and cuts off the rest.
- `contain` shows the whole image with empty space around it.
- `fill` stretches it, which is the default.

`object-position: top` chooses which part stays visible. It is handy for portraits, where the face is near the top.

## Shape of a box
`aspect-ratio: 16 / 9` keeps the shape while the width changes. Use it for videos, cards and squares (`aspect-ratio: 1`). The space is reserved before the image loads, so the page doesn't jump.

## Background or img?
- Use `<img>` when the picture is part of the content. It can have `alt` text.
- Use `background-image` with `background-size: cover` for decoration.$k$, $k$<style>
    .row { display: flex; gap: 12px; flex-wrap: wrap; }
    figure { margin: 0; }
    .row img { width: 120px; height: 120px; border-radius: 12px; background: #eee; }
    .cover { object-fit: cover; }
    .contain { object-fit: contain; }
    .fill { object-fit: fill; }
    .video { aspect-ratio: 16 / 9; width: 60%; background: #17131f; color: #fff; display: grid; place-items: center; border-radius: 12px; margin-top: 16px; }
</style>

<div class="row" id="row"></div>
<div class="video">Always 16 : 9</div>

<script>
    // Draws one wide picture and shows it in three ways
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="300" height="150">
        <rect width="300" height="150" fill="#b4abfb"/>
        <circle cx="150" cy="75" r="55" fill="#ffc857"/></svg>`;

    for (const fit of ["cover", "contain", "fill"]) {
        document.getElementById("row").innerHTML += `
            <figure>
                <img class="${fit}" alt="A circle" src="data:image/svg+xml,${encodeURIComponent(svg)}">
                <figcaption>${fit}</figcaption>
            </figure>`;
    }
</script>$k$, 106),
    ($k$Styling Forms$k$, $k$Forms are where people do real work, so clarity matters more than decoration.

## A good start
- `font: inherit` on inputs, buttons, selects and text areas. They don't take over the font of the page.
- Use a font size of at least 16px. On smaller text, iPhones zoom in when someone taps the field.
- Put labels above the fields. That works on every screen size.
- Let fields use the full width of a narrow form.

## States
- `:focus-visible` needs a clear outline.
- `:user-invalid` shows a mistake after the person has used the field.
- `:disabled` should look inactive.
- `:placeholder-shown` matches while the field is empty.

Don't show an error with color alone. Add a message as well.

## Checkboxes and radio buttons
`accent-color: #7a5cff` colors checkboxes, radio buttons and sliders in one line.

For a design of your own, set `appearance: none` and build the box yourself. A switch, for example, is a checkbox with a moving `::before`. It stays a real checkbox, so the keyboard and the form still work.$k$, $k$<style>
    form { display: grid; gap: 14px; max-width: 320px; accent-color: #7a5cff; font-family: system-ui, sans-serif; }
    label { display: grid; gap: 6px; font-weight: 600; }
    input, button { font: inherit; }
    input[type="email"] { padding: 12px; border: 1px solid #bbb; border-radius: 10px; }
    input[type="email"]:focus-visible { outline: 3px solid #b4abfb; border-color: #7a5cff; }
    input[type="email"]:user-invalid { border-color: #d6336c; background: #fff0f3; }
    .line { display: flex; align-items: center; gap: 10px; }

    .switch { appearance: none; width: 46px; height: 26px; border-radius: 99px; background: #bbb; position: relative; cursor: pointer; margin: 0; }
    .switch::before { content: ""; position: absolute; inset: 3px auto 3px 3px; width: 20px; border-radius: 50%; background: #fff; transition: transform 0.2s; }
    .switch:checked { background: #7a5cff; }
    .switch:checked::before { transform: translateX(20px); }
    .switch:focus-visible { outline: 3px solid #b4abfb; outline-offset: 2px; }
</style>

<form>
    <label>Email <input type="email" placeholder="you@example.com"></label>
    <label class="line"><input type="checkbox" checked> Send me news</label>
    <label class="line"><input type="checkbox" class="switch"> Dark mode</label>
    <input type="range" aria-label="Volume">
</form>$k$, 107),
    ($k$Transforms in 2D and 3D$k$, $k$A transform moves, turns or resizes an element after the layout is done. Its neighbors don't notice, and the browser can do it very smoothly.

## In two dimensions
- `translate(20px, 10px)` moves it. Percentages refer to the size of the element itself.
- `scale(1.2)` makes it 20% larger.
- `rotate(45deg)` turns it.
- `skewX(10deg)` slants it.

You can combine them in one `transform`. They are applied from right to left, so the order matters. There are also separate properties: `translate`, `scale` and `rotate`. They are easier to animate on their own.

`transform-origin` is the point it turns around. It starts in the center.

## In three dimensions
- `perspective: 600px` on the parent adds depth. A smaller number looks more dramatic.
- `rotateX()` tips it over and `rotateY()` turns it like a door.
- `transform-style: preserve-3d` keeps the children in the same 3D space.
- `backface-visibility: hidden` hides the back of an element.

These four together make a card that flips over.$k$, $k$<style>
    body { display: flex; gap: 30px; flex-wrap: wrap; padding: 20px; }
    .tile { width: 100px; height: 100px; background: #ffd9a8; border-radius: 12px; display: grid; place-items: center; transition: transform 0.3s; }
    .tile:hover { transform: translateY(-8px) rotate(-6deg) scale(1.1); }

    .scene { perspective: 600px; width: 130px; height: 100px; border: 0; padding: 0; background: none; font: inherit; }
    .card { display: block; position: relative; width: 100%; height: 100%; transform-style: preserve-3d; transition: transform 0.6s; }
    .scene:hover .card, .scene:focus-visible .card { transform: rotateY(180deg); }
    .side { position: absolute; inset: 0; display: grid; place-items: center; border-radius: 12px; backface-visibility: hidden; background: #b4abfb; }
    .back { transform: rotateY(180deg); background: #8be0bd; }
</style>

<div class="tile">Hover me</div>

<button class="scene">
    <span class="card">
        <span class="side">2 + 3 = ?</span>
        <span class="side back">5</span>
    </span>
</button>$k$, 113),
    ($k$Calc, Min, Max and Clamp$k$, $k$CSS can calculate. This replaces many media queries with one line.

## calc()
`width: calc(100% - 240px)` mixes units that you couldn't add up yourself. Put a space on both sides of `+` and `-`, or the rule is ignored.

## min() and max()
- `width: min(100%, 600px)` takes the smaller one: full width, but never above 600px.
- `padding: max(16px, 4vw)` takes the larger one: it grows with the screen, but never goes below 16px.

It is easy to mix these up. `min()` sets an upper limit, and `max()` sets a lower limit.

## clamp()
`clamp(smallest, ideal, largest)` does both. `font-size: clamp(1.5rem, 1rem + 3vw, 3rem)` gives a title that grows with the window between two limits.

Always include a `rem` part in the middle value. With only `vw`, the text doesn't grow when someone zooms in.

## With variables
`calc(var(--space) * 2)` builds a whole set of sizes from one number. Change `--space` and everything follows.

Make the output wider and narrower in the playground to see the example react.$k$, $k$<style>
    :root { --space: 8px; }

    h1 { font-size: clamp(1.5rem, 1rem + 4vw, 3.5rem); margin: 0; }

    .content {
        width: min(100%, 500px);
        padding: max(12px, 3vw);
        margin: calc(var(--space) * 2) auto;
        background: #efe9ff;
        border-radius: 12px;
        box-sizing: border-box;
    }

    .bar { display: flex; gap: var(--space); }
    .bar .fixed { width: 100px; background: #ffd9a8; padding: var(--space); }
    .bar .rest { width: calc(100% - 100px - var(--space)); background: #bff0da; padding: var(--space); }
    .bar * { box-sizing: border-box; }
</style>

<div class="content">
    <h1>A title that grows</h1>
    <p>Never wider than 500px, and never too tight.</p>
    <div class="bar"><div class="fixed">100px</div><div class="rest">All the rest</div></div>
</div>$k$, 200),
    ($k$CSS Nesting$k$, $k$Rules for one component often repeat the same class again and again. With nesting you write them inside each other.

## How it works
Put a rule inside another one, and it applies to elements inside the parent:

- `.card { h3 { color: navy; } }` means `.card h3`.
- `&` stands for the parent selector.
- `&:hover` means `.card:hover`, with no space in between.
- `&.active` means an element that has both classes.
- `.dark &` means a card inside something with the class `dark`.

The `&` is needed when there must be no space. `:hover` without it would mean any hovered element inside the card.

## Media queries inside a rule
You can also put `@media` inside a rule. The normal and the small version then sit next to each other.

## Don't go too deep
One or two levels are easy to read. With four levels nobody knows any more what the selector matches, and it becomes hard to override.

This used to need a tool like Sass. Current browsers understand it directly.$k$, $k$<style>
    .card {
        padding: 16px;
        border-radius: 14px;
        background: #efe9ff;
        max-width: 320px;
        margin-bottom: 10px;

        h3 { margin: 0 0 6px; }

        a {
            color: inherit;
            &:hover { color: #7a5cff; }
        }

        &.featured {
            background: #17131f;
            color: #fff;
        }

        @media (max-width: 400px) {
            padding: 10px;
        }
    }
</style>

<article class="card"><h3>Normal card</h3><a href="#a">Read more</a></article>
<article class="card featured"><h3>Featured card</h3><a href="#b">Read more</a></article>$k$, 201),
    ($k$Has, Is and Where$k$, $k$Selectors used to look only downward, from parent to child. `:has()` changes that.

## :has()
It selects an element because of what is inside it, or what comes after it:

- `.card:has(img)` is a card that contains an image.
- `label:has(:checked)` is the label of a checked box.
- `form:has(:user-invalid)` is a form with a mistake in it.
- `h2:has(+ p)` is a title directly followed by a paragraph.
- `body:has(dialog[open])` is the page while a dialog is open, for example to stop it from scrolling.

Many small effects that needed JavaScript are now one line of CSS.

## :is()
`:is(h1, h2, h3) a` is short for `h1 a, h2 a, h3 a`. It is as specific as the strongest selector in the list.

## :where()
It works the same way, but always counts as zero for specificity. That makes it ideal for default styles that should be easy to override.

## One thing to know
In a normal list of selectors, one mistake makes the whole rule fail. `:is()` and `:where()` just skip the part they don't understand.$k$, $k$<style>
    .option { display: block; padding: 12px; margin: 6px 0; border: 2px solid #ddd; border-radius: 12px; cursor: pointer; }
    .option:has(:checked) { border-color: #7a5cff; background: #efe9ff; }

    /* A hint that shows only when the last option is chosen */
    .hint { display: none; }
    form:has([value="team"]:checked) .hint { display: block; }

    :where(h2, h3, p) { margin: 0 0 8px; }
    :is(h2, h3):hover { color: #e8590c; }
</style>

<form>
    <h3>Choose a plan</h3>
    <label class="option"><input type="radio" name="plan" value="free" checked> Free</label>
    <label class="option"><input type="radio" name="plan" value="pro"> Pro</label>
    <label class="option"><input type="radio" name="plan" value="team"> Team</label>
    <p class="hint">You can invite up to ten people.</p>
</form>$k$, 202),
    ($k$Container Queries$k$, $k$A media query looks at the whole window. But a card in a narrow side bar needs the small version even on a large screen. A container query looks at the space that the component really has.

## Two steps
- Mark the parent: `container-type: inline-size`.
- Ask about it: `@container (min-width: 400px) { ... }`.

The rules inside apply to elements within that container, never to the container itself. That is why you usually need a wrapper.

## Names
`container: card / inline-size` sets a name and a type at once. `@container card (min-width: 400px)` then looks for that container, even when there are others in between.

## Units
`cqi` is one percent of the width of the container. `font-size: clamp(1rem, 5cqi, 2rem)` grows with the component rather than with the window.

## Which one when?
- Use media queries for the page layout, and for things like dark mode or printing.
- Use container queries for components that appear in different places.

Drag the corner of the box in the example to see it change.$k$, $k$<style>
    .resize { resize: horizontal; overflow: auto; width: 100%; min-width: 180px; max-width: 100%; border: 2px dashed #bbb; padding: 10px; box-sizing: border-box; }
    .wrapper { container: card / inline-size; }

    .card { display: grid; gap: 12px; background: #efe9ff; border-radius: 14px; padding: 14px; }
    .photo { height: 80px; border-radius: 10px; background: linear-gradient(135deg, #7a5cff, #f58ea8); }
    h3 { margin: 0; font-size: clamp(1rem, 6cqi, 1.8rem); }

    @container card (min-width: 360px) {
        .card { grid-template-columns: 120px 1fr; align-items: center; }
        .photo { height: 100%; min-height: 100px; }
    }
</style>

<div class="resize">
    <div class="wrapper">
        <article class="card">
            <div class="photo"></div>
            <div><h3>I look at my own space</h3><p>Pull the corner at the bottom right.</p></div>
        </article>
    </div>
</div>$k$, 203),
    ($k$Cascade Layers$k$, $k$In a large project, styles come from many places: a reset, a library, components and small fixes. Layers let you say which group is stronger, without counting ids and classes.

## Making layers
- `@layer reset, components, utilities;` sets the order. The last one is the strongest.
- `@layer components { .btn { ... } }` puts rules into a layer. You can do this several times.
- `@import url("library.css") layer(library);` puts a whole file in one.

## How they compete
A rule in a later layer always wins, even with a weaker selector. Specificity only matters inside the same layer.

Styles that are in no layer at all beat every layer. That is handy when you add your own code to an existing project.

With `!important` the order turns around: the first layer wins. It lets a reset protect something that must never change.

## When is it worth it?
- You use a library and keep fighting its selectors.
- Several people work on the same styles.

For a small site, single classes in a sensible order are enough.$k$, $k$<style>
    @layer base, components, utilities;

    @layer base {
        /* Strong selector, but in the weakest layer */
        button#save.big { background: gray; color: white; }
    }

    @layer components {
        .btn { padding: 12px 20px; border: 0; border-radius: 10px; background: #7a5cff; color: #fff; }
    }

    @layer utilities {
        .bg-green { background: seagreen; }
    }
</style>

<p><button id="save" class="btn big">I am purple, not gray</button></p>
<p><button class="btn bg-green">Utilities come last, so green wins</button></p>$k$, 204),
    ($k$Dark Mode$k$, $k$Many people set their device to dark colors. Your page can follow that choice.

## Follow the device
- `color-scheme: light dark` tells the browser that the page supports both. Scroll bars and form fields then change too.
- `@media (prefers-color-scheme: dark)` holds the rules for dark.

## Use variables
Give every color a name that says what it is for, such as `--page`, `--text` and `--card`. Dark mode then only changes the variables, and no component needs to know about it.

`light-dark(white, black)` is an even shorter way: it picks the first or the second value based on `color-scheme`.

## A switch
Let people choose for themselves as well. Put `data-theme="dark"` on the `<html>` element with JavaScript and save the choice in localStorage.

## Dark is not inverted
- Use dark gray rather than pure black. White on black seems to glow.
- Make bright colors a little softer.
- Shadows are hard to see on dark. Use a slightly lighter background for things that lie on top.
- Check the contrast of your text in both versions.$k$, $k$<style>
    :root { color-scheme: light dark; --page: #fdf8f5; --text: #17131f; --card: #efe9ff; }

    @media (prefers-color-scheme: dark) {
        :root:not([data-theme="light"]) { --page: #17131f; --text: #f3eef8; --card: #2b2540; }
    }
    :root[data-theme="light"] { color-scheme: light; }
    :root[data-theme="dark"] { color-scheme: dark; --page: #17131f; --text: #f3eef8; --card: #2b2540; }

    body { background: var(--page); color: var(--text); font-family: system-ui, sans-serif; transition: background 0.3s; }
    .card { background: var(--card); padding: 20px; border-radius: 14px; }
</style>

<div class="card">
    <h3>Follows your device</h3>
    <button id="theme">Switch theme</button>
    <input aria-label="Example field" placeholder="Fields change too">
</div>

<script>
    const root = document.documentElement;
    const deviceIsDark = matchMedia("(prefers-color-scheme: dark)").matches;
    root.dataset.theme = deviceIsDark ? "dark" : "light";

    document.getElementById("theme").addEventListener("click", () => {
        root.dataset.theme = root.dataset.theme === "dark" ? "light" : "dark";
    });
</script>$k$, 205),
    ($k$Filters and Blending$k$, $k$With filters you can edit pictures right in the page, without changing the file.

## filter
It changes the element and everything in it:

- `blur(4px)` makes it unclear.
- `brightness(1.2)` and `contrast(1.2)` change the light.
- `grayscale(1)` removes the color, and `saturate(2)` makes it stronger.
- `hue-rotate(90deg)` moves all colors around the color wheel.
- `drop-shadow(0 4px 6px gray)` follows the real shape of a picture. `box-shadow` only follows the box.

List several with a space between them.

## backdrop-filter
It changes what lies behind the element. With a half see-through background and `backdrop-filter: blur(10px)` you get the look of frosted glass.

## Blend modes
- `mix-blend-mode` mixes an element with everything below it.
- `background-blend-mode` mixes the background layers of one element.
- `multiply` darkens, `screen` lightens, and `difference` gives striking results.

Filters take work, above all blur on large areas. Test on a phone, and don't animate them without need.$k$, $k$<style>
    .row { display: flex; flex-wrap: wrap; gap: 12px; }
    .pic { width: 90px; height: 90px; border-radius: 12px; background: linear-gradient(135deg, #7a5cff, #ffc857, #f58ea8); }
    .gray { filter: grayscale(1); transition: filter 0.3s; }
    .gray:hover { filter: none; }
    .blur { filter: blur(4px); }
    .hue { filter: hue-rotate(120deg); }

    .scene { position: relative; height: 130px; margin-top: 16px; border-radius: 14px; overflow: hidden; background: repeating-linear-gradient(60deg, #7a5cff 0 20px, #8be0bd 20px 40px); }
    .glass { position: absolute; inset: 25px 40px; display: grid; place-items: center; border-radius: 12px; background: rgb(255 255 255 / 0.45); backdrop-filter: blur(8px); }
</style>

<div class="row">
    <div class="pic"></div>
    <div class="pic gray" title="Hover me"></div>
    <div class="pic blur"></div>
    <div class="pic hue"></div>
</div>

<div class="scene"><div class="glass">Frosted glass</div></div>$k$, 206),
    ($k$Shapes with Clip-path and Mask$k$, $k$Not everything has to be a rectangle. With `clip-path` you cut a shape out of an element.

## clip-path
- `circle(50%)` is a circle.
- `ellipse(50% 30%)` is an oval.
- `inset(10px round 20px)` is a smaller box with round corners.
- `polygon(50% 0, 100% 100%, 0 100%)` is a triangle. Each pair is a point: how far from the left, and how far from the top.

Everything outside the shape is invisible and can't be clicked. Two polygons with the same number of points can change into each other with a transition.

## mask
A mask hides parts gradually. Where the mask is see-through, the element is too.

`mask-image: linear-gradient(black, transparent)` fades out the lower part. It is a nice hint that there is more text to read.

## Text around a shape
`shape-outside: circle(50%)` on an element with `float` lets the text follow a curve instead of a straight edge.

The box itself keeps its normal size in the layout. Shadows are cut off as well, so put `filter: drop-shadow()` on a wrapper around the shape.$k$, $k$<style>
    .row { display: flex; flex-wrap: wrap; gap: 16px; }
    .shape { width: 90px; height: 90px; background: linear-gradient(135deg, #7a5cff, #f58ea8); transition: clip-path 0.4s; }
    .triangle { clip-path: polygon(50% 0, 100% 100%, 0 100%); }
    .hexagon { clip-path: polygon(25% 5%, 75% 5%, 100% 50%, 75% 95%, 25% 95%, 0 50%); }
    .diamond { clip-path: polygon(50% 0, 100% 50%, 50% 100%, 0 50%); }
    .diamond:hover { clip-path: polygon(100% 0, 100% 100%, 0 100%, 0 0); }

    .ball { float: left; width: 110px; height: 110px; margin-right: 14px; border-radius: 50%; background: #ffc857; shape-outside: circle(50%); }
    .fade { clear: both; max-height: 80px; overflow: hidden; mask-image: linear-gradient(black, transparent); }
</style>

<div class="row">
    <div class="shape triangle"></div>
    <div class="shape hexagon"></div>
    <div class="shape diamond" title="Hover me"></div>
</div>

<p><span class="ball"></span>This text follows the round edge of the ball instead of a straight line. It needs a float and shape-outside, and nothing more than that. Make the window narrower to see it wrap.</p>

<p class="fade">This paragraph fades away at the bottom, so that you want to read on. The mask does not remove anything. It only makes the last lines more and more see-through until nothing is left.</p>$k$, 207),
    ($k$Sticky Elements and Scroll Snap$k$, $k$Scrolling is the most common thing people do on a page. CSS can make it more pleasant.

## Sticky
`position: sticky` with `top: 0` lets an element scroll along until it reaches the top, and then it stays there. It is ideal for table headers and section titles.

If it doesn't work, check these:

- You forgot `top`, or another side.
- A parent has `overflow: hidden` or `auto`. It then sticks to that parent.
- The parent isn't taller than the element, so there is nowhere to go.

## Scroll snap
It stops the scrolling neatly at an item, like the photos on a phone:

- On the container: `overflow-x: auto` and `scroll-snap-type: x mandatory`.
- On the items: `scroll-snap-align: start`, or `center`.

`mandatory` always stops at an item. `proximity` only does so when one is close.

## Smooth jumps
- `html { scroll-behavior: smooth; }` glides to links with `#`.
- `scroll-margin-top: 80px` leaves room for a sticky header above the target.
- `overscroll-behavior: contain` stops the page from moving along when a list reaches its end.$k$, $k$<style>
    .slider { display: flex; gap: 12px; overflow-x: auto; scroll-snap-type: x mandatory; padding-bottom: 8px; }
    .slider div { flex: 0 0 75%; height: 80px; scroll-snap-align: center; display: grid; place-items: center; border-radius: 14px; background: #b4abfb; }
    .slider div:nth-child(even) { background: #ffd9a8; }

    .list { height: 130px; overflow-y: auto; border: 1px solid #ccc; border-radius: 12px; margin-top: 14px; overscroll-behavior: contain; }
    .list h4 { position: sticky; top: 0; margin: 0; padding: 8px 12px; background: #17131f; color: #fff; }
    .list p { padding: 0 12px; }
</style>

<div class="slider" tabindex="0"><div>1</div><div>2</div><div>3</div><div>4</div></div>

<div class="list" tabindex="0">
    <h4>A</h4><p>Amir</p><p>Anna</p><p>Ayesha</p>
    <h4>B</h4><p>Bilal</p><p>Bella</p><p>Boris</p>
    <h4>C</h4><p>Carla</p><p>Chen</p><p>Cyrus</p>
</div>$k$, 208),
    ($k$Modern Colors$k$, $k$Hex codes are hard to read and hard to change by hand. Newer color functions make it easy to build a whole palette.

## oklch()
`oklch(70% 0.15 290)` has three parts:

- Lightness, from 0% (black) to 100% (white).
- Chroma, how strong the color is, from 0 up to about 0.37.
- Hue, an angle on the color wheel. Around 30 is red, 145 green, 260 blue.

Colors with the same lightness really look equally light. With `hsl()`, yellow looks far brighter than blue. Change only the hue, and you get a set of colors that fit together.

## color-mix()
`color-mix(in oklch, var(--brand), white 30%)` mixes two colors. It is good for hover states.

## Changing a color
`oklch(from var(--brand) calc(l - 0.1) c h)` takes a color and makes it a little darker. One brand color can so produce all the others.

## Contrast
Normal text needs a contrast of at least 4.5 to 1 with its background, and large text 3 to 1. The developer tools show the number when you click a color. Light gray text on white is the most common mistake.$k$, $k$<style>
    :root { --brand: oklch(60% 0.2 290); }
    .row { display: flex; gap: 8px; margin-bottom: 14px; }
    .row div { flex: 1; height: 50px; border-radius: 10px; }

    .a { background: oklch(80% 0.11 20); }
    .b { background: oklch(80% 0.11 90); }
    .c { background: oklch(80% 0.11 160); }
    .d { background: oklch(80% 0.11 230); }
    .e { background: oklch(80% 0.11 300); }

    .l1 { background: color-mix(in oklch, var(--brand), white 75%); }
    .l2 { background: color-mix(in oklch, var(--brand), white 40%); }
    .l3 { background: var(--brand); }
    .l4 { background: oklch(from var(--brand) calc(l - 0.15) c h); }
    .l5 { background: oklch(from var(--brand) calc(l - 0.3) c h); }
</style>

<p>Same lightness and chroma, another hue:</p>
<div class="row"><div class="a"></div><div class="b"></div><div class="c"></div><div class="d"></div><div class="e"></div></div>

<p>Five shades from one brand color:</p>
<div class="row"><div class="l1"></div><div class="l2"></div><div class="l3"></div><div class="l4"></div><div class="l5"></div></div>$k$, 209),
    ($k$Advanced Animations$k$, $k$You know transitions and `@keyframes`. This lesson is about making movement feel good and keeping it smooth.

## Easing
- `ease-out` starts fast and slows down. It suits things that appear.
- `ease-in` starts slowly. It suits things that leave.
- `cubic-bezier(0.3, 1.6, 0.6, 1)` goes a little too far and comes back.
- `steps(8)` jumps in steps, like the hand of a clock or the frames of a game figure.

## Control
- `animation-delay` with a different value for each item lets them come in one by one. A variable such as `--i` keeps it short.
- `animation-fill-mode: both` applies the first frame before the start and keeps the last one after the end.
- `animation-direction: alternate` plays forward and back.
- `animation-play-state: paused` stops it, for example on hover.

## Smooth
Animate `transform` and `opacity`. Changing `width`, `top` or `margin` makes the browser work out the layout for every frame.

## Respect people
Movement makes some people dizzy. Put `@media (prefers-reduced-motion: reduce)` in every project and turn large movements off there.

Between 150 and 300 milliseconds feels quick for buttons and menus. Anything longer soon feels slow.$k$, $k$<style>
    ul { list-style: none; padding: 0; display: flex; gap: 10px; }
    li {
        width: 54px; height: 54px; border-radius: 14px; background: #b4abfb;
        animation: pop 0.6s cubic-bezier(0.3, 1.6, 0.6, 1) both;
        animation-delay: calc(var(--i) * 120ms);
    }
    @keyframes pop { from { opacity: 0; transform: translateY(40px) scale(0.5); } }

    .loader { width: 44px; height: 44px; border-radius: 50%; border: 5px solid #eee; border-top-color: #7a5cff; animation: spin 0.9s linear infinite; }
    @keyframes spin { to { transform: rotate(1turn); } }

    .type { width: 19ch; font-family: monospace; font-size: 18px; white-space: nowrap; overflow: hidden; border-right: 2px solid; animation: type 2s steps(19) both; }
    @keyframes type { from { width: 0; } }

    @media (prefers-reduced-motion: reduce) {
        * { animation: none !important; }
    }
</style>

<ul><li style="--i: 0"></li><li style="--i: 1"></li><li style="--i: 2"></li><li style="--i: 3"></li><li style="--i: 4"></li></ul>
<div class="loader" role="img" aria-label="Loading"></div>
<p class="type">Typed one by one...</p>$k$, 210),
    ($k$Organizing Your CSS$k$, $k$A style sheet of fifty lines is easy. At two thousand lines you need a system, or you won't dare to delete anything.

## Order of the file
- Variables first: colors, spacing, fonts.
- A small reset, such as `box-sizing: border-box` for everything.
- Basic elements: body, headings, links.
- Components: cards, buttons, menus.
- Small helpers last.

## Names
Choose names for the purpose, not the look. `.price` still makes sense after a redesign, `.red-text` doesn't.

A well-known system is BEM: block, element, modifier.

- `.card` is the block.
- `.card__title` is a part of it.
- `.card--featured` is a variant.

Each rule needs only one class, so there is hardly any fight over specificity.

## Habits that help
- Use one variable for each color and a fixed set of spaces, for example 4, 8, 16, 24 and 40px.
- Let the parent decide the space between components, with `gap`. A component that has its own outer margin is hard to reuse.
- Write a comment when something looks strange but is needed.
- If you copy the same five lines for the third time, make a class of them.$k$, $k$<style>
    /* 1. Variables */
    :root { --ink: #17131f; --accent: #7a5cff; --soft: #efe9ff; --space: 8px; --radius: 14px; }

    /* 2. Reset */
    *, *::before, *::after { box-sizing: border-box; }

    /* 3. Basics */
    body { margin: 0; padding: calc(var(--space) * 2); font-family: system-ui, sans-serif; color: var(--ink); }

    /* 4. Components */
    .card { padding: calc(var(--space) * 2); border-radius: var(--radius); background: var(--soft); }
    .card__title { margin: 0 0 var(--space); }
    .card--featured { outline: 3px solid var(--accent); }

    /* 5. Helpers */
    .stack { display: grid; gap: calc(var(--space) * 2); }
</style>

<div class="stack">
    <article class="card"><h3 class="card__title">Block</h3>A normal card.</article>
    <article class="card card--featured"><h3 class="card__title">Modifier</h3>The same card with one extra class.</article>
</div>$k$, 211),
    ($k$Project: A Landing Page$k$, $k$Put it all together in one page that works on every screen.

## What it needs
- A header with a logo on the left and a button on the right.
- A large title that grows with the window.
- A row of cards that wraps by itself.
- Colors from variables, with a dark version.

## How to build it
- Start with the HTML, without any CSS.
- Add variables and the basic text styles.
- Build the version for a phone first. It is usually just one column.
- Add space and columns for larger screens.
- Finish with hover, focus and a little movement.

## Check it
- Make the window as narrow as 320px. Nothing should stick out sideways.
- Zoom in to 200%.
- Walk through it with the Tab key.
- Look at it in light and dark.

## Your turn
Open the example in the playground. Change the topic and colors, then add a section with a photo or gradient and a footer. Try to write it without a single media query for the layout.$k$, $k$<style>
    :root { color-scheme: light dark; --page: light-dark(#fdf8f5, #17131f); --ink: light-dark(#17131f, #f6f1fb); --card: light-dark(#efe9ff, #2b2540); --accent: #7a5cff; }
    * { box-sizing: border-box; }
    body { margin: 0; padding: clamp(16px, 4vw, 48px); background: var(--page); color: var(--ink); font-family: system-ui, sans-serif; line-height: 1.5; }

    header { display: flex; justify-content: space-between; align-items: center; }
    .btn { padding: 12px 20px; border-radius: 999px; background: var(--accent); color: #fff; text-decoration: none; transition: transform 0.2s; }
    .btn:hover { transform: translateY(-2px); }
    .btn:focus-visible { outline: 3px solid var(--ink); outline-offset: 3px; }

    h1 { font-size: clamp(2rem, 1rem + 6vw, 4.5rem); line-height: 1.05; max-width: 14ch; margin: 1em 0 0.3em; }

    .cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 180px), 1fr)); gap: 16px; margin-top: 40px; }
    .cards article { background: var(--card); border-radius: 18px; padding: 20px; }
    .cards h2 { margin: 0 0 6px; font-size: 1.1rem; }
    .cards p { margin: 0; }
</style>

<header><strong>Trailhead</strong><a class="btn" href="#cards">See walks</a></header>

<main>
    <h1>Find a walk near you</h1>
    <p>Short and long routes, for every season.</p>

    <section class="cards" id="cards">
        <article><h2>Lake loop</h2><p>5 km, flat, good for children.</p></article>
        <article><h2>Forest path</h2><p>9 km, with a café halfway.</p></article>
        <article><h2>High ridge</h2><p>14 km, steep, with a great view.</p></article>
    </section>
</main>$k$, 212)
) as v(title, content, code_example, lesson_order)
where c.slug = 'css'
  and not exists (select 1 from public.lessons l where l.course_id = c.id and l.title = v.title);

-- JAVASCRIPT lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Working with Strings$k$, $k$Names, messages and search boxes are all text. JavaScript has many methods to search, cut and change it.

## Reading
- `text.length` is the number of characters.
- `text[0]` is the first one, and `text.at(-1)` the last.
- `text.includes("cat")` says whether something is in it.
- `text.startsWith("A")` and `text.endsWith(".")` check the edges.
- `text.indexOf("cat")` gives the position, or -1 when it isn't there.

## Changing
A string never changes. Every method returns a new one, so save the result.

- `trim()` removes spaces at both ends.
- `toUpperCase()` and `toLowerCase()`.
- `slice(0, 5)` cuts out a piece, without the character at the end position.
- `replace("a", "b")` changes the first match and `replaceAll()` every one.
- `padStart(3, "0")` fills up to a length, so 7 becomes 007.

## Between text and array
- `"a,b,c".split(",")` makes an array.
- `["a", "b"].join(" - ")` makes a text again.

To compare what people type, first use `trim()` and `toLowerCase()` on both sides.$k$, $k$<label>Your full name <input id="name" value="  ada LOVELACE "></label>
<pre id="out"></pre>

<script>
    const input = document.getElementById("name");

    function update() {
        const clean = input.value.trim().toLowerCase();
        const words = clean.split(" ").filter(word => word !== "");
        const nice = words.map(word => word[0].toUpperCase() + word.slice(1)).join(" ");
        const initials = words.map(word => word[0].toUpperCase()).join("");

        document.getElementById("out").textContent =
            `Nice:     ${nice}\nInitials: ${initials}\nLength:   ${nice.length}`;
    }

    input.addEventListener("input", update);
    update();
</script>$k$, 20),
    ($k$Numbers and Math$k$, $k$JavaScript has one type for whole numbers and decimals. Most things work as you expect, with a few surprises.

## From text to number
- `Number("42")` gives 42, and `Number("42px")` gives `NaN`, which means "not a number".
- `parseInt("42px", 10)` and `parseFloat("3.5kg")` read as far as they can.
- Check the result with `Number.isNaN(value)`. Comparing with `=== NaN` is always false.

The value of an input is text, so `"2" + "3"` is `"23"`. Convert first.

## Rounding
- `Math.round(2.5)` is 3.
- `Math.floor(2.9)` is 2 and `Math.ceil(2.1)` is 3.
- `(3.14159).toFixed(2)` gives the text `"3.14"`.

## More from Math
- `Math.max(3, 9, 5)` and `Math.min(...list)`.
- `Math.abs(-4)` is 4.
- `Math.random()` gives a number from 0 up to, but not including, 1.

A random whole number from 1 to 6 is `Math.floor(Math.random() * 6) + 1`.

## Decimals
`0.1 + 0.2` is 0.30000000000000004, because computers store decimals in binary. Calculate money in cents and only divide by 100 to show it.

For nice output use `number.toLocaleString("en-US", { style: "currency", currency: "USD" })`.$k$, $k$<button id="roll">Roll two dice</button>
<pre id="out"></pre>

<script>
    const out = document.getElementById("out");
    const dice = () => Math.floor(Math.random() * 6) + 1;

    document.getElementById("roll").addEventListener("click", () => {
        const a = dice();
        const b = dice();
        out.textContent = `${a} + ${b} = ${a + b}`;
    });

    const cents = 1999 * 3;
    out.textContent = [
        `"2" + "3" = ${"2" + "3"}`,
        `Number("2") + Number("3") = ${Number("2") + Number("3")}`,
        `0.1 + 0.2 = ${0.1 + 0.2}`,
        `3 x $19.99 = ${(cents / 100).toLocaleString("en-US", { style: "currency", currency: "USD" })}`
    ].join("\n");
</script>$k$, 21),
    ($k$Truthy, Falsy and Nothing$k$, $k$An `if` accepts any value, not only `true` and `false`. JavaScript then decides whether the value counts as true.

## The falsy values
Only these count as false: `false`, `0`, `""` (empty text), `null`, `undefined`, `NaN`, and two rare ones, `-0` and `0n`.

All the rest is truthy, including `"0"`, `"false"`, `[]` and `{}`. An empty array is truthy, so check `list.length`.

## Nothing has two names
- `undefined` means that no value was given.
- `null` means that someone chose "no value" on purpose.

## Choosing a fallback
- `name || "Guest"` uses the fallback for every falsy value.
- `count ?? 10` uses it only for `null` and `undefined`.

This matters when 0 or an empty text is a valid answer. `0 || 10` is 10, but `0 ?? 10` is 0.

## Safe steps
`user?.address?.city` stops and returns `undefined` when a part is missing, instead of crashing. `user.save?.()` only calls the function if it exists.

## Equality
Always use `===`. With `==` JavaScript changes the types first, and then `0 == ""` is true.$k$, $k$<table border="1" cellpadding="6">
    <thead><tr><th>value</th><th>counts as</th><th>value || "x"</th><th>value ?? "x"</th></tr></thead>
    <tbody id="rows"></tbody>
</table>
<p id="city"></p>

<script>
    const values = [0, "", null, undefined, "0", [], 5];

    for (const value of values) {
        const row = document.createElement("tr");
        const cells = [JSON.stringify(value) ?? "undefined", Boolean(value), JSON.stringify(value || "x"), JSON.stringify(value ?? "x")];
        for (const text of cells) {
            const cell = document.createElement("td");
            cell.textContent = text;
            row.append(cell);
        }
        document.getElementById("rows").append(row);
    }

    const user = { name: "Sana" };
    document.getElementById("city").textContent = `City: ${user.address?.city ?? "not filled in"}`;
</script>$k$, 22),
    ($k$Switch and Lookup Objects$k$, $k$A long row of `else if` that compares the same value is hard to read. There are two neater ways.

## switch
- `switch (day)` looks at one value.
- `case "sat":` is the start of the code for that value.
- `break` ends it. Without it, the code simply runs on into the next case.
- `default` runs when nothing matched.

Two cases in a row share the same code, which is useful for Saturday and Sunday. A switch compares with `===`, so `"1"` and `1` are different.

Inside a function, `return` ends the case as well.

## Lookup objects
When each case only picks a value, an object is shorter:

- `const prices = { tea: 4, coffee: 5 };`
- `const price = prices[choice] ?? 0;`

You can even store functions in it, for example one for every button of a calculator.

## Which one?
- An object for "this name gives that value".
- A switch when each case runs a few lines of code.
- `if` when you compare ranges, such as `score > 80`.$k$, $k$<select id="day">
    <option value="mon">Monday</option>
    <option value="fri">Friday</option>
    <option value="sat">Saturday</option>
    <option value="sun">Sunday</option>
</select>
<p id="plan"></p>

<p>6 and 3: <button data-op="+">+</button> <button data-op="-">-</button> <button data-op="*">x</button> <b id="result"></b></p>

<script>
    function planFor(day) {
        switch (day) {
            case "sat":
            case "sun":
                return "Weekend! No school.";
            case "fri":
                return "Almost there.";
            default:
                return "A normal school day.";
        }
    }

    const day = document.getElementById("day");
    const show = () => { document.getElementById("plan").textContent = planFor(day.value); };
    day.addEventListener("change", show);
    show();

    const operations = {
        "+": (a, b) => a + b,
        "-": (a, b) => a - b,
        "*": (a, b) => a * b
    };
    document.querySelectorAll("[data-op]").forEach(button => {
        button.addEventListener("click", () => {
            document.getElementById("result").textContent = operations[button.dataset.op](6, 3);
        });
    });
</script>$k$, 23),
    ($k$Dates and Times$k$, $k$Dates look simple, but they come with a few traps that catch everyone once.

## Making a date
- `new Date()` is right now.
- `new Date("2026-12-31T18:00")` is a set moment in the time zone of the visitor.
- `new Date(2026, 11, 31)` is also December 31. Months start at 0, so December is 11.

`new Date("2026-12-31")` without a time means midnight in London time (UTC). In America that shows as December 30.

## Reading
- `getFullYear()`, `getMonth()` and `getDate()`. The last one is the day of the month.
- `getDay()` is the day of the week, and 0 is Sunday.
- `getHours()` and `getMinutes()`.

## Calculating
A date is really a number: the milliseconds since January 1, 1970. Subtract two dates and you get milliseconds. One day is `24 * 60 * 60 * 1000`.

`date.setDate(date.getDate() + 7)` moves it a week ahead. It handles the end of the month for you.

## Showing
Don't build the text yourself. `date.toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "long" })` does it in any language. Leave out the first value with `undefined` to use the language of the visitor.$k$, $k$<h2 id="clock"></h2>
<label>Pick a date <input type="date" id="date"></label>
<p id="out"></p>

<script>
    const clock = document.getElementById("clock");
    const tick = () => { clock.textContent = new Date().toLocaleTimeString(); };
    tick();
    setInterval(tick, 1000);

    document.getElementById("date").addEventListener("input", event => {
        if (!event.target.value) return;

        // T00:00 makes it midnight here, not midnight in UTC
        const chosen = new Date(`${event.target.value}T00:00`);
        const today = new Date();
        today.setHours(0, 0, 0, 0);

        const days = Math.round((chosen - today) / (24 * 60 * 60 * 1000));
        const name = chosen.toLocaleDateString(undefined, { weekday: "long", day: "numeric", month: "long" });
        document.getElementById("out").textContent = `${name} is ${Math.abs(days)} days ${days < 0 ? "ago" : "away"}.`;
    });
</script>$k$, 24),
    ($k$Timers$k$, $k$Timers let code run later, or again and again.

## Once
`const id = setTimeout(sayHi, 2000);` runs the function after 2000 milliseconds. Write the name without brackets. `setTimeout(sayHi(), 2000)` would run it right away.

## Again and again
`const id = setInterval(tick, 1000);` runs it every second, until you stop it.

## Stopping
- `clearTimeout(id)` cancels a planned call.
- `clearInterval(id)` ends the repeating.

Always keep the id. A common mistake is to start a second interval with every click on Start, so that the clock runs faster and faster. Stop the old one first.

## Not exact
Timers can be late when the browser is busy, and a tab in the background is slowed down. For a stopwatch, save the start time and calculate the difference. Don't count the ticks.

## For animations
`requestAnimationFrame(draw)` calls your function just before the screen is drawn again, usually 60 times per second. It is smoother than a timer and pauses in a hidden tab.$k$, $k$<h1 id="time">0.0</h1>
<button id="start">Start</button>
<button id="stop">Stop</button>
<button id="reset">Reset</button>

<script>
    const time = document.getElementById("time");
    let timer = null;
    let startedAt = 0;
    let saved = 0; // milliseconds from earlier rounds

    const passed = () => saved + (timer ? Date.now() - startedAt : 0);
    const show = () => { time.textContent = (passed() / 1000).toFixed(1); };

    document.getElementById("start").addEventListener("click", () => {
        if (timer) return; // it is already running
        startedAt = Date.now();
        timer = setInterval(show, 100);
    });

    document.getElementById("stop").addEventListener("click", () => {
        saved = passed();
        clearInterval(timer);
        timer = null;
        show();
    });

    document.getElementById("reset").addEventListener("click", () => {
        saved = 0;
        startedAt = Date.now();
        show();
    });
</script>$k$, 25),
    ($k$Finding and Fixing Bugs$k$, $k$Every programmer makes mistakes all day long. Being good at it means finding them quickly.

## Read the error
Open the developer tools with F12 and look at the Console. An error tells you three things: the kind, what went wrong and the line.

- `ReferenceError: totl is not defined` is usually a typing mistake.
- `TypeError: Cannot read properties of null` means that something wasn't found. Is the id right, and does the script run after the HTML?
- `TypeError: x is not a function` means that you are calling something else.
- `SyntaxError` means a bracket, quote or comma is missing. The real mistake is often a line earlier.

## Look inside
- `console.log({ price, count })` shows names together with values.
- `console.table(list)` shows an array of objects as a table.
- `console.error()` shows a message in red.

## Stop and step
Write `debugger;` in your code, or click a line number in the Sources tab. The code pauses there, and you can look at every variable and go on line by line.

## A method that works
- Make the bug happen again in the same way every time.
- Say what you expected and what you got.
- Check in the middle: is the value still right here? Then look in the half that is wrong.
- Change one thing at a time.$k$, $k$<p>Open the console (F12) to see more.</p>
<button id="broken">Run the broken code</button>
<button id="fixed">Run the fixed code</button>
<pre id="out"></pre>

<script>
    const out = document.getElementById("out");
    const cart = [{ name: "Pen", price: 2 }, { name: "Book", price: 12 }];

    console.table(cart);

    document.getElementById("broken").addEventListener("click", () => {
        try {
            // The mistake: "prise" does not exist, so the sum is not a number
            const total = cart.reduce((sum, item) => sum + item.prise, 0);
            console.log({ total });
            out.textContent = `Total: ${total.toFixed(2)}\n`;
            document.getElementById("totl").textContent = total; // another typing mistake
        } catch (error) {
            out.textContent += `${error.name}: ${error.message}`;
        }
    });

    document.getElementById("fixed").addEventListener("click", () => {
        const total = cart.reduce((sum, item) => sum + item.price, 0);
        out.textContent = `Total: ${total.toFixed(2)}`;
    });
</script>$k$, 26),
    ($k$Scope and Hoisting$k$, $k$Scope decides where a variable can be used. Most confusing bugs with variables come from it.

## Three kinds
- Global: made outside everything, and visible everywhere.
- Function: made inside a function, and only visible there.
- Block: made with `let` or `const` between `{ }`, and only visible there.

Inner code can see outer variables, never the other way around.

## The same name twice
An inner variable with the same name hides the outer one. This is called shadowing. It is allowed, but easy to misread.

Forget `let` or `const`, and `count = 5` changes an outer variable or even creates a global one. With `"use strict";` at the top, you get an error instead. Modules and classes are always strict.

## Hoisting
JavaScript reads the whole block before it runs it.

- A `function` can be called above the line where you wrote it.
- `let` and `const` exist but can't be used yet. You get "Cannot access before initialization".
- `var` gives `undefined` instead of an error, and it ignores blocks. That is why nobody misses it.

## A good rule
Create a variable as close as possible to where you use it. The fewer lines can see it, the fewer can break it.$k$, $k$<pre id="out"></pre>

<script>
    const lines = [];
    const log = text => lines.push(text);

    const color = "blue"; // outer

    function paint() {
        const color = "red"; // hides the outer one
        if (true) {
            const color = "green"; // and this one lives only in the if
            log(`in the block:    ${color}`);
        }
        log(`in the function: ${color}`);
    }

    paint();
    log(`outside:         ${color}`);

    log(`called early:    ${later()}`); // works, functions are hoisted
    function later() { return "hello"; }

    try {
        log(notYet);
    } catch (error) {
        log(`${error.name}: ${error.message}`);
    }
    const notYet = 1;

    document.getElementById("out").textContent = lines.join("\n");
</script>$k$, 100),
    ($k$Arrow Functions and Callbacks$k$, $k$In JavaScript a function is a value. You can put it in a variable, in an object, or hand it to another function.

## Short notation
These do the same:

- `function double(n) { return n * 2; }`
- `const double = (n) => { return n * 2; };`
- `const double = n => n * 2;`

Without curly brackets, the result is returned by itself. To return an object, put round brackets around it: `name => ({ name })`.

## Callbacks
A function that you give to another function is a callback. You already use them: `button.addEventListener("click", save)` means "call save when this happens".

Give the function itself, without `()`. With brackets you would run it and pass on the result.

## Making your own
`function repeat(times, action)` can call `action(i)` in a loop. The function that uses it decides what happens each time.

## Default values and rest
- `(name = "Guest") => ...` uses the default when nothing is given.
- `(...numbers) => ...` collects all the values in an array.

## Not always an arrow
An arrow function has no `this` of its own. Use a normal method in an object when you need `this`.$k$, $k$<pre id="out"></pre>
<button id="hi">Say hi</button>

<script>
    const out = document.getElementById("out");
    const log = text => { out.textContent += `${text}\n`; };

    // A function that takes a function
    function repeat(times, action) {
        for (let i = 1; i <= times; i++) action(i);
    }

    repeat(3, i => log(`Round ${i}`));

    const sum = (...numbers) => numbers.reduce((total, n) => total + n, 0);
    log(`Sum: ${sum(4, 8, 15)}`);

    const greet = (name = "Guest") => `Hello, ${name}!`;
    log(greet());
    log(greet("Omar"));

    // A function that returns a function
    const multiplyBy = factor => n => n * factor;
    const triple = multiplyBy(3);
    log(`Triple 7: ${triple(7)}`);

    document.getElementById("hi").addEventListener("click", () => log(greet("you")));
</script>$k$, 101),
    ($k$Destructuring and Spread$k$, $k$These two take things apart and put them together. You will see them in almost all modern code.

## Taking apart
- `const { name, age } = user;` makes two variables from an object.
- `const { name: title } = user;` gives it another name.
- `const { city = "unknown" } = user;` sets a default.
- `const [first, second] = list;` goes by position in an array.
- `const [first, ...rest] = list;` puts what is left in `rest`.
- `[a, b] = [b, a];` swaps two variables.

It also works in the parameters of a function: `function show({ name, age })`. The caller then passes one object, and the order doesn't matter.

## Putting together
Three dots spread out the contents:

- `[...list, 4]` is a copy with 4 added.
- `[...a, ...b]` joins two arrays.
- `{ ...user, age: 31 }` is a copy with another age. The last value wins.
- `Math.max(...numbers)` passes each number separately.

## Copy, don't change
`const copy = list;` is not a copy. Both names point to the same array. Use `[...list]` or `{ ...object }`.

These copy only the first level. For everything inside as well, use `structuredClone(object)`.$k$, $k$<pre id="out"></pre>

<script>
    const lines = [];
    const log = (label, value) => lines.push(`${label}: ${JSON.stringify(value)}`);

    const user = { name: "Sana", age: 30, skills: ["HTML", "CSS"] };

    const { name, city = "unknown" } = user;
    log("name and city", [name, city]);

    const [first, ...others] = ["gold", "silver", "bronze"];
    log("first", first);
    log("others", others);

    const older = { ...user, age: 31 };
    log("original age", user.age);
    log("new age", older.age);

    // Only the first level is copied
    older.skills.push("JavaScript");
    log("original skills changed too", user.skills);

    const real = structuredClone(user);
    real.skills.push("SQL");
    log("a real copy leaves it alone", user.skills);

    function introduce({ name, age }) {
        return `${name} is ${age}`;
    }
    log("as a parameter", introduce(older));

    document.getElementById("out").textContent = lines.join("\n");
</script>$k$, 102),
    ($k$Objects in Depth$k$, $k$Objects hold most of the data in a program. Here are the tools to look inside them.

## Reading and writing
- `user.name` when you know the name.
- `user[key]` when the name is in a variable, or has a space or dash.
- `delete user.age` removes a property.
- `"age" in user` and `Object.hasOwn(user, "age")` check whether it is there.

## Short notation
- `{ name, age }` is short for `{ name: name, age: age }`.
- `{ [key]: value }` uses the content of `key` as the name.
- `{ greet() { ... } }` is a method.

## Going through an object
- `Object.keys(prices)` is an array of names.
- `Object.values(prices)` is an array of values.
- `Object.entries(prices)` gives pairs, ideal for a loop: `for (const [name, price] of Object.entries(prices))`.
- `Object.fromEntries(pairs)` turns pairs back into an object. Together with `map()` you can change every value.

## Comparing
`{ a: 1 } === { a: 1 }` is false. Two objects are equal only when they are the very same object. Compare the properties that matter.

## Protecting
`Object.freeze(settings)` stops changes to the first level.$k$, $k$<pre id="out"></pre>

<script>
    const prices = { tea: 4, coffee: 5, cake: 7 };
    const lines = [];

    for (const [name, price] of Object.entries(prices)) {
        lines.push(`${name.padEnd(8)} $${price}`);
    }

    const total = Object.values(prices).reduce((sum, price) => sum + price, 0);
    lines.push(`Everything: $${total}`);

    // 10% off: object -> pairs -> map -> object
    const sale = Object.fromEntries(
        Object.entries(prices).map(([name, price]) => [name, price * 0.9])
    );
    lines.push(`Sale: ${JSON.stringify(sale)}`);

    // Count how often each letter appears
    const counts = {};
    for (const letter of "banana") {
        counts[letter] = (counts[letter] ?? 0) + 1;
    }
    lines.push(`banana: ${JSON.stringify(counts)}`);
    lines.push(`Same content, equal? ${({ a: 1 }) === ({ a: 1 })}`);

    document.getElementById("out").textContent = lines.join("\n");
</script>$k$, 103),
    ($k$Sets and Maps$k$, $k$Arrays and objects can do a lot, but two other collections are sometimes a better fit.

## Set: no doubles
A `Set` holds each value only once.

- `const tags = new Set(["css", "html", "css"]);` has two items.
- `tags.add("js")`, `tags.delete("css")` and `tags.has("html")`.
- `tags.size` is the number of items.
- `[...new Set(list)]` removes the doubles from an array.

Looking something up with `has()` stays fast, even with a hundred thousand items. `includes()` on an array gets slower.

## Map: pairs
A `Map` connects a key to a value, like an object does.

- `const ages = new Map([["Ana", 30]]);`
- `ages.set("Ben", 25)`, `ages.get("Ana")`, `ages.has("Ben")`.
- `for (const [name, age] of ages)` goes through it, in the order you added things.

## Map or object?
- A `Map` can have any key, also an object or an element of the page. An object turns keys into text.
- A `Map` knows its `size` and is made for adding and removing.
- An object is better for fixed names, and it works with JSON.

Objects in a `Set` count as different when they are separate objects, even with the same content.$k$, $k$<input id="tag" placeholder="Type a tag and press Enter">
<p id="tags"></p>
<pre id="out"></pre>

<script>
    const tags = new Set(["html", "css"]);

    function show() {
        document.getElementById("tags").textContent = `${tags.size} tags: ${[...tags].join(", ")}`;
    }
    show();

    document.getElementById("tag").addEventListener("keydown", event => {
        if (event.key !== "Enter" || !event.target.value.trim()) return;
        tags.add(event.target.value.trim().toLowerCase()); // a double is ignored
        event.target.value = "";
        show();
    });

    // Group words by their length
    const groups = new Map();
    for (const word of ["red", "blue", "pink", "tan", "green"]) {
        if (!groups.has(word.length)) groups.set(word.length, []);
        groups.get(word.length).push(word);
    }

    let text = "";
    for (const [length, words] of groups) text += `${length} letters: ${words.join(", ")}\n`;
    document.getElementById("out").textContent = text;
</script>$k$, 104),
    ($k$JSON$k$, $k$JSON is text that describes data. Programs use it to send data to each other, whatever language they are written in.

## What it looks like
It resembles a JavaScript object, with stricter rules:

- Names and text are always between double quotes.
- No comma after the last item, and no comments.
- Only text, numbers, `true`, `false`, `null`, arrays and objects.

## Back and forth
- `JSON.stringify(data)` makes text from data.
- `JSON.stringify(data, null, 2)` does it with line breaks, for people to read.
- `JSON.parse(text)` makes data from text.

## What gets lost
- Functions and `undefined` are left out.
- A `Date` becomes text. Use `new Date(text)` to get it back.
- A `Map` or `Set` becomes `{}`. Turn it into an array first.

## Broken text
`JSON.parse()` throws an error when the text isn't valid. Data from outside can always be broken, so put it in a `try`.

You meet JSON when you load data from a server, when you save something in localStorage, and in settings files such as `package.json`.$k$, $k$<textarea id="text" rows="6" cols="36">{
  "name": "Sana",
  "age": 30,
  "skills": ["HTML", "CSS"]
}</textarea>
<p><button id="parse">Read it</button></p>
<pre id="out"></pre>

<script>
    const out = document.getElementById("out");

    function read() {
        try {
            const data = JSON.parse(document.getElementById("text").value);
            out.textContent = `Name: ${data.name}\nSkills: ${data.skills?.length ?? 0}`;
        } catch (error) {
            out.textContent = `This is not valid JSON.\n${error.message}`;
        }
    }

    document.getElementById("parse").addEventListener("click", read);
    read();

    console.log(JSON.stringify({ when: new Date(), run: () => 1, nothing: undefined }));
</script>

<p>Remove a quote and press the button again.</p>$k$, 105),
    ($k$Event Bubbling and Delegation$k$, $k$When you click a button, the click doesn't stay there. It travels up through every parent, like a bubble in water.

## Bubbling
A click on a button inside a card also reaches the card, the body and the document. Each of them can have its own listener.

- `event.target` is the element that was really clicked.
- `event.currentTarget` is the element that has the listener.
- `event.stopPropagation()` stops the bubble. You rarely need it.
- `event.preventDefault()` is something else. It stops what the browser would normally do, like following a link.

## Delegation
Instead of a listener on each item, put one on the list. Then look at what was clicked:

- `const item = event.target.closest("li");`
- `if (!item) return;`

`closest()` searches upwards, so it also works when someone clicks an icon inside the item.

This has two advantages. Items that you add later work by themselves, and one listener is enough for a thousand rows.

## Useful options
- `{ once: true }` as the third value runs the listener a single time.
- `removeEventListener()` needs the same function again, so give that function a name.

A few events don't bubble, such as `focus`. Use `focusin` for those.$k$, $k$<p><input id="text" placeholder="New task"> <button id="add">Add</button></p>
<ul id="list">
    <li>Learn bubbling <button data-action="remove">Remove</button></li>
    <li>Use delegation <button data-action="remove">Remove</button></li>
</ul>
<p id="log"></p>

<script>
    const list = document.getElementById("list");

    // One listener for every button, also for the ones you add later
    list.addEventListener("click", event => {
        const item = event.target.closest("li");
        if (!item) return;

        document.getElementById("log").textContent = `You clicked: ${event.target.tagName}`;
        if (event.target.closest("[data-action='remove']")) item.remove();
        else item.style.textDecoration = item.style.textDecoration ? "" : "line-through";
    });

    document.getElementById("add").addEventListener("click", () => {
        const input = document.getElementById("text");
        if (!input.value.trim()) return;

        const item = document.createElement("li");
        const button = document.createElement("button");
        button.textContent = "Remove";
        button.dataset.action = "remove";
        item.append(`${input.value.trim()} `, button);
        list.append(item);
        input.value = "";
    });
</script>$k$, 106),
    ($k$Reading Forms$k$, $k$With JavaScript you can use what people fill in without loading a new page.

## The submit event
Listen on the form, not on the button. Then the Enter key works too.

- `form.addEventListener("submit", event => { ... })`
- `event.preventDefault();` stops the page from loading again.

The browser checks `required` and the other rules first. The event only comes when everything is valid.

## Reading all fields at once
- `const data = new FormData(form);` collects every field that has a `name`.
- `data.get("email")` is one value.
- `data.getAll("topic")` gives every checked box with that name.
- `Object.fromEntries(data)` makes an object of it. With several values for one name, only the last is kept.

A checkbox that isn't checked doesn't appear at all.

## While typing
- `input` runs with every change.
- `change` runs when the field is left, or when a choice is made.

## After sending
- Disable the button while you wait, so that nobody sends it twice.
- Say clearly whether it worked.
- `form.reset()` empties the form.
- When it fails, keep what the person typed.$k$, $k$<form id="order">
    <p><label>Name <input name="name" required></label></p>
    <p>
        <label><input type="checkbox" name="extra" value="cheese"> Cheese</label>
        <label><input type="checkbox" name="extra" value="olives"> Olives</label>
    </p>
    <p><label>Note <textarea name="note" maxlength="60"></textarea></label> <small id="left">60 left</small></p>
    <button type="button" id="send">Order</button>
</form>
<pre id="out"></pre>

<script>
    const form = document.getElementById("order");

    form.elements.note.addEventListener("input", event => {
        document.getElementById("left").textContent = `${60 - event.target.value.length} left`;
    });

    function readOrder() {
        const data = new FormData(form);
        return { ...Object.fromEntries(data), extra: data.getAll("extra") };
    }

    // This preview can't send forms, so the example uses a button.
    // On your own site: form.addEventListener("submit", event => { event.preventDefault(); ... })
    document.getElementById("send").addEventListener("click", () => {
        if (!form.reportValidity()) return;
        document.getElementById("out").textContent = JSON.stringify(readOrder(), null, 2);
        form.reset();
    });
</script>$k$, 107),
    ($k$Saving Data in the Browser$k$, $k$Reload the page, and all your variables are gone. `localStorage` remembers small things for the next visit.

## How to use it
- `localStorage.setItem("theme", "dark")` saves.
- `localStorage.getItem("theme")` reads. It gives `null` when there is nothing.
- `localStorage.removeItem("theme")` removes one.

It only stores text. For lists and objects, use `JSON.stringify()` when saving and `JSON.parse()` when reading.

`const list = JSON.parse(localStorage.getItem("list")) ?? [];` gives an empty list on the first visit.

## Good to know
- The data stays on this device, in this browser, for this website.
- There is room for about 5 MB.
- `sessionStorage` works the same way, but forgets everything when the tab closes.
- It can fail, for example in some private windows. Use `try` and let the page work without it.

## Never store secrets
Every script on the page can read it, and so can the person at the computer. No passwords or payment data.

## Cookies
Cookies are sent to the server with every request, so they are used for logins. For things that only the page needs, localStorage is easier.

The preview on this page isn't allowed to save anything, so the example falls back to a variable. In your own file it really remembers.$k$, $k$<p>Visits: <b id="visits"></b></p>
<label>Your note<br><textarea id="note" rows="3"></textarea></label>
<p id="status"></p>

<script>
    // Works with localStorage, and without it when the browser says no
    const memory = {};
    const store = {
        get(key) {
            try {
                return JSON.parse(localStorage.getItem(key));
            } catch {
                return memory[key] ?? null;
            }
        },
        set(key, value) {
            try {
                localStorage.setItem(key, JSON.stringify(value));
                return true;
            } catch {
                memory[key] = value;
                return false;
            }
        }
    };

    const visits = (store.get("visits") ?? 0) + 1;
    store.set("visits", visits);
    document.getElementById("visits").textContent = visits;

    const note = document.getElementById("note");
    note.value = store.get("note") ?? "";
    note.addEventListener("input", () => {
        const saved = store.set("note", note.value);
        document.getElementById("status").textContent = saved ? "Saved." : "Kept until you close this page.";
    });
</script>$k$, 108),
    ($k$Handling Errors$k$, $k$Some things go wrong even in perfect code: the network is down, or someone types nonsense. Good programs expect it.

## try, catch, finally
- `try { ... }` holds the code that could fail.
- `catch (error) { ... }` runs when it does. The rest of the `try` is skipped.
- `finally { ... }` always runs, for example to hide a loading message.

`error.name` is the kind, `error.message` the explanation.

## Your own errors
`throw new Error("The amount must be above zero.");` stops the function right there. The error moves up until a `catch` takes it. If nobody does, it ends up in the console.

You can make your own kind with a class: `class ValidationError extends Error {}`. Then `error instanceof ValidationError` tells you which one it is.

## Rules of thumb
- Catch an error where you can do something about it, such as showing a message.
- Never write an empty `catch`. You hide the problem from yourself.
- If you don't know the error, pass it on with `throw error;`.
- Show people what they can do. "Check your connection and try again" is better than "Error 0x80".

Not everything needs a `try`. If a name can be empty, a simple `if` is clearer.$k$, $k$<label>Split $100 between <input id="people" value="4" size="4"> people</label>
<button id="go">Calculate</button>
<p id="out" role="status"></p>

<script>
    class ValidationError extends Error {}

    function split(amount, people) {
        if (!Number.isInteger(people)) throw new ValidationError("Please enter a whole number.");
        if (people < 1) throw new ValidationError("There must be at least one person.");
        return amount / people;
    }

    document.getElementById("go").addEventListener("click", () => {
        const button = document.getElementById("go");
        const out = document.getElementById("out");
        button.disabled = true;

        try {
            const people = Number(document.getElementById("people").value);
            out.textContent = `Everyone pays $${split(100, people).toFixed(2)}.`;
        } catch (error) {
            if (!(error instanceof ValidationError)) throw error; // a real bug
            out.textContent = error.message;
        } finally {
            button.disabled = false; // runs in both cases
        }
    });
</script>$k$, 109),
    ($k$Regular Expressions$k$, $k$A regular expression describes a pattern in text: five digits, a word at the start, anything between quotes. It stands between two slashes.

## Building blocks
- `\d` is a digit, `\w` a letter, digit or underscore, `\s` a space.
- `[abc]` is one of these, `[a-z]` a range, and `[^abc]` anything else.
- `.` is any character.
- `^` is the start and `$` the end.
- `a|b` is one or the other.

## How many
- `+` is one or more, `*` zero or more, and `?` zero or one.
- `{3}` is exactly three and `{2,4}` two to four.

## Using one
- `/^\d{5}$/.test(zip)` gives true or false.
- `text.match(/\d+/g)` gives all matches. The `g` means everywhere, and `i` ignores capitals.
- `text.replace(/\s+/g, " ")` turns every run of spaces into one.

## Groups
Round brackets remember a part. `/(?<day>\d+)-(?<month>\d+)/` gives them names, and you read them with `match.groups.day`.

## Don't overdo it
Put a `\` before a character with a special meaning, as in `\.`. For simple questions, `includes()` is easier to read. And checking every possible email address with a pattern isn't realistic: look for an `@`, then send a confirmation.$k$, $k$<p><label>Pattern <input id="pattern" value="\d+"></label></p>
<p><label>Text<br><textarea id="text" rows="3" cols="36">Order 66 has 12 eggs and 3 pans.</textarea></label></p>
<p id="out"></p>

<script>
    const pattern = document.getElementById("pattern");
    const text = document.getElementById("text");
    const out = document.getElementById("out");

    function update() {
        try {
            const matches = text.value.match(new RegExp(pattern.value, "g")) ?? [];
            out.textContent = `${matches.length} found: ${matches.join(" | ")}`;
        } catch {
            out.textContent = "This pattern is not finished yet.";
        }
    }

    pattern.addEventListener("input", update);
    text.addEventListener("input", update);
    update();

    const { day, month } = "24-12".match(/(?<day>\d+)-(?<month>\d+)/).groups;
    console.log(`Day ${day}, month ${month}`);
</script>

<p>Try <code>[aeiou]</code> or <code>\b\w{3}\b</code>.</p>$k$, 111),
    ($k$Closures$k$, $k$A function remembers the variables from the place where it was made, even when that place has long finished. This is called a closure.

## An example
`makeCounter()` has a variable `count` and returns a function that adds one to it. After the call, `makeCounter` is done, but the returned function still has `count`.

- Each call of `makeCounter()` makes a new `count`.
- Nobody else can reach it, so it is private.

## What it is good for
- Private data, like in the counter.
- Functions with a setting built in, such as `multiplyBy(3)`.
- Remembering results. A cache saves earlier answers and gives them back at once.
- Event listeners, which use variables from the code around them all the time.

## A well-known trap
With `var` in a loop, all the functions share one variable and see its last value. With `let`, every round gets its own. This is one more reason to use `let`.

## Live, not a copy
A closure keeps the variable itself, not the value of that moment. When the variable changes later, the function sees the new value.

You don't have to do anything special for it. Every function in JavaScript is a closure.$k$, $k$<button id="a">Counter A: 0</button>
<button id="b">Counter B: 0</button>
<pre id="out"></pre>

<script>
    function makeCounter() {
        let count = 0; // only the inner function can reach it
        return () => ++count;
    }

    for (const id of ["a", "b"]) {
        const button = document.getElementById(id);
        const next = makeCounter(); // each button has its own count
        button.addEventListener("click", () => {
            button.textContent = `Counter ${id.toUpperCase()}: ${next()}`;
        });
    }

    // A cache that remembers earlier answers
    function remember(work) {
        const cache = new Map();
        return n => {
            if (cache.has(n)) return `${cache.get(n)} (from the cache)`;
            cache.set(n, work(n));
            return cache.get(n);
        };
    }

    const square = remember(n => n * n);
    const withVar = [];
    for (var i = 0; i < 3; i++) withVar.push(() => i);
    const withLet = [];
    for (let j = 0; j < 3; j++) withLet.push(() => j);

    document.getElementById("out").textContent = [
        square(12),
        square(12),
        `var: ${withVar.map(f => f())}`,
        `let: ${withLet.map(f => f())}`
    ].join("\n");
</script>$k$, 200),
    ($k$Understanding this$k$, $k$`this` is a word that gets its meaning when a function is called, not when it is written. Look at the call to know what it is.

## The rules
- `user.greet()` makes `this` the object before the dot, so `user`.
- `greet()` on its own makes it `undefined` in strict code, and the window in old code.
- `new User()` makes it the new object.
- `greet.call(user)` sets it yourself.
- In a normal listener, it is the element that has the listener.

## Losing it
`const greet = user.greet; greet();` fails, because the dot is gone. The same happens in `setTimeout(user.greet, 1000)`. There are two ways to fix it:

- `setTimeout(() => user.greet(), 1000)` keeps the dot.
- `user.greet.bind(user)` makes a new function that is tied to the object.

## Arrow functions
An arrow function has no `this` of its own. It takes the one from the code around it. That makes it:

- Ideal inside a method, for `map()` or a timer.
- Wrong as a method of an object, because it then misses the object.

## Do you need it?
In classes, yes. In many other cases a normal parameter is clearer. In a listener you can use `event.currentTarget` instead.$k$, $k$<button id="run">Run</button>
<pre id="out"></pre>

<script>
    "use strict";
    const log = text => { document.getElementById("out").textContent += `${text}\n`; };

    const team = {
        name: "Owls",
        players: ["Ana", "Ben"],
        hello() { return `We are the ${this?.name}`; },
        list() {
            // The arrow function uses the "this" of list()
            return this.players.map(player => `${player} plays for the ${this.name}`);
        }
    };

    document.getElementById("run").addEventListener("click", () => {
        document.getElementById("out").textContent = "";

        log(team.hello());

        const lost = team.hello;
        log(`${lost()}  <- the dot is gone`);

        const tied = team.hello.bind(team);
        log(tied());

        log(lost.call({ name: "Foxes" }));
        log(team.list().join("\n"));
    });
</script>$k$, 201),
    ($k$Classes$k$, $k$A class is a plan for making objects of the same kind. Every player in a game, for example, has a name and points, and can score.

## The parts
- `class Player { ... }` is the plan. The name starts with a capital letter.
- `constructor(name)` runs when you make one, and fills it.
- `score() { ... }` is a method that every player has.
- `new Player("Ana")` makes an object.

Inside the class, `this` is the object you are working with.

## Extras
- `points = 0;` directly in the class is a field with a start value.
- `#secret = 1;` is private. Outside the class, using it is an error.
- `get level() { ... }` lets you read `player.level` without brackets, though it is calculated.
- `set name(value) { ... }` can check a value before it is stored.
- `static create() { ... }` belongs to the class itself: `Player.create()`.

## Class or object?
Use a class when you need many objects with the same behavior, and above all when they guard their own data. For a single object with settings, `{ }` is enough. For data from a server that you only show, you don't need a class either.$k$, $k$<div id="accounts"></div>

<script>
    class Account {
        #balance = 0; // nobody outside can change it directly

        constructor(owner) {
            this.owner = owner;
        }

        get balance() {
            return `$${this.#balance.toFixed(2)}`;
        }

        deposit(amount) {
            if (amount <= 0) throw new Error("The amount must be above zero.");
            this.#balance += amount;
        }

        static withGift(owner) {
            const account = new Account(owner);
            account.deposit(10);
            return account;
        }
    }

    for (const account of [new Account("Ana"), Account.withGift("Ben")]) {
        const button = document.createElement("button");
        const show = () => { button.textContent = `${account.owner}: ${account.balance} (add $5)`; };
        button.addEventListener("click", () => { account.deposit(5); show(); });
        show();
        document.getElementById("accounts").append(button, " ");
    }
</script>$k$, 202),
    ($k$Inheritance and Composition$k$, $k$A class can build on another one, so that you don't write the same code twice.

## extends and super
- `class Dog extends Animal` takes over all the methods of `Animal`.
- A method with the same name replaces the old one.
- `super.speak()` calls the version of the parent.
- `super(name)` calls the constructor of the parent. It must come before you use `this`.

`dog instanceof Animal` is then true as well.

## Different animals, same call
A loop can call `speak()` on every animal without knowing which kind it is. Each one answers in its own way. This is called polymorphism, and it replaces long rows of `if`.

## Not too deep
Inheritance means "is a": a dog is an animal. With more than two levels, a small change at the top can break something far below.

## Composition
Often "has a" is the better question. A robot has an engine, and a game figure has a position. Put one object inside another, or add small functions together:

- `const canSwim = state => ({ swim: () => ... });`
- `const duck = { ...canSwim(state), ...canFly(state) };`

You pick the parts that you need. Try composition first, and use `extends` when something really is a special kind of the other.$k$, $k$<pre id="out"></pre>

<script>
    class Animal {
        constructor(name) { this.name = name; }
        speak() { return `${this.name} makes a sound`; }
    }

    class Dog extends Animal {
        speak() { return `${this.name} barks`; }
    }

    class Puppy extends Dog {
        constructor(name, weeks) {
            super(name); // first the parent
            this.weeks = weeks;
        }
        speak() { return `${super.speak()} softly, at ${this.weeks} weeks`; }
    }

    const lines = [new Animal("Nemo"), new Dog("Rex"), new Puppy("Bo", 9)].map(animal => animal.speak());

    // Composition: put together only what you need
    const canSwim = state => ({ swim: () => `${state.name} swims` });
    const canFly = state => ({ fly: () => `${state.name} flies` });

    function makeDuck(name) {
        const state = { name };
        return { ...canSwim(state), ...canFly(state) };
    }

    const duck = makeDuck("Daffy");
    lines.push(duck.swim(), duck.fly());

    document.getElementById("out").textContent = lines.join("\n");
</script>$k$, 203),
    ($k$Prototypes$k$, $k$Where does `[1, 2].map` come from? You never put a `map` in your array. The answer is the prototype, the mechanism underneath classes.

## The chain
Every object has a link to another object, its prototype. When a property isn't found, JavaScript looks there, then in the prototype of that one, and so on until `null`.

- `[1, 2]` links to `Array.prototype`, which has `map`, `filter` and the rest.
- `Array.prototype` links to `Object.prototype`, which has `toString`.

That is how a thousand arrays share one `map`.

## Classes use it
The methods of a class are stored on `Player.prototype`, and every player links to it. `extends` links one prototype to the next. Classes are a nicer way to write something that was always there.

## Looking at it
- `Object.getPrototypeOf(value)` gives the prototype.
- `Object.hasOwn(user, "name")` says whether the object itself has it.
- `Object.create(parent)` makes an object with that prototype.

## Hands off
Don't add methods to `Array.prototype` or `Object.prototype`. They show up in all the code on the page, and they can clash with a future version of JavaScript. Write a normal function.

You will rarely write prototypes yourself. But they explain many error messages, and it is a favorite question in job interviews.$k$, $k$<pre id="out"></pre>

<script>
    const lines = [];

    function chain(value) {
        const names = [];
        let current = Object.getPrototypeOf(value);
        while (current) {
            names.push(current.constructor.name);
            current = Object.getPrototypeOf(current);
        }
        return [...names, "null"].join(" -> ");
    }

    class Animal { speak() { return "..."; } }
    class Dog extends Animal { bark() { return "Woof"; } }
    const rex = new Dog();
    rex.name = "Rex";

    lines.push(`an array:    ${chain([])}`);
    lines.push(`a function:  ${chain(() => {})}`);
    lines.push(`a dog:       ${chain(rex)}`);
    lines.push(`a paragraph: ${chain(document.createElement("p"))}`);
    lines.push("");
    lines.push(`name is on rex itself: ${Object.hasOwn(rex, "name")}`);
    lines.push(`bark is on rex itself: ${Object.hasOwn(rex, "bark")}`);
    lines.push(`two dogs share bark:   ${new Dog().bark === rex.bark}`);

    document.getElementById("out").textContent = lines.join("\n");
</script>$k$, 204),
    ($k$Modules$k$, $k$One file of a thousand lines is hard to work in. Modules split your code into files that say exactly what they share.

## Sharing and using
In `math.js`:

- `export const add = (a, b) => a + b;`
- `export default function main() { ... }` for the most important thing, once per file.

In `app.js`:

- `import { add } from "./math.js";`
- `import { add as plus } from "./math.js";` gives it another name.
- `import main from "./math.js";` takes the default one, without curly brackets.

On the page: `<script type="module" src="app.js"></script>`. In the browser, the path needs `./` and the `.js` at the end.

## What is different
- Variables stay inside the file. Nothing becomes global by accident.
- Modules are always strict, and they wait until the HTML is ready.
- A module runs once, however many files import it.
- They need a web server. Opening the file directly from your disk gives an error.

## Loading later
`const { draw } = await import("./chart.js");` loads a file only when you need it, for example after a click. The page then starts faster.

## How to split
Put things together that change together, and give each file one subject.$k$, $k$<p id="out">Loading...</p>
<button id="later">Load the second module</button>

<script type="module">
    // Normally this would be a file called math.js. Here it is a piece
    // of text with an address, so the example fits on one page.
    const file = code => `data:text/javascript,${encodeURIComponent(code)}`;

    const math = file(`
        export const add = (a, b) => a + b;
        export default function describe(n) { return "The answer is " + n; }
    `);

    const { add, default: describe } = await import(math);
    document.getElementById("out").textContent = describe(add(20, 22));

    document.getElementById("later").addEventListener("click", async () => {
        const { message } = await import(file(`export const message = "Loaded after your click.";`));
        document.getElementById("out").textContent = message;
    });
</script>$k$, 205),
    ($k$Iterators and Generators$k$, $k$Why does `for...of` work with arrays, strings, sets and maps? They all follow the same agreement, and your own objects can join in.

## The agreement
- Something is iterable when it has a method called `[Symbol.iterator]`.
- That method returns an object with `next()`.
- Each call of `next()` gives `{ value, done }`.

`for...of`, the three dots, destructuring and `Array.from()` all use it.

## Generators
Writing this by hand is a lot of work. A generator does it for you:

- `function* count() { yield 1; yield 2; }` has a star.
- `yield` gives a value and pauses the function.
- The next call goes on from exactly that place.

## Lazy
A generator only calculates a value when someone asks for it. You can therefore write an endless one, such as all even numbers, and take the first ten. Don't use the three dots on an endless one, because that never stops.

## Where you meet them
- Handing out ids: one, two, three.
- Going through a large list in small parts.
- Your own objects that should work in a loop.

Newer browsers can also call `take()`, `map()` and `filter()` directly on a generator.$k$, $k$<button id="next">Next Fibonacci number</button>
<p id="numbers"></p>
<pre id="out"></pre>

<script>
    function* fibonacci() {
        let [a, b] = [0, 1];
        while (true) { // endless, but it pauses at every yield
            yield a;
            [a, b] = [b, a + b];
        }
    }

    const numbers = fibonacci();
    document.getElementById("next").addEventListener("click", () => {
        document.getElementById("numbers").textContent += `${numbers.next().value} `;
    });

    // An object of your own that works in for...of
    const week = {
        days: ["Mon", "Tue", "Wed", "Thu", "Fri"],
        *[Symbol.iterator]() {
            for (const day of this.days) yield day;
        }
    };

    function* take(count, source) {
        for (const value of source) {
            if (count-- <= 0) return;
            yield value;
        }
    }

    document.getElementById("out").textContent = [
        `The week: ${[...week].join(", ")}`,
        `First ten: ${[...take(10, fibonacci())].join(", ")}`
    ].join("\n");
</script>$k$, 206),
    ($k$Recursion$k$, $k$A function may call itself. That sounds odd, but it is the simplest way to handle things that contain smaller versions of themselves.

## Two parts
- The stop: the smallest case, with an answer you know at once.
- The step: make the problem smaller and call yourself again.

The factorial of 5 is 5 times the factorial of 4, and so on down to 1.

Without a stop, the function goes on until you get "Maximum call stack size exceeded".

## Where it shines
- Folders that contain folders.
- Comments with replies that have replies.
- Menus with submenus.
- The elements of a page, which are a tree as well.

With a loop you would need to know how deep it goes. With recursion that doesn't matter.

## Or a loop?
For a simple row of numbers, a loop is clearer and faster. Every call uses a bit of memory, and after some ten thousand levels it is full.

## Doing things twice
A simple recursive Fibonacci calculates the same numbers again and again, and 40 already takes noticeable time. Save earlier answers in a `Map` and it is immediate.

When you write one, trust it. Assume that the call for the smaller part works, and only think about this one step.$k$, $k$<div id="tree"></div>
<p id="total"></p>

<script>
    const folder = {
        name: "project",
        children: [
            { name: "index.html", size: 4 },
            { name: "css", children: [{ name: "style.css", size: 12 }] },
            { name: "images", children: [
                { name: "logo.svg", size: 2 },
                { name: "photos", children: [{ name: "cat.jpg", size: 240 }, { name: "dog.jpg", size: 310 }] }
            ] }
        ]
    };

    // The size of a folder is the size of everything in it
    function sizeOf(item) {
        if (!item.children) return item.size; // the stop
        return item.children.reduce((sum, child) => sum + sizeOf(child), 0); // the step
    }

    function draw(item) {
        const list = document.createElement("ul");
        const line = document.createElement("li");
        line.textContent = `${item.name} (${sizeOf(item)} KB)`;
        for (const child of item.children ?? []) line.append(draw(child));
        list.append(line);
        return list;
    }

    document.getElementById("tree").append(draw(folder));
    const factorial = n => (n <= 1 ? 1 : n * factorial(n - 1));
    document.getElementById("total").textContent = `5! = ${factorial(5)}`;
</script>$k$, 207),
    ($k$Loading Data with Fetch$k$, $k$With `fetch()` a page gets data from a server without loading again. Weather, search results and chat messages all come in this way.

## Getting data
- `const response = await fetch("/api/users");`
- `if (!response.ok) throw new Error("Status " + response.status);`
- `const users = await response.json();`

You wait twice: first for the answer itself, then for its content. The second line matters, because `fetch()` doesn't see a 404 or 500 as an error.

## Sending data
Give a second value with the details:

- `method: "POST"`
- `headers: { "Content-Type": "application/json" }`
- `body: JSON.stringify({ name: "Ana" })`

The usual methods are GET to read, POST to add, PUT or PATCH to change and DELETE to remove.

## Three states
Every request has three moments, and your page should show all of them: loading, finished and failed. An empty screen without any message is the worst of the three.

## Another website
A browser only lets you read data from another site when that site allows it. The rule is called CORS. You see it as an error in the console, and only the owner of that server can change it.

Never put a secret key in the code of a page. Everyone can read it.$k$, $k$<button id="load">Load users</button>
<button id="fail">Load something that is missing</button>
<p id="status" role="status"></p>
<ul id="list"></ul>

<script>
    // A small pretend server, so that this example works without internet.
    // Delete this function to use the real fetch.
    async function fetch(url) {
        await new Promise(resolve => setTimeout(resolve, 700));
        if (url !== "/api/users") return new Response("", { status: 404 });
        return new Response(JSON.stringify([{ name: "Ana" }, { name: "Ben" }]));
    }

    async function load(url) {
        const status = document.getElementById("status");
        const list = document.getElementById("list");
        list.innerHTML = "";
        status.textContent = "Loading...";

        try {
            const response = await fetch(url);
            if (!response.ok) throw new Error(`The server answered ${response.status}.`);

            const users = await response.json();
            for (const user of users) {
                const item = document.createElement("li");
                item.textContent = user.name;
                list.append(item);
            }
            status.textContent = `${users.length} users`;
        } catch (error) {
            status.textContent = `Could not load the users. ${error.message}`;
        }
    }

    document.getElementById("load").addEventListener("click", () => load("/api/users"));
    document.getElementById("fail").addEventListener("click", () => load("/api/nothing"));
</script>$k$, 211),
    ($k$Advanced Async Patterns$k$, $k$One request is easy. Real pages have several at the same time, and people who change their mind halfway.

## Several at once
Three times `await` in a row waits for each one in turn. If they don't need each other, start them together:

- `Promise.all([a, b])` waits for all of them and fails as soon as one does.
- `Promise.allSettled([a, b])` waits for all and tells you for each whether it worked.
- `Promise.race([a, b])` takes the first one to finish, good or bad.
- `Promise.any([a, b])` takes the first one that works.

## Stopping
An `AbortController` cancels a request:

- `const controller = new AbortController();`
- `fetch(url, { signal: controller.signal })`
- `controller.abort();`

`AbortSignal.timeout(5000)` does it by itself after five seconds.

## The answer that comes too late
Someone types "ca" and then "cat". The answer for "ca" can arrive last and replace the right one. Cancel the old request, or check whether the answer still belongs to the last question.

## Trying again
When the network is weak, try two or three times and wait a little longer each time. Only do this for reading. Sending an order twice is a bad idea.

## Waiting in a loop
`forEach()` doesn't wait for `await`. Use `for...of` for one after another, or `Promise.all(list.map(...))` for all at once.$k$, $k$<button id="row">One by one</button>
<button id="together">All together</button>
<button id="cancel">Start and cancel</button>
<pre id="out"></pre>

<script>
    const out = document.getElementById("out");

    // Pretends to load something. It can be cancelled with a signal.
    const load = (name, ms, signal) => new Promise((resolve, reject) => {
        const timer = setTimeout(() => resolve(name), ms);
        signal?.addEventListener("abort", () => {
            clearTimeout(timer);
            reject(new Error("cancelled"));
        });
    });

    async function measure(title, work) {
        out.textContent = "Busy...";
        const start = performance.now();
        let result;
        try {
            result = await work();
        } catch (error) {
            result = `stopped: ${error.message}`;
        }
        out.textContent = `${title}: ${result}\n${Math.round(performance.now() - start)} ms`;
    }

    document.getElementById("row").addEventListener("click", () => measure("One by one", async () => {
        const names = [];
        for (const name of ["user", "posts", "photos"]) names.push(await load(name, 500));
        return names.join(", ");
    }));

    document.getElementById("together").addEventListener("click", () => measure("Together", async () => {
        const names = await Promise.all(["user", "posts", "photos"].map(name => load(name, 500)));
        return names.join(", ");
    }));

    document.getElementById("cancel").addEventListener("click", () => measure("Cancelled", () => {
        const controller = new AbortController();
        setTimeout(() => controller.abort(), 300);
        return load("a large file", 5000, controller.signal);
    }));
</script>$k$, 212),
    ($k$The Event Loop$k$, $k$JavaScript does one thing at a time. Still, a page can load data, play an animation and react to clicks. The event loop makes that possible.

## How it works
- The call stack is what runs now. Only one function at a time.
- The browser does the waiting: timers, network, clicks.
- When something is ready, its callback joins a queue.
- As soon as the stack is empty, the event loop takes the next one from the queue.

So `setTimeout(work, 0)` means "as soon as you are done", not "now".

## Two queues
- Microtasks: everything after `await`, and `.then()`. These go first, all of them.
- Tasks: timers, clicks and the like. One per round.

The order is therefore: normal code, then promises, then timers.

## A frozen page
As long as your code runs, the browser can't draw or react to clicks. A loop of three seconds is three seconds of a dead page. This helps:

- Cut the work into parts and let the browser breathe in between, with `await new Promise(r => setTimeout(r))`.
- Move heavy calculations to a Web Worker.

`await` alone doesn't make heavy work lighter. It only helps when you are waiting for something else.$k$, $k$<button id="order">What is the order?</button>
<button id="block">Block for 2 seconds</button>
<button id="parts">Same work in parts</button>
<progress id="bar" max="40" value="0"></progress>
<pre id="out"></pre>

<script>
    const out = document.getElementById("out");
    const log = text => { out.textContent += `${text}\n`; };
    const busy = ms => { const end = performance.now() + ms; while (performance.now() < end); };

    document.getElementById("order").addEventListener("click", () => {
        out.textContent = "";
        log("1. normal code");
        setTimeout(() => log("4. timer"), 0);
        Promise.resolve().then(() => log("3. promise"));
        log("2. more normal code");
    });

    const bar = document.getElementById("bar");

    document.getElementById("block").addEventListener("click", () => {
        bar.value = 0;
        for (let i = 1; i <= 40; i++) { busy(50); bar.value = i; } // you only see the end
    });

    document.getElementById("parts").addEventListener("click", async () => {
        for (let i = 1; i <= 40; i++) {
            busy(50);
            bar.value = i;
            await new Promise(resolve => setTimeout(resolve)); // the browser can draw now
        }
    });
</script>$k$, 213),
    ($k$Debounce and Throttle$k$, $k$Some events come very often. While you scroll or type, dozens can arrive every second. You rarely want to do heavy work for each of them.

## Debounce: wait for a pause
The function runs only when nothing has happened for a while. Every new event starts the waiting again.

Use it for:

- Searching while someone types.
- Saving automatically.
- Work after the window has changed size.

## Throttle: at most once per period
The function runs right away, and then at most once every so many milliseconds.

Use it for:

- Following the scroll position.
- Moving something along with the mouse.

## How they work
Both are a function that returns another function. The timer or the time of the last call lives in the closure, so every debounced function has its own.

## Which time?
- About 300 ms for a search box. Shorter sends too much, longer feels slow.
- 100 ms or less for something you see moving.

## Maybe you need neither
- To draw something, use `requestAnimationFrame()`.
- To know when an element comes into view, use an `IntersectionObserver`, not the scroll event.$k$, $k$<input id="text" placeholder="Type quickly here">
<div id="area" style="height: 90px; margin: 12px 0; background: #efe9ff; display: grid; place-items: center; border-radius: 12px">Move the mouse here</div>
<pre id="out"></pre>

<script>
    function debounce(action, ms) {
        let timer;
        return (...values) => {
            clearTimeout(timer);
            timer = setTimeout(() => action(...values), ms);
        };
    }

    function throttle(action, ms) {
        let last = 0;
        return (...values) => {
            if (Date.now() - last < ms) return;
            last = Date.now();
            action(...values);
        };
    }

    const counts = { typed: 0, searched: 0, moved: 0, handled: 0 };
    const add = name => {
        counts[name]++;
        document.getElementById("out").textContent =
            `Typed ${counts.typed} times, searched ${counts.searched} times\n` +
            `Moved ${counts.moved} times, handled ${counts.handled} times`;
    };

    const search = debounce(() => add("searched"), 300);
    document.getElementById("text").addEventListener("input", () => { add("typed"); search(); });

    const follow = throttle(() => add("handled"), 200);
    document.getElementById("area").addEventListener("mousemove", () => { add("moved"); follow(); });
</script>$k$, 214),
    ($k$Watching the Page with Observers$k$, $k$The browser can tell you when something on the page changes. That is much lighter than checking all the time yourself.

## IntersectionObserver
It reports when an element comes into view or leaves it.

- `const observer = new IntersectionObserver(entries => { ... });`
- `observer.observe(element);`
- `entry.isIntersecting` says whether it is visible.
- `observer.unobserve(entry.target);` stops watching once you are done.

Options:

- `threshold: 0.5` waits until half of it is visible.
- `rootMargin: "200px"` reports early, so that you can already load things.

Typical uses are loading more items at the end of a list, letting parts fade in, and marking the current chapter in a menu.

## ResizeObserver
It reports when an element changes size, whatever the reason. Charts and canvases use it to draw themselves again. For styles alone, a container query is simpler.

## MutationObserver
It reports when elements or attributes are added, changed or removed. Useful when another script changes the page. For your own code you don't need it, because you know when you change something.

The callback always gets a list, because several things can change at once.$k$, $k$<style>
    .box { height: 150px; overflow: hidden auto; border: 1px solid #ccc; border-radius: 12px; padding: 10px; }
    .item { padding: 14px; margin: 8px 0; border-radius: 10px; background: #bff0da; opacity: 0; transform: translateX(40px); transition: 0.4s; }
    .item.seen { opacity: 1; transform: none; }
    textarea { margin-top: 12px; }
</style>

<div class="box" id="box"><div id="items"></div><p id="end">Loading more...</p></div>
<textarea id="area">Drag my corner</textarea> <span id="size"></span>

<script>
    const box = document.getElementById("box");
    let count = 0;

    const reveal = new IntersectionObserver(entries => {
        for (const entry of entries) {
            if (!entry.isIntersecting) continue;
            entry.target.classList.add("seen");
            reveal.unobserve(entry.target); // once is enough
        }
    }, { root: box, threshold: 0.3 });

    function addItems() {
        for (let i = 0; i < 5; i++) {
            const item = document.createElement("div");
            item.className = "item";
            item.textContent = `Item ${++count}`;
            document.getElementById("items").append(item);
            reveal.observe(item);
        }
    }
    addItems();

    // The end comes into view: add more, up to 30
    new IntersectionObserver(([entry]) => {
        if (entry.isIntersecting && count < 30) addItems();
        if (count >= 30) document.getElementById("end").textContent = "That was everything.";
    }, { root: box }).observe(document.getElementById("end"));

    new ResizeObserver(([entry]) => {
        const { width, height } = entry.contentRect;
        document.getElementById("size").textContent = `${Math.round(width)} x ${Math.round(height)}`;
    }).observe(document.getElementById("area"));
</script>$k$, 215),
    ($k$Web Workers$k$, $k$Heavy calculations freeze the page, because JavaScript does one thing at a time. A Web Worker is a second place where code can run, next to the page.

## How it works
- `const worker = new Worker("worker.js");` starts one.
- `worker.postMessage(data);` sends something to it.
- `worker.onmessage = event => { ... event.data ... };` receives the answer.
- In the worker, `self.onmessage` and `self.postMessage()` do the same from the other side.
- `worker.terminate();` stops it.

## Separate worlds
A worker can't reach the page. It has no `document` and no `window`, and it shares no variables with you. Everything goes through messages, and the data is copied.

It does have `fetch()`, timers and most of the rest of JavaScript.

## When to use it
- Searching or sorting very large lists.
- Editing images.
- Calculations that take longer than about 50 milliseconds.

Starting one takes time as well, so for small work it is slower. Keep one worker and use it more than once.

The Beeline game on Koderz runs your program in a worker. If you write an endless loop, the game stops the worker, and the page never notices.$k$, $k$<div class="dot"></div>
<style>
    .dot { width: 30px; height: 30px; border-radius: 50%; background: #7a5cff; position: relative; animation: move 1.2s infinite alternate linear; }
    @keyframes move { to { left: 200px; } }
</style>

<p>
    <button id="page">Count on the page</button>
    <button id="worker">Count in a worker</button>
    <button id="click">Clicks: 0</button>
</p>
<p id="out">Try to click the last button while it is counting.</p>

<script>
    // Counts prime numbers in a slow way, on purpose
    function countPrimes(limit) {
        let found = 0;
        for (let n = 2; n < limit; n++) {
            let prime = true;
            for (let i = 2; i < n; i++) if (n % i === 0) { prime = false; break; }
            if (prime) found++;
        }
        return found;
    }

    const out = document.getElementById("out");
    const LIMIT = 80000;

    document.getElementById("page").addEventListener("click", () => {
        out.textContent = `On the page: ${countPrimes(LIMIT)} primes. Did you notice the freeze?`;
    });

    // Normally this is a separate file. Here the code becomes a file in memory.
    const code = `${countPrimes}; self.onmessage = event => self.postMessage(countPrimes(event.data));`;
    const worker = new Worker(URL.createObjectURL(new Blob([code], { type: "text/javascript" })));
    worker.onmessage = event => { out.textContent = `In the worker: ${event.data} primes. The page kept working.`; };

    document.getElementById("worker").addEventListener("click", () => {
        out.textContent = "Counting...";
        worker.postMessage(LIMIT);
    });

    let clicks = 0;
    document.getElementById("click").addEventListener("click", event => {
        event.target.textContent = `Clicks: ${++clicks}`;
    });
</script>$k$, 216),
    ($k$Writing Safe Code$k$, $k$Attackers use the same browser as everyone else. A few habits keep most problems out of your pages.

## Cross-site scripting (XSS)
This is the most common mistake on the web. Someone types HTML where you expect a name, and your page runs it for every visitor.

- Dangerous: `element.innerHTML = name;`
- Safe: `element.textContent = name;`

With `<img src="x" onerror="...">` no `<script>` is needed, so filtering out that one word doesn't help. If you really need HTML from users, use a well-tested library such as DOMPurify.

Be careful with links as well. An address can start with `javascript:`. Check that it begins with `https://`.

## The browser is not yours
- Visitors can change every value and skip every check on your page.
- Prices, permissions and scores must be checked on the server.
- Hiding a button is not protection.

## Secrets
Everything you send to the browser can be read: code, keys and comments. Secret keys belong on the server, in a file that isn't shared.

## Good habits
- Never use `eval()` on text from others.
- Load libraries only from places you trust, and keep them up to date.
- Let an existing service handle logins. Never store passwords yourself as plain text.
- Ask yourself with every input: what if someone does this on purpose?$k$, $k$<label>Your name
    <input id="name" size="46" value="&lt;img src=x onerror=&quot;this.replaceWith('I ran code!')&quot;&gt;">
</label>
<p><button id="show">Show it in both ways</button></p>

<p>innerHTML: <span id="unsafe"></span></p>
<p>textContent: <span id="safe"></span></p>
<p id="link"></p>

<script>
    document.getElementById("show").addEventListener("click", () => {
        const name = document.getElementById("name").value;
        document.getElementById("unsafe").innerHTML = name;  // runs the attack
        document.getElementById("safe").textContent = name;  // only shows text
    });

    function isSafeLink(address) {
        try {
            return ["http:", "https:"].includes(new URL(address).protocol);
        } catch {
            return false; // not an address at all
        }
    }

    document.getElementById("link").textContent = [
        "https://example.com",
        "javascript:alert(1)"
    ].map(address => `${address} is ${isSafeLink(address) ? "fine" : "refused"}`).join(", ");
</script>$k$, 217),
    ($k$State and Render$k$, $k$When a page grows, it gets hard to keep everything in step: the list, the counter, the button. There is a simple pattern for it, and React and Vue are built on the same idea.

## One source
Keep all data in one place, the state. The page is only a picture of it.

- `const state = { items: [], filter: "all" };`
- `render()` draws the page from the state.
- An event changes the state and then calls `render()`.

Never read data back from the page. The number in the corner isn't the truth, `state.items.length` is.

## Why it works
Without it, every button has to update every other part, and you always forget one. With it, there is one way: change, then draw.

## Calculate what you can
Don't store the total or the filtered list. Calculate them in `render()`, and they can never be wrong.

## Safe changes
Put each change in a small function with a clear name, such as `addItem()` or `setFilter()`. You then see at once what can happen on the page, and each one is easy to test.

## The limits
Drawing everything again is fine for a few hundred elements. But anything inside the part that you redraw loses its focus, so keep input fields outside it. Frameworks solve this by changing only what is different.$k$, $k$<p>
    <button data-filter="all">All</button>
    <button data-filter="open">Open</button>
    <button data-filter="done">Done</button>
</p>
<ul id="list"></ul>
<p id="summary"></p>

<script>
    const state = {
        filter: "all",
        tasks: [
            { id: 1, text: "Learn closures", done: true },
            { id: 2, text: "Learn classes", done: false },
            { id: 3, text: "Build something", done: false }
        ]
    };

    // Every change goes through here
    function update(change) {
        Object.assign(state, change);
        render();
    }

    const toggle = id => update({
        tasks: state.tasks.map(task => (task.id === id ? { ...task, done: !task.done } : task))
    });

    function render() {
        const visible = state.tasks.filter(task =>
            state.filter === "all" || task.done === (state.filter === "done"));

        document.getElementById("list").replaceChildren(...visible.map(task => {
            const item = document.createElement("li");
            const button = document.createElement("button");
            button.textContent = `${task.done ? "✓" : "○"} ${task.text}`;
            button.addEventListener("click", () => toggle(task.id));
            item.append(button);
            return item;
        }));

        document.querySelectorAll("[data-filter]").forEach(button => {
            button.disabled = button.dataset.filter === state.filter;
        });
        document.getElementById("summary").textContent =
            `${state.tasks.filter(task => !task.done).length} left to do`;
    }

    document.querySelectorAll("[data-filter]").forEach(button => {
        button.addEventListener("click", () => update({ filter: button.dataset.filter }));
    });
    render();
</script>$k$, 218),
    ($k$Testing Your Code$k$, $k$How do you know that your code still works after a change? Click through everything each time, or let a program do it in a second.

## What a test is
A test runs your code with known values and compares the answer with what you expect. A good one has a name that says what should happen: "gives free shipping from 50 dollars".

## Easy to test
Small functions that only use their parameters and return something are the easiest. Keep the calculation apart from the part that changes the page. Then you can test the calculation without any page.

## What to test
- The normal case.
- The edges: 0, an empty list, exactly on the limit.
- Wrong input: does it give a clear error?
- Every bug you find. First write a test that fails, then repair it. It can't come back unnoticed.

## Tools
The example contains a test tool of a few lines, to show that there is no magic in it. For real projects there are ready-made ones:

- `node --test` is built into Node.js.
- Vitest and Jest are popular for larger projects.
- Playwright opens a real browser and clicks through your pages.

The code challenges on Koderz check your answers in this way too.$k$, $k$<ul id="results"></ul>
<p id="summary"></p>

<script>
    // The code that we want to test
    function shipping(total) {
        if (typeof total !== "number" || total < 0) throw new Error("Invalid total");
        return total >= 50 ? 0 : 5;
    }

    // A tiny test tool
    let passed = 0;
    let count = 0;
    function test(name, check) {
        count++;
        const line = document.createElement("li");
        try {
            check();
            passed++;
            line.textContent = `✓ ${name}`;
        } catch (error) {
            line.textContent = `✗ ${name}: ${error.message}`;
        }
        document.getElementById("results").append(line);
    }
    function equal(actual, expected) {
        if (actual !== expected) throw new Error(`expected ${expected}, got ${actual}`);
    }

    test("costs 5 dollars for a small order", () => equal(shipping(20), 5));
    test("is free from exactly 50 dollars", () => equal(shipping(50), 0));
    test("still costs 5 dollars just below that", () => equal(shipping(49.99), 5));
    test("refuses a negative total", () => {
        let failed = false;
        try { shipping(-1); } catch { failed = true; }
        equal(failed, true);
    });
    test("this one is wrong on purpose", () => equal(shipping(10), 99));

    document.getElementById("summary").textContent = `${passed} of ${count} tests passed`;
</script>$k$, 219),
    ($k$Project: A To-do App$k$, $k$A to-do list is small, but it has everything a real app needs: input, data, drawing, saving and errors.

## What it does
- Add a task with the button or the Enter key.
- Tick a task off and remove it.
- Show how many are left.
- Remember everything for the next visit.

## How it is built
- `tasks` is the only source of truth.
- `render()` draws the list and saves it.
- One listener on the list handles all the clicks. This is delegation.
- Text from the user goes in with `textContent`, never as HTML.
- Saving can fail, so it is inside a `try`.

Read the example from top to bottom, and look up the lesson for each part that you don't recognize.

## Your turn
Open it in the playground and add, in this order:

- A button that removes all finished tasks.
- A filter: all, open and done.
- Changing a task with a double click.
- A date for each task, with late ones in red.
- Moving tasks up and down.

## And then?
Think of something that you would use yourself, and make the smallest version of it that works. You learn more from one finished project than from ten that you only started.$k$, $k$<style>
    body { font-family: system-ui, sans-serif; max-width: 380px; }
    .row { display: flex; gap: 8px; }
    input[type="text"] { flex: 1; padding: 10px; border: 1px solid #bbb; border-radius: 10px; font: inherit; }
    button { padding: 10px 14px; border: 0; border-radius: 10px; background: #17131f; color: #fff; font: inherit; cursor: pointer; }
    ul { list-style: none; padding: 0; }
    li { display: flex; align-items: center; gap: 10px; padding: 10px; margin: 6px 0; border-radius: 10px; background: #efe9ff; }
    li span { flex: 1; overflow-wrap: anywhere; }
    li:has(:checked) span { text-decoration: line-through; opacity: 0.6; }
    li button { background: none; color: inherit; padding: 4px 8px; }
</style>

<h2>To do</h2>
<div class="row">
    <input type="text" id="text" aria-label="New task" placeholder="What needs doing?" maxlength="80">
    <button id="add">Add</button>
</div>
<ul id="list"></ul>
<p id="left" role="status"></p>

<script>
    const KEY = "my-tasks";
    let tasks = load();

    function load() {
        try {
            return JSON.parse(localStorage.getItem(KEY)) ?? [];
        } catch {
            return [{ id: 1, text: "Finish this course", done: false }]; // storage is not allowed here
        }
    }

    function save() {
        try { localStorage.setItem(KEY, JSON.stringify(tasks)); } catch { /* it still works, it just forgets */ }
    }

    function render() {
        document.getElementById("list").replaceChildren(...tasks.map(task => {
            const item = document.createElement("li");
            item.dataset.id = task.id;

            const box = document.createElement("input");
            box.type = "checkbox";
            box.checked = task.done;
            box.setAttribute("aria-label", `Done: ${task.text}`);

            const text = document.createElement("span");
            text.textContent = task.text;

            const remove = document.createElement("button");
            remove.textContent = "✕";
            remove.setAttribute("aria-label", `Remove ${task.text}`);

            item.append(box, text, remove);
            return item;
        }));
        document.getElementById("left").textContent = `${tasks.filter(task => !task.done).length} left`;
        save();
    }

    function add() {
        const input = document.getElementById("text");
        const text = input.value.trim();
        if (!text) return;
        tasks = [...tasks, { id: Date.now(), text, done: false }];
        input.value = "";
        render();
    }

    document.getElementById("add").addEventListener("click", add);
    document.getElementById("text").addEventListener("keydown", event => {
        if (event.key === "Enter") add();
    });

    document.getElementById("list").addEventListener("click", event => {
        const id = Number(event.target.closest("li")?.dataset.id);
        if (event.target.matches("button")) tasks = tasks.filter(task => task.id !== id);
        else if (event.target.matches("input")) tasks = tasks.map(task => (task.id === id ? { ...task, done: !task.done } : task));
        else return;
        render();
    });

    render();
</script>$k$, 230)
) as v(title, content, code_example, lesson_order)
where c.slug = 'javascript'
  and not exists (select 1 from public.lessons l where l.course_id = c.id and l.title = v.title);


-- ---------------------------------------------------------------------
-- 3. NEW QUIZ QUESTIONS
--    Each quiz shows 15 questions, picked from all questions of the course.
-- ---------------------------------------------------------------------

-- HTML quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$Which element marks text as important, such as a warning?$k$, $k$<small>$k$, $k$<strong>$k$, $k$<mark>$k$, $k$<q>$k$, $k$B$k$, $k$<strong> gives importance. <mark> highlights something that matters right now, like a search result.$k$),
    ($k$How do you show a less-than sign as text on a page?$k$, $k$/<$k$, $k$<!-- < -->$k$, $k$&gt;$k$, $k$&lt;$k$, $k$D$k$, $k$&lt; stands for "less than". A plain < would start a tag.$k$),
    ($k$A button has disabled="false". What happens?$k$, $k$It is disabled$k$, $k$It works normally$k$, $k$The page shows an error$k$, $k$It is hidden$k$, $k$A$k$, $k$disabled is on as soon as it is there, whatever its value is. Remove the attribute to enable the button.$k$),
    ($k$Where does a link with href="../index.html" go?$k$, $k$To the root of the site$k$, $k$To the same folder$k$, $k$To index.html one folder up$k$, $k$To another website$k$, $k$C$k$, $k$Two dots mean one folder up from the current file.$k$),
    ($k$Which of these can't go inside a <p>?$k$, $k$<strong>$k$, $k$<ul>$k$, $k$<a>$k$, $k$<span>$k$, $k$B$k$, $k$A paragraph only holds inline content. The browser closes it early when it meets a list.$k$),
    ($k$What is the <img> inside a <picture> for?$k$, $k$It is only for old phones$k$, $k$It is shown next to the other pictures$k$, $k$It isn't needed$k$, $k$It is the fallback and holds the alt text$k$, $k$D$k$, $k$The <source> elements only offer other files. The <img> is what is really shown.$k$),
    ($k$What does srcset="cat-400.jpg 400w, cat-800.jpg 800w" do?$k$, $k$Lets the browser choose the file that fits$k$, $k$Shows both pictures$k$, $k$Always loads the largest file$k$, $k$Changes the size of the file$k$, $k$A$k$, $k$The w values tell how wide each file is. The browser picks one for the screen it is on.$k$),
    ($k$A form has an input with required. Is the server safe from empty values?$k$, $k$Yes, the browser always checks$k$, $k$Yes, if the page uses HTTPS$k$, $k$No, the server must check again$k$, $k$Only with a pattern as well$k$, $k$C$k$, $k$Anyone can remove the attribute or send a request without your page. Checks in the browser are for comfort.$k$),
    ($k$What makes radio buttons belong to one group?$k$, $k$The same id$k$, $k$The same name$k$, $k$The same value$k$, $k$The same class$k$, $k$B$k$, $k$Only one radio button with the same name can be chosen.$k$),
    ($k$What does <th scope="row"> say?$k$, $k$The cell is two rows high$k$, $k$The row is hidden on phones$k$, $k$The table can scroll$k$, $k$The cell is the header of its row$k$, $k$D$k$, $k$A screen reader can then read the header together with each value in that row.$k$),
    ($k$What does an empty sandbox attribute on an iframe do?$k$, $k$Blocks scripts, forms and more$k$, $k$Nothing$k$, $k$Allows everything$k$, $k$Hides the iframe$k$, $k$A$k$, $k$An empty sandbox is the strictest. You then allow only what is needed.$k$),
    ($k$What is the viewport meta tag for?$k$, $k$Search engines$k$, $k$The tab icon$k$, $k$Fitting the page to the width of a phone$k$, $k$Loading fonts$k$, $k$C$k$, $k$Without it, phones show the page as if it were on a wide screen and shrink it.$k$),
    ($k$How do you read data-product-name in JavaScript?$k$, $k$element.data.product-name$k$, $k$element.dataset.productName$k$, $k$element.productName$k$, $k$element.dataset["product_name"]$k$, $k$B$k$, $k$dataset holds all the data attributes. Dashes become capital letters.$k$),
    ($k$What happens to the content of a <template> when the page loads?$k$, $k$It is shown at the end of the page$k$, $k$It is deleted$k$, $k$It is shown only on phones$k$, $k$It is read but not shown$k$, $k$D$k$, $k$It waits until JavaScript puts a copy of it on the page.$k$),
    ($k$Which name is allowed for a custom element?$k$, $k$user-badge$k$, $k$userbadge$k$, $k$UserBadge$k$, $k$1-badge$k$, $k$A$k$, $k$The name must contain a dash and start with a lowercase letter, so that it never clashes with HTML itself.$k$),
    ($k$What is the best choice for most scripts in the head?$k$, $k$async$k$, $k$No attribute$k$, $k$defer$k$, $k$hidden$k$, $k$C$k$, $k$defer loads the file in the background and runs it in order, once the HTML is ready.$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'html'
  and not exists (select 1 from public.exercises e where e.course_id = c.id and e.question = v.question);

-- CSS quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$What is 1.5rem when the font size of the page is 16px?$k$, $k$15px$k$, $k$16px$k$, $k$24px$k$, $k$1.5px$k$, $k$C$k$, $k$rem is the font size of the whole page, so 1.5 times 16 is 24.$k$),
    ($k$Which declaration hides an element but keeps its space?$k$, $k$display: none$k$, $k$visibility: hidden$k$, $k$overflow: hidden$k$, $k$position: absolute$k$, $k$B$k$, $k$display: none also removes the space. visibility: hidden leaves a gap.$k$),
    ($k$Why should you not just remove the outline of a button?$k$, $k$It makes the page slower$k$, $k$It changes the size of the button$k$, $k$Browsers don't allow it$k$, $k$Keyboard users no longer see where they are$k$, $k$D$k$, $k$The outline shows the focus. Replace it with another clear style if you don't like it.$k$),
    ($k$Which items does li:nth-child(3n) select?$k$, $k$3, 6, 9 and so on$k$, $k$Only the third$k$, $k$The first three$k$, $k$All except the third$k$, $k$A$k$, $k$3n counts in steps of three.$k$),
    ($k$What does ::before need in order to appear?$k$, $k$An id$k$, $k$A width$k$, $k$The content property$k$, $k$A z-index$k$, $k$C$k$, $k$Without content the box isn't made. It may be empty: content: "".$k$),
    ($k$Which selector is the most specific?$k$, $k$.page .card .title$k$, $k$#title$k$, $k$h1.title.big$k$, $k$main section h1$k$, $k$B$k$, $k$One id beats any number of classes and elements.$k$),
    ($k$What does margin-left: auto do to the last item of a flex row?$k$, $k$Centers the text$k$, $k$Hides it$k$, $k$Nothing$k$, $k$Pushes it to the right end$k$, $k$D$k$, $k$The auto margin takes up all the free space on the left of the item.$k$),
    ($k$What does grid-column: 1 / -1 do?$k$, $k$Covers the full width of the grid$k$, $k$Puts the item in the last column$k$, $k$Hides the item$k$, $k$Makes one column$k$, $k$A$k$, $k$The item goes from the first line to the last one.$k$),
    ($k$Which object-fit fills the box without stretching the image?$k$, $k$fill$k$, $k$contain$k$, $k$cover$k$, $k$stretch$k$, $k$C$k$, $k$cover keeps the shape and cuts off what doesn't fit. contain leaves empty space.$k$),
    ($k$What does clamp(1rem, 4vw, 2rem) give?$k$, $k$Always 4vw$k$, $k$4vw, but between 1rem and 2rem$k$, $k$The average of the three$k$, $k$The largest of the three$k$, $k$B$k$, $k$The first value is the lower limit and the last one the upper limit.$k$),
    ($k$You write & :hover with a space inside .card { }. What does it match?$k$, $k$The hovered card$k$, $k$The parent of the card$k$, $k$Nothing at all$k$, $k$Any hovered element inside the card$k$, $k$D$k$, $k$With a space it means "inside". Write &:hover for the card itself.$k$),
    ($k$What does label:has(:checked) select?$k$, $k$Labels that contain a checked field$k$, $k$Checked fields in a label$k$, $k$All labels$k$, $k$The label after a checked field$k$, $k$A$k$, $k$:has() picks an element because of what is inside it.$k$),
    ($k$What does a container query look at?$k$, $k$The width of the window$k$, $k$The size of the text$k$, $k$The size of a parent element$k$, $k$The device type$k$, $k$C$k$, $k$That parent needs container-type. The component then reacts to its own space.$k$),
    ($k$A weak selector is in the last cascade layer, a strong one in an earlier layer. Which wins?$k$, $k$The strong selector$k$, $k$The one in the last layer$k$, $k$Neither of them$k$, $k$The one that was written first$k$, $k$B$k$, $k$The order of the layers comes before specificity.$k$),
    ($k$position: sticky; top: 0 does nothing. What is a likely cause?$k$, $k$The element has a background$k$, $k$The page is too long$k$, $k$The element is a heading$k$, $k$A parent has overflow: hidden$k$, $k$D$k$, $k$The element then sticks to that parent instead of to the window.$k$),
    ($k$What is prefers-reduced-motion for?$k$, $k$Turning large movements off for people who ask for it$k$, $k$Making animations faster$k$, $k$Saving data$k$, $k$Stopping videos$k$, $k$A$k$, $k$Movement can make people dizzy. They can choose this setting on their device.$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'css'
  and not exists (select 1 from public.exercises e where e.course_id = c.id and e.question = v.question);

-- JAVASCRIPT quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$const name = "ana"; name.toUpperCase(); What is name now?$k$, $k$"ANA"$k$, $k$"Ana"$k$, $k$"ana"$k$, $k$undefined$k$, $k$C$k$, $k$A string never changes. The method returns a new one, which was not saved here.$k$),
    ($k$What is "2" + 3?$k$, $k$5$k$, $k$"23"$k$, $k$NaN$k$, $k$An error$k$, $k$B$k$, $k$With text on one side, + joins. Use Number("2") + 3 to add.$k$),
    ($k$Which value is truthy?$k$, $k$0$k$, $k$""$k$, $k$null$k$, $k$[]$k$, $k$D$k$, $k$An empty array is an object, and objects are always truthy. Check its length instead.$k$),
    ($k$What is 0 ?? 10?$k$, $k$0$k$, $k$10$k$, $k$null$k$, $k$true$k$, $k$A$k$, $k$?? only uses the fallback for null and undefined. With || the answer would be 10.$k$),
    ($k$Which month is new Date(2026, 0, 1)?$k$, $k$December$k$, $k$It is an error$k$, $k$January$k$, $k$February$k$, $k$C$k$, $k$Months start at 0, so 0 is January.$k$),
    ($k$What is wrong with setTimeout(save(), 1000)?$k$, $k$1000 is too short$k$, $k$save runs right away$k$, $k$Nothing is wrong$k$, $k$setTimeout needs an id$k$, $k$B$k$, $k$The brackets call the function at once. Pass the name: setTimeout(save, 1000).$k$),
    ($k$const copy = { ...user }; What is true?$k$, $k$copy and user are the same object$k$, $k$user is now empty$k$, $k$Everything inside is copied too$k$, $k$Objects inside are still shared$k$, $k$D$k$, $k$Spread copies only the first level. Use structuredClone() to copy everything.$k$),
    ($k$How do you remove doubles from an array?$k$, $k$[...new Set(list)]$k$, $k$list.unique()$k$, $k$new Map(list)$k$, $k$list.filter()$k$, $k$A$k$, $k$A Set holds each value once, and the three dots make an array of it again.$k$),
    ($k$What does JSON.parse() do with invalid text?$k$, $k$It returns null$k$, $k$It repairs the text$k$, $k$It throws an error$k$, $k$It returns the text$k$, $k$C$k$, $k$That is why data from outside belongs in a try.$k$),
    ($k$In a click listener on a list, what is event.target?$k$, $k$Always the list$k$, $k$The element that was really clicked$k$, $k$The first item$k$, $k$The window$k$, $k$B$k$, $k$event.currentTarget is the element that has the listener.$k$),
    ($k$When does the code in finally run?$k$, $k$Only after an error$k$, $k$Only without an error$k$, $k$Never after a return$k$, $k$Always$k$, $k$D$k$, $k$It runs in every case, which makes it a good place to hide a loading message.$k$),
    ($k$Why can a function made by makeCounter() still use count afterwards?$k$, $k$It keeps the variables from where it was made$k$, $k$count is global$k$, $k$It gets a copy at every call$k$, $k$JavaScript never removes variables$k$, $k$A$k$, $k$This is a closure: a function remembers the variables around it.$k$),
    ($k$const f = user.greet; f(); Why does this fail?$k$, $k$f is not a function$k$, $k$greet runs twice$k$, $k$this is no longer user$k$, $k$const can't hold a function$k$, $k$C$k$, $k$this depends on the call. Without the dot, the link with user is lost.$k$),
    ($k$What does #balance mean in a class?$k$, $k$It is an id$k$, $k$It is private$k$, $k$It is a color$k$, $k$It never changes$k$, $k$B$k$, $k$Only code inside the class can use it.$k$),
    ($k$Three requests don't need each other. What is the quickest?$k$, $k$await each one in turn$k$, $k$Use a loop with await$k$, $k$Use setTimeout$k$, $k$await Promise.all() with all three$k$, $k$D$k$, $k$They then run at the same time, and you wait only for the slowest.$k$),
    ($k$What is the safest way to show a name that a visitor typed?$k$, $k$element.textContent = name$k$, $k$element.innerHTML = name$k$, $k$document.write(name)$k$, $k$eval(name)$k$, $k$A$k$, $k$textContent never runs HTML, so the text stays text.$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'javascript'
  and not exists (select 1 from public.exercises e where e.course_id = c.id and e.question = v.question);


-- ---------------------------------------------------------------------
-- 4. RESULT: how many lessons and questions each course has now
-- ---------------------------------------------------------------------
select c.title as course,
       (select count(*) from public.lessons l where l.course_id = c.id) as lessons,
       (select count(*) from public.exercises e where e.course_id = c.id) as questions
from public.courses c
order by c.course_order;
