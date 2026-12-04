import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../..");
const appPath = path.join(root, "FocusFlow.html");
const html = fs.readFileSync(appPath, "utf8");
const errors = [];
const passes = [];

function check(name, condition, detail = "") {
  if (condition) {
    passes.push(name);
  } else {
    errors.push(`${name}${detail ? ` — ${detail}` : ""}`);
  }
}

check("FocusFlow.html exists and is a single file", html.startsWith("<!DOCTYPE html>"));
check("File size above 300 KB", fs.statSync(appPath).size > 300 * 1024, `${fs.statSync(appPath).size} bytes`);
check("Title present", /<title>FocusFlow · 专注与节律<\/title>/.test(html));
check("Chinese default language", /<html[^>]+lang="zh-CN"/.test(html));
check("Viewport meta present", /name="viewport"/.test(html));
check("No external script src", !/<script[^>]+\bsrc\s*=/i.test(html));
check("No external stylesheet link", !/<link[^>]+rel=["']stylesheet["'][^>]*>/i.test(html));
check("No CSS @import", !/@import\s+url/i.test(html));
check("No external image URL", !/<img[^>]+src=["']https?:/i.test(html));

const scriptBlocks = [...html.matchAll(/<script(?![^>]*\bsrc=)[^>]*>([\s\S]*?)<\/script>/gi)];
check("Inline script found", scriptBlocks.length >= 1, `${scriptBlocks.length} blocks`);
for (const [index, block] of scriptBlocks.entries()) {
  try {
    new vm.Script(block[1], { filename: `FocusFlow.inline.${index}.js` });
  } catch (error) {
    errors.push(`Inline script syntax error: ${error.message}`);
  }
}
check("Inline scripts parse", !errors.some(item => item.startsWith("Inline script syntax error")));

const requiredMarkers = [
  ["Timestamp-based timer", /endsAt/],
  ["localStorage storage key", /focusflow:v2:state/],
  ["IndexedDB audio", /focusflow-audio/],
  ["Web Audio API", /AudioContext/],
  ["Notification API", /Notification/],
  ["JSON export", /exportData/],
  ["JSON import", /importDataFile/],
  ["Schema version", /SCHEMA_VERSION\s*=\s*2/],
  ["Reduced motion", /prefers-reduced-motion/],
  ["Four theme palettes", /data-theme="night"/],
  ["Sleep cross-midnight handling", /countCrossMidnightSleep/],
  ["Mood log", /moodLogs/],
  ["Stats chart", /focusTrendChart|chart/],
  ["Mini timer", /FocusFlowMiniTimer/],
  ["Immersive mode", /immersiveView/]
];
for (const [name, pattern] of requiredMarkers) check(name, pattern.test(html));

const dialogs = [...html.matchAll(/<dialog\b/g)];
check("Dialog coverage", dialogs.length >= 10, `${dialogs.length} dialogs`);

const schemaPath = path.join(root, "integration/schemas/focusflow.schema.json");
check("JSON Schema exists", fs.existsSync(schemaPath));
if (fs.existsSync(schemaPath)) {
  try {
    const schema = JSON.parse(fs.readFileSync(schemaPath, "utf8"));
    check("JSON Schema parses", schema.title === "FocusFlow Export v2");
  } catch (error) {
    errors.push(`JSON Schema parse error: ${error.message}`);
  }
}

const forbidden = [
  [/C:\\Users\\/i, "absolute Windows user path"],
  [/C:\/Users\//i, "absolute Windows user path"],
  [/gh[pousr]_[A-Za-z0-9]{20,}/, "GitHub token pattern"],
  [/AKIA[0-9A-Z]{16}/, "AWS access key pattern"],
  [/sk-[A-Za-z0-9]{20,}/, "API secret key pattern"],
  [/BEGIN (RSA |EC )?PRIVATE KEY/, "private key block"],
  [/https?:\/\/(?!www\.w3\.org\/2000\/svg|127\.0\.0\.1|localhost)[^"' <>]+/i, "unexpected external URL"]
];
for (const [pattern, label] of forbidden) {
  check(`No ${label}`, !pattern.test(html));
}

const publicFiles = ["README.md", "README_EN.md", "DESIGN.md", "TEST_REPORT.md", "CHANGELOG.md", "LICENSE"];
for (const file of publicFiles) {
  check(`Public file exists: ${file}`, fs.existsSync(path.join(root, file)));
}

console.log(`Static check: ${passes.length} passed, ${errors.length} failed`);
if (errors.length) {
  for (const error of errors) console.error(`FAIL ${error}`);
  process.exit(1);
}
console.log("PASS all static checks");
