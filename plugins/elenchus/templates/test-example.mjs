// Format of every Elenchus test: one command, sheet cases + edge cases, expected value and WHY, ✓/✗ per line.
// Run: node test-example.mjs
//
// Replace `underTest` with an import of the learner's code, e.g.
//   import { rewrite as underTest } from "./url-rewrite.mjs";
// Keep the learner's file untouched: the test only reads it.

const FILE_ENDINGS = ["pdf", "html", "css", "js", "png"];
function underTest(uri) {
  // Stand-in so this example runs on its own: a URL-to-key rule.
  if (uri.endsWith("/")) return uri + "index.html";
  const last = uri.split("/").pop();
  const dot = last.lastIndexOf(".");
  return dot !== -1 && FILE_ENDINGS.includes(last.slice(dot + 1).toLowerCase()) ? uri : uri + "/index.html";
}

const cases = [
  // [input, expected, why it is a case]
  ["/", "/index.html", "sheet: root"],
  ["/services", "/services/index.html", "sheet: page without slash"],
  ["/services/", "/services/index.html", "sheet: page with slash"],
  ["/blog.new", "/blog.new/index.html", "sheet: a dot does not make a file"],
  ["/downloads/whitepaper.pdf", "/downloads/whitepaper.pdf", "sheet: file stays unchanged"],
  ["/Downloads/X.PDF", "/Downloads/X.PDF", "edge: upper-case ending"],
  ["/blog.new/pdf", "/blog.new/pdf/index.html", "edge: page NAMED like an ending, no dot in its segment"],
];

let failed = 0;
for (const [input, expected, why] of cases) {
  let actual;
  try { actual = underTest(input); } catch (e) { actual = `threw ${e.message}`; }
  const ok = actual === expected;
  if (!ok) failed++;
  console.log(`${ok ? "✓" : "✗"} ${String(input).padEnd(27)} -> ${String(actual).padEnd(28)} ${ok ? "" : `expected ${expected}  `}(${why})`);
}
console.log(failed ? `\n${failed} of ${cases.length} failed` : `\nall ${cases.length} passed`);
process.exitCode = failed ? 1 : 0;
