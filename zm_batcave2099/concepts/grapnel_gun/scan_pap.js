const fs = require("fs");
const text = fs.readFileSync(process.argv[2], "utf8");
const o = [2811.07, 2683.73, 240];
const blocks = text.split("// brush ");
const brushes = [];
for (const block of blocks) {
  const pts = [];
  let mat = "";
  for (const line of block.split(/\r?\n/)) {
    const m = line.match(/\(\s*([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s*\)\s*\(\s*([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s*\)\s*\(\s*([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s*\)\s+(\S+)/);
    if (!m) continue;
    mat = m[10];
    for (let i = 1; i <= 9; i += 3) pts.push([+m[i], +m[i + 1], +m[i + 2]]);
  }
  if (pts.length < 4) continue;
  const min = [Infinity, Infinity, Infinity];
  const max = [-Infinity, -Infinity, -Infinity];
  for (const p of pts) for (let a = 0; a < 3; a++) { min[a] = Math.min(min[a], p[a]); max[a] = Math.max(max[a], p[a]); }
  brushes.push({ min, max, mat });
}
const hits = brushes.filter((b) => o[0] >= b.min[0] - 180 && o[0] <= b.max[0] + 180 && o[1] >= b.min[1] - 180 && o[1] <= b.max[1] + 180 && o[2] >= b.min[2] - 20 && o[2] <= b.max[2] + 20 && b.mat.indexOf("fog") < 0 && b.mat !== "volume" && b.mat !== "sun_volume");
for (const b of hits) {
  console.log(b.mat, "min", b.min.map((v) => v.toFixed(1)).join(","), "max", b.max.map((v) => v.toFixed(1)).join(","), "size", b.max.map((v, i) => (v - b.min[i]).toFixed(1)).join(","));
}
