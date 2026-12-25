const fs = require("fs");
const mapPath = process.argv[2];
let text = fs.readFileSync(mapPath, "utf8");
const nl = text.includes("\r\n") ? "\r\n" : "\n";

function shift(origin, yaw, dist) {
  const r = yaw * Math.PI / 180;
  return [origin[0] + Math.cos(r) * dist, origin[1] + Math.sin(r) * dist, origin[2]];
}

const moves = [
  { from: "-97.9253 2894.52 16", yaw: 318.281, origin: [-97.9253, 2894.52, 16] },
  { from: "2830 2863 232.5", yaw: 225, origin: [2830, 2863, 232.5] }
];
const placed = [
  { origin: [-97.9253, 2894.52, 16], yaw: 318.281, shift: 16.5 },
  { origin: [2830, 2863, 232.5], yaw: 225, shift: 16.5 },
  { origin: [2435.55, 2206.29, 162.022], yaw: 234.885, shift: 0 }
];

for (const move of moves) {
  const next = shift(move.origin, move.yaw, 16.5);
  const formatted = next.map((v, i) => i === 2 ? String(move.origin[2]) : v.toFixed(2)).join(" ");
  if (!text.includes(`"origin" "${move.from}"`)) throw new Error("missing origin " + move.from);
  text = text.replace(`"origin" "${move.from}"`, `"origin" "${formatted}"`);
}
placed[0].placed = shift(placed[0].origin, placed[0].yaw, 16.5);
placed[1].placed = shift(placed[1].origin, placed[1].yaw, 16.5);
placed[2].placed = placed[2].origin;

const modelNeedle = `"model" "p7_cai_ticket_kiosk_theatre"`;
const count = text.split(modelNeedle).length - 1;
if (count !== 3) throw new Error("expected 3 kiosks, found " + count);
text = text.split(modelNeedle).join(`"model" "p7_zm_batcave2099_batfizz"`);

function corners(origin, yaw) {
  const local = [[-2, -25.27], [-2, 25.27], [35.23, 25.27], [35.23, -25.27]];
  const r = yaw * Math.PI / 180;
  const c = Math.cos(r), s = Math.sin(r);
  return local.map(([x, y]) => [origin[0] + x * c - y * s, origin[1] + x * s + y * c]);
}
function face(points) {
  return " " + points.map((p) => `( ${p[0].toFixed(3)} ${p[1].toFixed(3)} ${p[2].toFixed(3)} )`).join(" ") + " clip 64 64 0 0 0 0 lightmap_gray 16384 16384 0 0 0 0";
}

let brushNum = 1250;
let brushes = "";
placed.forEach((spot, i) => {
  const c = corners(spot.placed, spot.yaw);
  const z0 = spot.placed[2];
  const z1 = z0 + 96;
  const top = c.map((p) => [p[0], p[1], z1]);
  const bot = c.map((p) => [p[0], p[1], z0]);
  brushes += `// brush ${brushNum++}${nl}{${nl} guid "{C2099D60-0001-4000-8000-00000000000${i + 1}}"${nl}`;
  brushes += face([top[0], top[1], top[2]]) + nl;
  brushes += face([bot[0], bot[2], bot[1]]) + nl;
  for (let e = 0; e < 4; e++) {
    const a = bot[e];
    const b = bot[(e + 1) % 4];
    brushes += face([a, b, [b[0], b[1], z1]]) + nl;
  }
  brushes += `}${nl}`;
});

const marker = `${nl}}${nl}// entity 1${nl}`;
const at = text.indexOf(marker);
if (at < 0) throw new Error("worldspawn end missing");
text = text.slice(0, at) + nl + brushes + text.slice(at);
fs.writeFileSync(mapPath, text);
console.log(placed.map((p) => p.placed.map((v) => v.toFixed(2)).join(" ")).join(" | "));
