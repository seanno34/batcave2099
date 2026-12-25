const fs = require("fs");
const text = fs.readFileSync(process.argv[2], "utf8");
const spots = [
  { name: "m1", o: [-97.9253, 2894.52, 16], yaw: 318.281 },
  { name: "m2", o: [2830, 2863, 232.5], yaw: 225 },
  { name: "m3", o: [2435.55, 2206.29, 162.022], yaw: 234.885 }
];

const brushes = [];
const re = /\(\s*([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s*\)\s*\(\s*([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s*\)\s*\(\s*([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s*\)\s+(\S+)/g;
// Too coarse to parse every brush. Instead collect plane points grouped by brush blocks.
const blocks = text.split("// brush ");
for (const block of blocks) {
  const pts = [];
  let mat = "";
  const lines = block.split(/\r?\n/);
  for (const line of lines) {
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
console.log("brushes", brushes.length);

function near(b, o, r) {
  return o[0] >= b.min[0] - r && o[0] <= b.max[0] + r && o[1] >= b.min[1] - r && o[1] <= b.max[1] + r && o[2] >= b.min[2] - 40 && o[2] <= b.max[2] + 40;
}

for (const s of spots) {
  console.log("\n==", s.name, "yaw", s.yaw);
  const hits = brushes.filter((b) => near(b, s.o, 80));
  hits.sort((a, b) => (a.max[2] - a.min[2]) - (b.max[2] - b.min[2]));
  for (const b of hits.slice(0, 12)) {
    console.log(b.mat, "min", b.min.map((v) => v.toFixed(1)).join(","), "max", b.max.map((v) => v.toFixed(1)).join(","), "size", b.max.map((v, i) => (v - b.min[i]).toFixed(1)).join(","));
  }
}
