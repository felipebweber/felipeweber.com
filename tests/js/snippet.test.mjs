// Unit test for the search snippet highlighter (no DOM needed).
import { snippet } from "../../assets/js/search.js";
import assert from "node:assert/strict";

const doc = { content: "Use <b> & build a module" };

// Later terms must not match inside <mark> tags or entities added earlier.
const out = snippet(doc, "build a");
assert.ok(!/<m<mark>|&<mark>/.test(out), `markup corrupted: ${out}`);
assert.ok(out.includes("<mark>build</mark>"), `term not highlighted: ${out}`);
assert.ok(out.includes("&lt;b&gt; &amp;"), `text not escaped: ${out}`);

// Query terms are matched literally, never as markup.
assert.ok(!snippet({ content: "x" }, "<img>").includes("<img>"));
console.log("ok");
