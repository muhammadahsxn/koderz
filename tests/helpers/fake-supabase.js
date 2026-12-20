/**
 * A small pretend Supabase for the tests: tables in memory, two users, and the
 * same permissions as the real database. Nothing here reaches the internet.
 *
 * Login tokens:  "student" and "admin".  Any other token is refused.
 */
const now = () => new Date().toISOString();

// The grants and RLS policies of database/migrations, in short.
// own: only rows with the user's id.  adminOnly: only admins may do this.
const USER_RIGHTS = {
    profiles: { select: "ownOrAdmin", update: "own" },
    courses: { select: "all" },
    lessons: { select: "all", insert: "adminOnly", update: "adminOnly", delete: "adminOnly" },
    lesson_progress: { select: "own", insert: "own", update: "own", delete: "own" },
    quiz_attempts: { select: "ownOrAdmin" },
    practice_progress: { select: "own", insert: "own", update: "own" }
    // exercises, challenges, game_levels, playground_templates: nothing, on purpose
};

function createTables() {
    const question = (id, course_id, correct_answer) => ({
        id, course_id, question: `Question ${id}?`, correct_answer, explanation: `Because ${correct_answer}.`,
        option_a: "One", option_b: "Two", option_c: "Three", option_d: "Four"
    });
    return {
        profiles: [
            { id: "student", full_name: "Test Student", email: "student@example.com", role: "student", avatar_url: null, created_at: now() },
            { id: "admin", full_name: "Test Admin", email: "admin@example.com", role: "admin", avatar_url: null, created_at: now() }
        ],
        courses: [
            { id: 1, slug: "html", title: "HTML", description: "Structure", course_order: 1 },
            { id: 2, slug: "css", title: "CSS", description: "Style", course_order: 2 }
        ],
        lessons: [1, 2, 3].map(id => ({
            id, course_id: 1, title: `Lesson ${id}`, content: "Some lesson text.", code_example: "<p>Hi</p>", lesson_order: id, updated_at: now()
        })),
        // 20 questions, so a quiz of 15 has to leave some out
        exercises: Array.from({ length: 20 }, (_, index) => question(index + 1, 1, "ABCD"[index % 4])),
        lesson_progress: [],
        quiz_attempts: [],
        practice_progress: [],
        challenges: [{
            id: 1, language: "html", difficulty: 2, title: "A heading", task: "Write a heading.", hint: "", page_html: "",
            starter: "", solution: "SECRET SOLUTION", checks: [{ text: "Has a heading", test: "true" }], sort_order: 1
        }],
        game_levels: [{
            id: 1, title: "First flight", teaches: "commands", goal: "Reach the flower.", starter: "", solution: "SECRET SOLUTION",
            start_x: 0, start_y: 0, direction: 1, par: 2, maps: [["..1"]], sort_order: 1
        }],
        playground_templates: [{ id: 1, name: "Hello", about: "", tone: "html", html: "<h1>Hi</h1>", css: "", js: "", sort_order: 1 }]
    };
}

let tables = createTables();
let pictures = {};
const missing = new Set(); // tables that "were not created yet"

const roleOf = userId => tables.profiles.find(profile => profile.id === userId)?.role;
const ownerColumn = table => table === "profiles" ? "id" : "user_id";

/** One query. userId is null for the server's own client, which may do everything. */
class Query {
    constructor(table, userId) {
        Object.assign(this, { table, userId, action: "select", filters: [], orders: [], conflict: "id" });
    }
    select(columns = "*", { head = false } = {}) {
        this.head = head;
        this.columns = columns;
        return this;
    }
    insert(values) { return this.write("insert", values); }
    update(values) { return this.write("update", values); }
    upsert(values, { onConflict }) { this.conflict = onConflict; return this.write("upsert", values); }
    delete() { return this.write("delete"); }
    write(action, values) { this.action = action; this.values = values; return this; }
    eq(column, value) { this.filters.push(row => row[column] === value); return this; }
    order(column, { ascending = true } = {}) { this.orders.push([column, ascending ? 1 : -1]); return this; }
    limit(count) { this.max = count; return this; }
    single() { this.one = true; return this; }
    maybeSingle() { return this.single(); }
    then(resolve, reject) { return Promise.resolve().then(() => this.run()).then(resolve, reject); }

    refuse() { return { data: null, error: { code: "42501", message: `permission denied for table ${this.table}` } }; }

    run() {
        if (missing.has(this.table)) {
            return { data: null, status: 404, error: { code: "PGRST205", message: `Could not find the table 'public.${this.table}'` } };
        }
        const rows = tables[this.table];
        const kind = this.action === "upsert" ? "insert" : this.action;
        let visible = () => true;

        if (this.userId) {
            const right = USER_RIGHTS[this.table]?.[kind];
            const isAdmin = roleOf(this.userId) === "admin";
            if (!right || (right === "adminOnly" && !isAdmin)) return this.refuse();
            if (right === "own" || (right === "ownOrAdmin" && !isAdmin)) {
                visible = row => row[ownerColumn(this.table)] === this.userId;
            }
            if (kind === "insert" && !visible(this.values)) return this.refuse();
            // Column grants: nobody can change their own role
            if (this.table === "profiles" && kind === "update" && "role" in this.values) return this.refuse();
        }
        if (this.values?.course_id && !tables.courses.some(course => course.id === this.values.course_id)) {
            return { data: null, error: { code: "23503", message: "foreign key violation" } };
        }

        const matches = row => visible(row) && this.filters.every(filter => filter(row));
        let result;
        if (kind === "insert") {
            const keys = this.conflict.split(",");
            let row = this.action === "upsert" && rows.find(item => keys.every(key => item[key] === this.values[key]));
            if (row) Object.assign(row, this.values);
            else {
                row = { id: Math.max(0, ...rows.map(item => item.id)) + 1, attempted_at: now(), updated_at: now(), ...this.values };
                rows.push(row);
            }
            result = [row];
        } else {
            result = rows.filter(matches);
            if (kind === "update") result.forEach(row => Object.assign(row, this.values));
            if (kind === "delete") tables[this.table] = rows.filter(row => !matches(row));
        }
        return this.answer(result);
    }

    answer(rows) {
        const sorted = [...rows].sort((a, b) => {
            for (const [column, way] of this.orders) if (a[column] !== b[column]) return a[column] < b[column] ? -way : way;
            return 0;
        });
        const data = sorted.slice(0, this.max).map(row => this.pick(row));
        return { data: this.head ? null : this.one ? data[0] || null : data, count: rows.length, error: null };
    }

    // Only the columns that were asked for, so a test notices one too many
    pick(row) {
        const full = { ...row, courses: tables.courses.find(course => course.id === row.course_id) };
        if (!this.columns || this.columns === "*") return { ...row };
        const names = this.columns.replace(/\([^)]*\)/g, "").split(",").map(name => name.trim());
        return Object.fromEntries(names.map(name => {
            if (!(name in full)) throw new Error(`No column ${this.table}.${name}`);
            return [name, full[name]];
        }));
    }
}

const storage = {
    createBucket: async () => ({}),
    from: () => ({
        upload: async (path, data) => { pictures[path] = data; return {}; },
        getPublicUrl: path => ({ data: { publicUrl: `https://pictures.example/${path}` } }),
        list: async folder => ({ data: Object.keys(pictures).filter(path => path.startsWith(`${folder}/`)).map(path => ({ name: path.split("/")[1] })) }),
        remove: async paths => { paths.forEach(path => delete pictures[path]); return {}; }
    })
};

const clientFor = userId => ({ from: table => new Query(table, userId) });

module.exports = {
    // The same three things as backend/config/supabase.js
    supabase: {
        auth: {
            getUser: async token => ["student", "admin"].includes(token)
                ? { data: { user: { id: token, email: `${token}@example.com` } }, error: null }
                : { data: {}, error: { message: "bad token" } }
        }
    },
    supabaseAdmin: { ...clientFor(null), storage },
    createUserClient: token => clientFor(token),

    // For the tests
    reset() { tables = createTables(); pictures = {}; missing.clear(); },
    rows: table => tables[table],
    pictures: () => Object.keys(pictures),
    hideTable: table => missing.add(table)
};
