-- =====================================================================
-- 04 - The 3 courses, their first 25 lessons and 18 quiz questions
-- Run after the migrations (01 to 03). Safe to run again: lessons and
-- questions are only added to a course that does not have any yet.
-- =====================================================================

insert into public.courses (slug, title, description, course_order) values
    ($k$html$k$, $k$HTML$k$, $k$Learn the structure of every web page: elements, links, images, lists, tables, forms and semantic layout.$k$, 1),
    ($k$css$k$, $k$CSS$k$, $k$Style your pages with selectors, colors, typography, the box model, Flexbox, Grid and responsive design.$k$, 2),
    ($k$javascript$k$, $k$JavaScript$k$, $k$Make pages interactive with variables, conditions, loops, functions, arrays, objects, the DOM and events.$k$, 3)
on conflict (slug) do update set title = excluded.title, description = excluded.description, course_order = excluded.course_order;

-- HTML lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Introduction to HTML$k$, $k$HTML (HyperText Markup Language) is the language that describes the structure of a web page. The browser reads HTML and turns it into the headings, paragraphs, images and buttons you see.

HTML is made of elements. Most elements have an opening tag, some content and a closing tag:

- `<p>` opens a paragraph and `</p>` closes it.
- Some elements are empty and have no closing tag, like `<img>` and `<br>`.
- Tags can carry extra information called attributes, like `href` on a link.

## Why it matters
HTML is the skeleton. CSS adds the look and JavaScript adds behaviour, but neither works without a clear HTML structure underneath.$k$, $k$<h1>Hello, Koderz!</h1>
<p>This is my first web page.</p>
<p>HTML describes <strong>structure</strong>, not style.</p>$k$, 1),
    ($k$HTML Document Structure$k$, $k$Every HTML page follows the same basic skeleton. The browser expects it, and it helps search engines and screen readers understand your page.

- `<!DOCTYPE html>` tells the browser this is a modern HTML5 document.
- `<html>` wraps the whole page. The `lang` attribute sets the language.
- `<head>` holds information about the page: its title, character set and links to CSS files. Nothing here is shown in the page body.
- `<body>` holds everything the visitor actually sees.

## The viewport tag
`<meta name="viewport" content="width=device-width, initial-scale=1.0">` makes your page scale properly on phones. Always include it.$k$, $k$<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Page</title>
</head>
<body>
    <h1>Welcome</h1>
    <p>Everything visible goes inside the body.</p>
</body>
</html>$k$, 2),
    ($k$Headings and Paragraphs$k$, $k$Headings create an outline for your page. HTML has six levels, from `<h1>` (most important) to `<h6>` (least important).

- Use one `<h1>` per page for the main title.
- Use `<h2>` for sections and `<h3>` for sub-sections. Do not skip levels just to get a smaller font; use CSS for size.
- `<p>` creates a paragraph. Browsers add space above and below it automatically.

## Text formatting
- `<strong>` marks important text (shown bold).
- `<em>` adds emphasis (shown italic).
- `<br>` forces a line break inside a paragraph. Use it sparingly.$k$, $k$<h1>Learning Web Development</h1>
<h2>Why learn HTML?</h2>
<p>HTML is the <strong>foundation</strong> of every website.</p>
<h2>What comes next?</h2>
<p>After HTML you will learn <em>CSS</em> and JavaScript.</p>
<h3>Tip</h3>
<p>Practice a little every day.<br>Small steps add up.</p>$k$, 3),
    ($k$Links and Images$k$, $k$Links connect pages together. Images make them visual.

## Links
The anchor element `<a>` creates a link. The `href` attribute holds the destination.

- An absolute URL points to another website: `https://example.com`.
- A relative URL points to a file in your own project: `about.html`.
- `target="_blank"` opens the link in a new tab.

## Images
The `<img>` element shows an image. It is empty, so it has no closing tag.

- `src` is the path to the image file.
- `alt` describes the image for screen readers and is shown if the image fails to load. Always write a useful `alt`.
- `width` and `height` reserve space so the page does not jump while loading.$k$, $k$<p>Visit <a href="https://developer.mozilla.org" target="_blank">MDN Web Docs</a> to learn more.</p>
<p><a href="#gallery">Jump to the gallery</a></p>

<h2 id="gallery">Gallery</h2>
<img src="https://placehold.co/300x180?text=Koderz" alt="Koderz placeholder banner" width="300" height="180">$k$, 4),
    ($k$Lists and Tables$k$, $k$Lists group related items. Tables show data in rows and columns.

## Lists
- `<ul>` is an unordered (bulleted) list.
- `<ol>` is an ordered (numbered) list.
- Each item goes inside `<li>`.

## Tables
- `<table>` wraps the whole table.
- `<tr>` is a table row.
- `<th>` is a header cell and `<td>` is a normal data cell.
- `<thead>` and `<tbody>` group the header and body rows.

Use tables only for tabular data, such as a timetable or price list, never for page layout.$k$, $k$<h3>Things I will learn</h3>
<ul>
    <li>HTML</li>
    <li>CSS</li>
    <li>JavaScript</li>
</ul>

<h3>Weekly plan</h3>
<table border="1">
    <thead>
        <tr><th>Day</th><th>Topic</th></tr>
    </thead>
    <tbody>
        <tr><td>Monday</td><td>HTML basics</td></tr>
        <tr><td>Tuesday</td><td>CSS selectors</td></tr>
    </tbody>
</table>$k$, 5),
    ($k$Forms and Input Elements$k$, $k$Forms collect information from users, like a login or a contact message.

- `<form>` wraps the inputs.
- `<label>` describes an input. Connect it using `for` on the label and a matching `id` on the input. Clicking the label then focuses the input.
- `<input>` has many types: `text`, `email`, `password`, `number`, `checkbox`, `radio`, `date`.
- `<textarea>` is for long text and `<select>` with `<option>` makes a dropdown.
- `<button type="submit">` sends the form.

## Built-in validation
Attributes like `required`, `minlength`, `maxlength` and `type="email"` let the browser check input before it is sent. You should still validate again on the server.$k$, $k$<form>
    <label for="name">Name</label><br>
    <input type="text" id="name" required><br><br>

    <label for="email">Email</label><br>
    <input type="email" id="email" required><br><br>

    <label for="level">Level</label><br>
    <select id="level">
        <option>Beginner</option>
        <option>Intermediate</option>
    </select><br><br>

    <button type="submit">Join Koderz</button>
</form>$k$, 6),
    ($k$Semantic HTML$k$, $k$Semantic elements describe the meaning of their content, not just how it looks. They make your page easier to read for developers, screen readers and search engines.

- `<header>` holds the top of the page or a section, usually the logo and navigation.
- `<nav>` holds the main navigation links.
- `<main>` holds the main content. Use it only once per page.
- `<section>` groups related content with its own heading.
- `<article>` is a self-contained piece, like a blog post or a card.
- `<aside>` is side content, like a sidebar.
- `<footer>` holds the bottom of the page.

## Compare
A page built only from `<div>` elements works, but it tells nobody what each part is. Semantic tags give the same layout with real meaning.$k$, $k$<header>
    <h1>Koderz Blog</h1>
    <nav><a href="#">Home</a> | <a href="#">Lessons</a></nav>
</header>
<main>
    <article>
        <h2>Why semantic HTML matters</h2>
        <p>It helps screen readers and search engines understand your page.</p>
    </article>
    <aside>Related: Accessibility basics</aside>
</main>
<footer>&copy; 2026 Koderz</footer>$k$, 7)
) as v(title, content, code_example, lesson_order)
where c.slug = 'html'
  and not exists (select 1 from public.lessons l where l.course_id = c.id);

-- HTML quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$Which HTML element is used to create a hyperlink?$k$, $k$<link>$k$, $k$<a>$k$, $k$<href>$k$, $k$<url>$k$, $k$B$k$, $k$The anchor element <a> creates links. Its href attribute holds the destination. <link> is used in the head to connect files like CSS.$k$),
    ($k$Which tag contains everything visible on a web page?$k$, $k$<head>$k$, $k$<html>$k$, $k$<body>$k$, $k$<meta>$k$, $k$C$k$, $k$Visible content goes inside <body>. The <head> holds information about the page that is not displayed.$k$),
    ($k$What is the purpose of the alt attribute on an image?$k$, $k$It sets the image size$k$, $k$It describes the image for screen readers and when it fails to load$k$, $k$It adds a border$k$, $k$It links the image to another page$k$, $k$B$k$, $k$alt text describes the image for accessibility and appears if the image cannot load.$k$),
    ($k$Which element creates a numbered list?$k$, $k$<ul>$k$, $k$<li>$k$, $k$<dl>$k$, $k$<ol>$k$, $k$D$k$, $k$<ol> is an ordered (numbered) list. <ul> is bulleted, and <li> is a single list item.$k$),
    ($k$How do you connect a <label> to an <input>?$k$, $k$Match the label's for with the input's id$k$, $k$Put the label after the input$k$, $k$Use the same class on both$k$, $k$Use the name attribute on the label$k$, $k$A$k$, $k$The label's for attribute must match the input's id. Clicking the label then focuses the input.$k$),
    ($k$Which element is the best choice for the main navigation links?$k$, $k$<div>$k$, $k$<nav>$k$, $k$<section>$k$, $k$<aside>$k$, $k$B$k$, $k$<nav> is the semantic element for major navigation blocks.$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'html'
  and not exists (select 1 from public.exercises e where e.course_id = c.id);

-- CSS lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Introduction to CSS$k$, $k$CSS (Cascading Style Sheets) controls how HTML looks: colors, fonts, spacing and layout.

A CSS rule has a selector and a declaration block:

- The selector picks which elements to style, like `p` or `.card`.
- Each declaration is a `property: value;` pair, like `color: blue;`.

## Three ways to add CSS
- Inline, with a `style` attribute. Quick but hard to maintain.
- Internal, inside a `<style>` tag in the head.
- External, in a separate `.css` file linked with `<link rel="stylesheet" href="style.css">`. This is the best choice for real projects.

## The cascade
When two rules target the same element, the more specific one wins. If they are equally specific, the one written last wins.$k$, $k$<style>
    h1 { color: #147fc0; }
    p { color: #334e68; font-size: 18px; }
</style>

<h1>Styled with CSS</h1>
<p>CSS separates presentation from structure.</p>$k$, 1),
    ($k$CSS Selectors$k$, $k$Selectors decide which elements a rule applies to.

- Element selector: `p` selects every paragraph.
- Class selector: `.highlight` selects elements with `class="highlight"`. Classes can be reused on many elements.
- ID selector: `#hero` selects the one element with `id="hero"`. IDs must be unique.
- Descendant selector: `nav a` selects links inside a nav.
- Group selector: `h1, h2` applies the same rule to both.
- Pseudo-class: `a:hover` applies when the mouse is over a link.

## Specificity
IDs beat classes, and classes beat element selectors. Prefer classes for styling; they are flexible and easy to override.$k$, $k$<style>
    p { color: gray; }
    .highlight { color: #0aa5b8; font-weight: bold; }
    #special { background: #102d49; color: white; padding: 8px; }
    a:hover { color: crimson; }
</style>

<p>A normal paragraph.</p>
<p class="highlight">A highlighted paragraph.</p>
<p id="special">The one special paragraph.</p>
<a href="#">Hover over me</a>$k$, 2),
    ($k$Colors and Backgrounds$k$, $k$CSS supports several ways to write colors.

- Named colors: `red`, `navy`, `white`.
- Hex: `#147fc0` (red, green, blue in hexadecimal).
- RGB: `rgb(20, 127, 192)`.
- RGBA adds transparency: `rgba(20, 127, 192, 0.5)`.
- HSL: `hsl(203, 81%, 42%)` (hue, saturation, lightness).

## Backgrounds
- `background-color` fills an element with a color.
- `background-image: url(...)` adds an image.
- `background: linear-gradient(...)` creates a smooth gradient.

Always check contrast: text must be easy to read against its background.$k$, $k$<style>
    .box { padding: 20px; margin: 10px 0; border-radius: 8px; color: white; }
    .hex { background-color: #147fc0; }
    .rgba { background-color: rgba(10, 165, 184, 0.7); }
    .gradient { background: linear-gradient(135deg, #102d49, #0aa5b8); }
</style>

<div class="box hex">Hex color</div>
<div class="box rgba">RGBA with transparency</div>
<div class="box gradient">Linear gradient</div>$k$, 3),
    ($k$Typography$k$, $k$Typography is how text looks and reads. Good typography makes lessons and articles comfortable to read.

- `font-family` chooses the font. Always add a fallback: `font-family: Arial, sans-serif;`.
- `font-size` sets the size. `rem` units scale with the user's browser settings.
- `font-weight` sets thickness: `400` is normal, `700` is bold.
- `line-height` sets spacing between lines. Around `1.5` to `1.7` is comfortable for body text.
- `text-align` aligns text left, center or right.
- `letter-spacing` and `text-transform` adjust letters and case.

Keep line length around 60 to 80 characters for easy reading.$k$, $k$<style>
    body { font-family: Georgia, serif; }
    h1 { font-family: Arial, sans-serif; font-weight: 800; letter-spacing: 1px; }
    p { font-size: 1.1rem; line-height: 1.7; max-width: 60ch; }
    .label { text-transform: uppercase; font-size: 0.8rem; color: #0aa5b8; }
</style>

<p class="label">Typography</p>
<h1>Readable text matters</h1>
<p>Comfortable line height and a sensible line length make long lessons much easier to read on any screen.</p>$k$, 4),
    ($k$The Box Model$k$, $k$Every HTML element is a rectangular box made of four layers, from inside to outside:

- Content: the text or image itself, sized by `width` and `height`.
- Padding: space between the content and the border.
- Border: a line around the padding.
- Margin: space outside the border that pushes other elements away.

## box-sizing
By default, `width` only covers the content, so padding and border make the box bigger than you expect. Setting `box-sizing: border-box;` makes `width` include padding and border, which is much easier to work with. Most projects apply it to every element:

`* { box-sizing: border-box; }`

Open your browser DevTools and inspect an element to see its box model drawn visually.$k$, $k$<style>
    * { box-sizing: border-box; }
    .card {
        width: 260px;
        padding: 20px;
        border: 4px solid #147fc0;
        margin: 20px;
        background: #e8f3fb;
    }
</style>

<div class="card">I am exactly 260px wide, including my padding and border.</div>
<div class="card">Margin keeps us apart.</div>$k$, 5),
    ($k$Margins and Padding$k$, $k$Margin and padding both create space, but in different places. Padding is inside the border; margin is outside.

## Shorthand
Both accept one to four values, going clockwise from the top:

- `padding: 10px;` sets all four sides.
- `padding: 10px 20px;` sets top and bottom to 10px, left and right to 20px.
- `padding: 5px 10px 15px 20px;` sets top, right, bottom, left.
- You can also set one side, like `margin-top: 30px;`.

## Centering
`margin: 0 auto;` centers a block element that has a fixed `width` or `max-width`.

## Margin collapse
When two vertical margins meet, they combine into the larger one instead of adding together.$k$, $k$<style>
    .container { max-width: 400px; margin: 0 auto; background: #f4f7fb; padding: 16px; }
    .btn { display: inline-block; padding: 10px 22px; margin-right: 8px; background: #147fc0; color: white; border-radius: 6px; }
</style>

<div class="container">
    <p>This container is centered with margin: 0 auto.</p>
    <span class="btn">Padding</span><span class="btn">Margin</span>
</div>$k$, 6),
    ($k$Flexbox$k$, $k$Flexbox is a layout system for arranging items in a single row or column.

Set `display: flex;` on the parent (the flex container). Its direct children become flex items.

- `flex-direction`: `row` (default) or `column`.
- `justify-content`: spacing along the main axis, such as `center`, `space-between`, `space-around`.
- `align-items`: alignment on the cross axis, such as `center` or `stretch`.
- `gap`: space between items.
- `flex-wrap: wrap;` lets items move onto a new line when there is no room.
- `flex: 1;` on an item makes it grow to fill the space.

Flexbox is ideal for navigation bars, button groups and centering things.$k$, $k$<style>
    .nav { display: flex; justify-content: space-between; align-items: center; background: #102d49; padding: 12px 20px; }
    .nav a { color: white; text-decoration: none; }
    .links { display: flex; gap: 16px; }
    .center { display: flex; justify-content: center; align-items: center; height: 120px; background: #e8f3fb; margin-top: 12px; }
</style>

<nav class="nav">
    <strong style="color:#0aa5b8">Koderz</strong>
    <div class="links"><a href="#">Home</a><a href="#">Courses</a><a href="#">Login</a></div>
</nav>
<div class="center">Perfectly centered</div>$k$, 7),
    ($k$CSS Grid$k$, $k$CSS Grid is a two-dimensional layout system: it controls rows and columns at the same time.

Set `display: grid;` on the parent, then define its columns and rows.

- `grid-template-columns: 1fr 1fr 1fr;` creates three equal columns. `fr` means a fraction of the free space.
- `repeat(3, 1fr)` is a shorter way to write the same thing.
- `gap` adds space between rows and columns.
- `grid-column: span 2;` makes an item stretch across two columns.

## Responsive grids
`grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));` creates as many columns as fit, each at least 200px wide. The grid adapts to the screen without media queries.

Use Grid for whole page layouts and card grids, and Flexbox for one-dimensional rows.$k$, $k$<style>
    .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(140px, 1fr)); gap: 12px; }
    .item { background: #147fc0; color: white; padding: 24px; border-radius: 8px; text-align: center; }
    .wide { grid-column: span 2; background: #0aa5b8; }
</style>

<div class="grid">
    <div class="item wide">I span 2 columns</div>
    <div class="item">HTML</div>
    <div class="item">CSS</div>
    <div class="item">JS</div>
    <div class="item">Grid</div>
</div>$k$, 8),
    ($k$Responsive Design$k$, $k$Responsive design makes one website work well on phones, tablets and desktops.

## The key tools
- The viewport meta tag in the HTML head.
- Flexible units: `%`, `rem`, `vw`, and `fr` instead of fixed pixels everywhere.
- `max-width: 100%;` on images so they never overflow their container.
- Media queries that apply CSS only at certain screen widths.

## Media queries
`@media (max-width: 600px) { ... }` applies the rules inside only when the screen is 600px wide or less.

## Mobile first
Many developers write styles for small screens first, then add `@media (min-width: ...)` rules to enhance the layout on larger screens. Try resizing the preview to see the layout change.$k$, $k$<style>
    .cards { display: flex; gap: 12px; }
    .card { flex: 1; padding: 20px; background: #e8f3fb; border-radius: 8px; }
    img { max-width: 100%; }

    /* On narrow screens, stack the cards vertically */
    @media (max-width: 500px) {
        .cards { flex-direction: column; }
        .card { background: #d5f3f6; }
    }
</style>

<div class="cards">
    <div class="card">Card 1</div>
    <div class="card">Card 2</div>
    <div class="card">Card 3</div>
</div>
<p>Resize the window to see the cards stack.</p>$k$, 9)
) as v(title, content, code_example, lesson_order)
where c.slug = 'css'
  and not exists (select 1 from public.lessons l where l.course_id = c.id);

-- CSS quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$Which selector targets all elements with class="card"?$k$, $k$#card$k$, $k$card$k$, $k$.card$k$, $k$*card$k$, $k$C$k$, $k$A dot selects by class. A hash (#) selects by id.$k$),
    ($k$In the box model, which layer sits between the content and the border?$k$, $k$Margin$k$, $k$Padding$k$, $k$Outline$k$, $k$Gap$k$, $k$B$k$, $k$Padding is inside the border, around the content. Margin is outside the border.$k$),
    ($k$What does box-sizing: border-box do?$k$, $k$Removes the border$k$, $k$Makes width include padding and border$k$, $k$Adds a box shadow$k$, $k$Centers the element$k$, $k$B$k$, $k$With border-box, the width you set already includes padding and border, so boxes do not grow unexpectedly.$k$),
    ($k$Which property makes the children of an element into flex items?$k$, $k$display: flex$k$, $k$position: flex$k$, $k$flex: 1$k$, $k$align-items: flex$k$, $k$A$k$, $k$Setting display: flex on the parent turns its direct children into flex items.$k$),
    ($k$What does grid-template-columns: repeat(3, 1fr) create?$k$, $k$Three rows of equal height$k$, $k$Three equal-width columns$k$, $k$One column three times wider$k$, $k$A 3px gap$k$, $k$B$k$, $k$repeat(3, 1fr) creates three columns, each taking one equal fraction of the free space.$k$),
    ($k$Which rule applies styles only on screens 600px wide or smaller?$k$, $k$@media (min-width: 600px)$k$, $k$@screen 600px$k$, $k$@media (max-width: 600px)$k$, $k$@responsive (600px)$k$, $k$C$k$, $k$max-width: 600px means up to 600px, so the styles apply on small screens.$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'css'
  and not exists (select 1 from public.exercises e where e.course_id = c.id);

-- JAVASCRIPT lessons
insert into public.lessons (course_id, title, content, code_example, lesson_order)
select c.id, v.title, v.content, v.code_example, v.lesson_order
from public.courses c
cross join (values
    ($k$Introduction to JavaScript$k$, $k$JavaScript is the programming language of the web. It runs in the browser and makes pages interactive: responding to clicks, validating forms, updating content without reloading and much more.

## Adding JavaScript to a page
- Put code inside a `<script>` tag, usually just before `</body>` so the HTML loads first.
- For real projects, put code in a separate file: `<script src="app.js"></script>`.

## Your first tools
- `console.log("Hello")` prints a message to the browser console (open DevTools to see it).
- `alert("Hi")` shows a pop-up box.
- `document.getElementById("id")` finds an element on the page so you can change it.

JavaScript is case-sensitive, and statements usually end with a semicolon.$k$, $k$<h1 id="title">Hello!</h1>
<p>Open the console to see the log message.</p>

<script>
    console.log("JavaScript is running!");
    document.getElementById("title").textContent = "Hello from JavaScript!";
</script>$k$, 1),
    ($k$Variables and Data Types$k$, $k$A variable is a named container for a value.

## Declaring variables
- `let` creates a variable you can change later.
- `const` creates a variable that cannot be reassigned. Use `const` by default and switch to `let` only when the value must change.
- Avoid the older `var`; it has confusing scoping rules.

## Data types
- String: text in quotes, `"Koderz"`.
- Number: `42` or `3.14`.
- Boolean: `true` or `false`.
- Undefined: a variable with no value yet.
- Null: an intentional empty value.
- Object and Array: collections of values (covered later).

`typeof value` tells you the type of a value. Template literals use backticks and `${}` to insert variables into text: `` `Hi ${name}` ``.$k$, $k$<p id="output"></p>

<script>
    const platform = "Koderz";
    let lessonsDone = 3;
    const isLearning = true;

    lessonsDone = lessonsDone + 1;

    document.getElementById("output").textContent =
        `${platform}: ${lessonsDone} lessons done. Learning? ${isLearning}. Type of lessonsDone: ${typeof lessonsDone}`;
</script>$k$, 2),
    ($k$Operators$k$, $k$Operators perform actions on values.

## Arithmetic
`+`, `-`, `*`, `/`, `%` (remainder) and `**` (power). `+` also joins strings together.

## Assignment
`=` assigns, and `+=`, `-=`, `*=` update a variable in place. `count++` adds one.

## Comparison
- `===` checks equal value and equal type. Always prefer it.
- `!==` checks not equal.
- `>`, `<`, `>=`, `<=` compare numbers.
- Avoid `==`, which converts types and gives surprising results (`"5" == 5` is true).

## Logical
- `&&` (and) is true only if both sides are true.
- `||` (or) is true if at least one side is true.
- `!` (not) flips true and false.$k$, $k$<pre id="out"></pre>

<script>
    const a = 10, b = 3;
    const lines = [
        `a + b = ${a + b}`,
        `a % b = ${a % b}`,
        `a ** 2 = ${a ** 2}`,
        `"5" === 5 -> ${"5" === 5}`,
        `a > b && b > 0 -> ${a > b && b > 0}`,
        `!true -> ${!true}`
    ];
    document.getElementById("out").textContent = lines.join("\n");
</script>$k$, 3),
    ($k$Conditional Statements$k$, $k$Conditionals let your code make decisions.

## if, else if, else
The code inside `if` runs only when the condition is true. `else if` checks another condition, and `else` runs when nothing above matched.

## Ternary operator
A short way to choose between two values: `condition ? valueIfTrue : valueIfFalse`.

## switch
`switch` compares one value against many cases. Remember `break` at the end of each case.

## Truthy and falsy
Values like `0`, `""`, `null`, `undefined` and `NaN` count as false in a condition. Almost everything else counts as true.$k$, $k$<input id="score" type="number" value="75" min="0" max="100">
<button id="check">Check grade</button>
<p id="result"></p>

<script>
    document.getElementById("check").addEventListener("click", () => {
        const score = Number(document.getElementById("score").value);
        let grade;

        if (score >= 85) {
            grade = "A";
        } else if (score >= 70) {
            grade = "B";
        } else if (score >= 50) {
            grade = "C";
        } else {
            grade = "F";
        }

        const status = score >= 50 ? "Passed" : "Failed";
        document.getElementById("result").textContent = `Grade ${grade} - ${status}`;
    });
</script>$k$, 4),
    ($k$Loops$k$, $k$Loops repeat code without writing it many times.

- `for` loop: best when you know how many times to repeat. It has a start, a condition and a step: `for (let i = 0; i < 5; i++)`.
- `while` loop: repeats as long as a condition is true. Make sure the condition eventually becomes false, or the loop never ends.
- `for...of` loop: goes through each item of an array: `for (const item of items)`.
- `forEach`: an array method that runs a function for every item.

## Controlling loops
- `break` stops the loop completely.
- `continue` skips to the next round.$k$, $k$<ul id="list"></ul>
<p id="evens"></p>

<script>
    const topics = ["HTML", "CSS", "JavaScript"];
    const list = document.getElementById("list");

    for (const topic of topics) {
        const li = document.createElement("li");
        li.textContent = topic;
        list.appendChild(li);
    }

    let evens = [];
    for (let i = 1; i <= 10; i++) {
        if (i % 2 !== 0) continue;
        evens.push(i);
    }
    document.getElementById("evens").textContent = "Even numbers: " + evens.join(", ");
</script>$k$, 5),
    ($k$Functions$k$, $k$A function is a reusable block of code that performs a task. You define it once and call it whenever you need it.

## Declaring functions
- Function declaration: `function greet(name) { return "Hi " + name; }`
- Arrow function: `const greet = (name) => "Hi " + name;`

## Parameters and return values
- Parameters are the inputs listed in the parentheses.
- `return` sends a value back to whoever called the function. Code after `return` does not run.
- Parameters can have default values: `function greet(name = "Student")`.

## Why use functions?
They keep code organised, avoid repetition and make programs easier to test. Give each function one clear job and a descriptive name.$k$, $k$<p id="out"></p>

<script>
    function calculatePercentage(score, total) {
        if (total === 0) return 0;
        return Math.round((score / total) * 100);
    }

    const greet = (name = "Student") => `Welcome, ${name}!`;

    document.getElementById("out").textContent =
        `${greet("Ali")} You scored ${calculatePercentage(4, 5)}%.`;
</script>$k$, 6),
    ($k$Arrays and Objects$k$, $k$Arrays and objects store collections of data.

## Arrays
An array is an ordered list: `const colors = ["red", "green", "blue"];`

- Items are accessed by index, starting at 0: `colors[0]` is "red".
- `length` gives the number of items.
- `push()` adds to the end, `pop()` removes from the end.
- `map()` creates a new array by transforming each item.
- `filter()` keeps only the items that pass a test.

## Objects
An object stores data as key-value pairs: `const student = { name: "Sara", age: 20 };`

- Read a value with dot notation: `student.name`.
- Add or change a value: `student.course = "CSS";`.

Arrays of objects are very common, for example a list of lessons from an API.$k$, $k$<ul id="list"></ul>

<script>
    const lessons = [
        { title: "Intro to HTML", minutes: 10, done: true },
        { title: "CSS Selectors", minutes: 15, done: false },
        { title: "JS Functions", minutes: 20, done: true }
    ];

    const completed = lessons.filter(lesson => lesson.done);
    const titles = completed.map(lesson => `${lesson.title} (${lesson.minutes} min)`);

    document.getElementById("list").innerHTML =
        titles.map(t => `<li>${t}</li>`).join("");
</script>$k$, 7),
    ($k$DOM Manipulation$k$, $k$The DOM (Document Object Model) is the browser's live, tree-shaped representation of your HTML. JavaScript can read and change it to update the page instantly.

## Finding elements
- `document.getElementById("id")` finds one element by id.
- `document.querySelector(".card")` finds the first match for any CSS selector.
- `document.querySelectorAll("li")` finds all matches.

## Changing elements
- `element.textContent = "..."` changes the text safely.
- `element.style.color = "red"` changes a style directly.
- `element.classList.add("active")`, `.remove()` and `.toggle()` change classes. This is usually better than editing styles directly.
- `element.setAttribute("src", "...")` changes an attribute.

## Creating elements
`document.createElement("li")` makes a new element, and `parent.appendChild(child)` adds it to the page.

Prefer `textContent` over `innerHTML` when inserting user input, to avoid security problems.$k$, $k$<style>
    .highlight { background: #0aa5b8; color: white; padding: 4px 8px; border-radius: 4px; }
</style>

<h2 id="heading">Original heading</h2>
<ul id="list"><li>First item</li></ul>

<script>
    const heading = document.getElementById("heading");
    heading.textContent = "Changed by JavaScript";
    heading.classList.add("highlight");

    const newItem = document.createElement("li");
    newItem.textContent = "Added with createElement";
    document.getElementById("list").appendChild(newItem);
</script>$k$, 8),
    ($k$Events$k$, $k$Events are things that happen on the page: a click, a key press, a form submission, the mouse moving. JavaScript can listen for events and run code in response.

## Listening for events
`element.addEventListener("click", function)` runs the function every time the element is clicked.

## Common events
- `click` on buttons and links.
- `input` fires every time the value of a text field changes.
- `submit` fires when a form is sent.
- `keydown` fires when a key is pressed.
- `mouseover` fires when the mouse enters an element.

## The event object
The listener receives an event object with details. `event.target` is the element that triggered it, and `event.preventDefault()` stops the default action, such as a form reloading the page.$k$, $k$<button id="counterBtn">Clicked 0 times</button>
<p><input id="nameInput" placeholder="Type your name"></p>
<p id="preview">Hello, ...</p>

<script>
    let count = 0;
    const button = document.getElementById("counterBtn");

    button.addEventListener("click", () => {
        count++;
        button.textContent = `Clicked ${count} times`;
    });

    document.getElementById("nameInput").addEventListener("input", (event) => {
        document.getElementById("preview").textContent = `Hello, ${event.target.value || "..."}`;
    });
</script>$k$, 9)
) as v(title, content, code_example, lesson_order)
where c.slug = 'javascript'
  and not exists (select 1 from public.lessons l where l.course_id = c.id);

-- JAVASCRIPT quiz questions
insert into public.exercises (course_id, question, option_a, option_b, option_c, option_d, correct_answer, explanation)
select c.id, v.question, v.a, v.b, v.c, v.d, v.correct, v.explanation
from public.courses c
cross join (values
    ($k$Which keyword declares a variable that cannot be reassigned?$k$, $k$let$k$, $k$var$k$, $k$const$k$, $k$static$k$, $k$C$k$, $k$const creates a binding that cannot be reassigned. Use let when the value needs to change.$k$),
    ($k$What is the result of "5" === 5?$k$, $k$true$k$, $k$false$k$, $k$undefined$k$, $k$An error$k$, $k$B$k$, $k$=== checks value and type. A string and a number are different types, so the result is false.$k$),
    ($k$What does array.filter() return?$k$, $k$The first matching item$k$, $k$A new array with only the items that pass the test$k$, $k$The number of items$k$, $k$The original array, modified$k$, $k$B$k$, $k$filter() returns a new array containing only the items for which the callback returns true.$k$),
    ($k$Which method finds an element using any CSS selector?$k$, $k$document.getElement()$k$, $k$document.querySelector()$k$, $k$document.findElement()$k$, $k$document.selector()$k$, $k$B$k$, $k$querySelector() accepts any CSS selector and returns the first matching element.$k$),
    ($k$How do you stop a form from reloading the page on submit?$k$, $k$event.stop()$k$, $k$return false in HTML$k$, $k$event.preventDefault()$k$, $k$form.cancel()$k$, $k$C$k$, $k$event.preventDefault() inside the submit listener stops the browser's default behaviour.$k$),
    ($k$What will this print: console.log(typeof 42)?$k$, $k$"number"$k$, $k$"integer"$k$, $k$"string"$k$, $k$"42"$k$, $k$A$k$, $k$JavaScript has a single number type for integers and decimals, so typeof 42 is "number".$k$)
) as v(question, a, b, c, d, correct, explanation)
where c.slug = 'javascript'
  and not exists (select 1 from public.exercises e where e.course_id = c.id);
