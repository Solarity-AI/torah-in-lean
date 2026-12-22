// SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
// SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
// Shows docs/site.json (printed by Lean) and docs/page.json (from data/claims.json).
"use strict";
const $ = (id) => document.getElementById(id);
const FILTERS = ["q", "topic", "school", "sort"];

/** el("p", "muted", "text", child…): text is always set as text, never as HTML. */
function el(tag, cls, ...kids) {
  const e = document.createElement(tag);
  if (cls) e.className = cls;
  e.append(...kids.filter((k) => k !== null && k !== undefined));
  return e;
}
function link(href, text) {
  const a = el("a", "", text);
  if (/^https:\/\//.test(href)) a.href = href;
  return a;
}
function card(title, count, body, open) {
  const d = el("details", "card", el("summary", "", el("span", "card-title", title), el("span", "count", count)), body);
  d.open = Boolean(open);
  return d;
}
/** Text whose dates (2026-04-02) never break across 2 lines. */
function dated(c) {
  if (typeof c !== "string") return [c];
  return c.split(/(\d{4}-\d{2}-\d{2})/).filter(Boolean).map((x) => /^\d{4}-/.test(x) ? el("span", "whole", x) : x);
}
/** On a phone each row becomes a small card, where every cell carries the name of its column. */
function table(columns, rows) {
  const cell = (c, i) => { const td = el("td", "", ...dated(c)); td.dataset.label = columns[i]; return td; };
  return el("div", "scroll stack", el("table", "", el("thead", "", el("tr", "", ...columns.map((c) => el("th", "", c)))),
    el("tbody", "", ...rows.map((r) => el("tr", "", ...r.map(cell))))));
}
const many = (n, one, more) => `${n.toLocaleString("en-US")} ${n === 1 ? one : more}`;

/** Why a pinned text shows nothing at a verse: it leaves the verse out, joins it to the one before, or numbers it in its own way. */
function missing(page, site, key) {
  const has = new Set((site.verses[key] || []).map((v) => v.text));
  const why = (t) => (t.joined || []).includes(key) ? "this edition prints the verse together with the one before it"
    : (t.absent || []).includes(key) ? "this edition leaves the verse out" : "numbers this verse in its own way";
  return page.texts.filter((t) => !has.has(t.id) && (t.absent || t.joined || t.own_numbers)).map((t) => el("p", "meta", `${t.name}: ${why(t)}`));
}
function verses(page, site, keys) {
  const names = Object.fromEntries(site.texts.map((t) => [t.id, t]));
  return el("div", "verses", ...keys.map((k) => {
    const shown = (site.verses[k] || []).map((v, i) => {
      const p = el("p", "", i === 0 ? el("b", "", k) : null, v.verse);
      p.lang = names[v.text].language;
      p.dir = "auto";
      p.title = names[v.text].name;
      return p;
    });
    return el("div", "verse", ...(shown.length ? shown : [el("p", "", el("b", "", k))]), ...missing(page, site, k));
  }));
}
function reading(site, r) {
  const n = site.schools.findIndex((s) => s.id === r.school);
  return el("article", "reading",
    el("span", `chip s${n % 4}`, site.schools[n].name),
    el("h3", "", r.scholar),
    el("p", "", r.claim),
    ...r.rules.map((x) => el("p", "meta", `Rule: ${x.act} is ${x.value} for ${x.who}${x.conds.length ? ` when ${x.conds.join(" and ")}` : ""}`)),
    el("p", "meta", `${r.verses.join(", ")} · ${r.work}, ${r.locator} · `, link(r.url, "source")),
    el("p", "meta", r.check === "agreed" ? "A 2nd reader agreed with this paraphrase" : "No 2nd reader yet"));
}

function start(site, page) {
  $("repo").href = `https://github.com/Solarity-AI/${page.repo}`;
  for (const x of page.pages) { const a = el("a", "", x.title); a.href = x.path; $("pages").append(a); }
  const t = site.totals;
  const stats = [[page.proved.length, "claims proven in Lean"], [t.verses, `verses in ${many(t.chapters, "chapter", "chapters")}`],
    [t.readings, `cited readings on ${many(t.topics, "topic", "topics")}`], [site.schools.length, "schools side by side"]];
  $("stats").append(...stats.map(([n, s]) => el("div", "stat", el("b", "", n.toLocaleString("en-US")), el("span", "", s))));

  const file = (c) => link(`https://github.com/Solarity-AI/${page.repo}/blob/main/${c.file}`, c.file);
  $("claims").append(...page.proved.filter((c) => c.headline).map((c) =>
    el("article", "claim", el("p", "", c.claim), el("p", "meta", el("code", "", c.theorem), el("br"), file(c)))));
  const rest = page.proved.filter((c) => !c.headline);
  if (rest.length) {
    const rows = rest.map((c) => [c.claim, el("code", "", c.theorem), file(c)]);
    $("limits").before(card("More proven claims", many(rest.length, "claim", "claims"), el("div", "card-body", table(["Claim", "Theorem", "File"], rows))));
  }
  $("limits-count").textContent = many(page.notProved.length, "limit", "limits");
  $("limits-body").append(table(["Not proven", "Why"], page.notProved.map((c) => [c.claim, c.why])));

  if (!site.tables.length) $("tables-section").remove();
  else $("tables").append(...site.tables.map((x) => card(x.title, many(x.rows.length, "row", "rows"),
    el("div", "card-body", x.note ? el("p", "muted", x.note) : null, table(x.columns, x.rows)))));

  $("sources").append(...page.texts.map((x) => {
    const n = site.texts.find((s) => s.id === x.id).units;
    return card(x.name, many(n, "line", "lines"), el("div", "card-body", el("p", "", `License: ${x.license}`), el("p", "", link(x.source, x.source)),
      x.own_numbers ? el("p", "", `This text counts its verses in its own way from ${x.own_numbers.join(", ")} to the end of that chapter.`) : null,
      x.joined ? el("p", "", `This edition prints ${many(x.joined.length, "verse", "verses")} together with the verse before: ${x.joined.join(", ")}.`) : null,
      x.absent ? el("p", "", `This edition leaves out ${many(x.absent.length, "verse", "verses")}: ${x.absent.join(", ")}.`) : null,
      el("p", "muted", "The full text is pinned in the repo. This page shows only the verses the topics name.")));
  }));

  const option = (value, text) => { const o = el("option", "", text); o.value = value; return o; };
  $("topic").append(option("", "All topics"), ...site.topics.map((x) => option(x.id, x.title)));
  $("school").append(option("", "All schools"), ...site.schools.map((x) => option(x.id, x.name)));
  const asked = new URLSearchParams(location.search);
  for (const f of FILTERS) if (asked.has(f)) $(f).value = asked.get(f);
  if (!$("sort").value) $("sort").value = "school";

  const names = Object.fromEntries(site.schools.map((s) => [s.id, s.name.toLowerCase().split(/[^\p{L}\p{N}]+/u)]));
  const has = (x, r, w) => `${r.scholar} ${r.work} ${r.locator} ${r.claim} ${r.verses.join(" ")} ${x.title}`.toLowerCase().includes(w)
    || names[r.school].some((n) => n.startsWith(w));
  let wasNarrowed = false;
  function show() {
    const words = $("q").value.toLowerCase().split(/\s+/).filter(Boolean);
    const topic = $("topic").value, school = $("school").value, sort = $("sort").value;
    const place = (v) => { const [b, cv] = v.split(" "); const [c, n] = cv.split(":").map(Number); return site.books.findIndex((x) => x.id === b) * 1e8 + c * 1e4 + n; };
    const order = {
      school: (a, b) => site.schools.findIndex((s) => s.id === a.school) - site.schools.findIndex((s) => s.id === b.school),
      verse: (a, b) => place(a.verses[0]) - place(b.verses[0]),
      scholar: (a, b) => a.scholar.localeCompare(b.scholar),
    }[sort];
    const narrowed = Boolean(words.length || topic || school);
    // A new order keeps the topics open that were open; clearing a search closes what it had opened.
    const open = new Set([...document.querySelectorAll("#topics details[open] .card-title")].map((e) => e.textContent));
    let found = 0;
    const cards = [];
    for (const x of site.topics) {
      if (topic && x.id !== topic) continue;
      const hits = x.readings.filter((r) => (!school || r.school === school) &&
        words.every((w) => has(x, r, w)));
      if (!hits.length) continue;
      found += hits.length;
      const body = el("div", "card-body", el("p", "", x.summary), verses(page, site, x.keyVerses),
        el("div", "readings", ...[...hits].sort(order).map((r) => reading(site, r))),
        ...x.tensions.map((n) => el("p", "tension", `Apparent tension: ${n.summary}`,
          ...n.resolutions.map((s) => el("span", "meta", ` Resolved by ${s.kind}: ${s.note}`)))));
      cards.push(card(x.title, `${many(hits.length, "reading", "readings")} · ${many(x.tensions.length, "tension", "tensions")}`, body,
        narrowed || (!wasNarrowed && open.has(x.title))));
    }
    wasNarrowed = narrowed;
    $("topics").replaceChildren(...(cards.length ? cards : [el("p", "empty", "No reading matches. Clear the filters to see all of them.")]));
    $("count").textContent = `${found} of ${many(t.readings, "reading", "readings")}`;
    const now = new URLSearchParams();
    for (const f of FILTERS) if ($(f).value && !(f === "sort" && sort === "school")) now.set(f, $(f).value);
    history.replaceState(null, "", now.size ? `?${now}` : location.pathname);
  }
  for (const f of FILTERS) $(f).addEventListener("input", show);
  $("clear").addEventListener("click", () => { for (const f of FILTERS) $(f).value = f === "sort" ? "school" : ""; show(); });
  show();
}

Promise.all(["site.json", "page.json"].map((f) => fetch(f).then((r) => { if (!r.ok) throw new Error(f); return r.json(); })))
  .then(([site, page]) => start(site, page))
  .catch(() => { $("count").textContent = "The readings did not load. Reload the page, or run bash start.sh --serve on your computer."; });
