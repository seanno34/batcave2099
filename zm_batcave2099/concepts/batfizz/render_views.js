const fs = require("fs");
const zlib = require("zlib");
const { execFileSync } = require("child_process");

function loadFbx(path) {
  const buf = fs.readFileSync(path);
  let offset = 27;
  function readProp() {
    const type = String.fromCharCode(buf[offset++]);
    if (type === "Y") { const v = buf.readInt16LE(offset); offset += 2; return v; }
    if (type === "C") { const v = buf[offset]; offset += 1; return v; }
    if (type === "I") { const v = buf.readInt32LE(offset); offset += 4; return v; }
    if (type === "F") { const v = buf.readFloatLE(offset); offset += 4; return v; }
    if (type === "D") { const v = buf.readDoubleLE(offset); offset += 8; return v; }
    if (type === "L") { const v = buf.readBigInt64LE(offset); offset += 8; return v; }
    if (type === "S" || type === "R") {
      const len = buf.readUInt32LE(offset); offset += 4;
      const v = buf.subarray(offset, offset + len); offset += len;
      return type === "S" ? v.toString("utf8") : v;
    }
    if ("fdlib".includes(type)) {
      const count = buf.readUInt32LE(offset); offset += 4;
      const encoding = buf.readUInt32LE(offset); offset += 4;
      const compLen = buf.readUInt32LE(offset); offset += 4;
      let raw = buf.subarray(offset, offset + compLen); offset += compLen;
      if (encoding === 1) raw = zlib.inflateSync(raw);
      const out = new Array(count);
      for (let i = 0; i < count; i++) {
        if (type === "f") out[i] = raw.readFloatLE(i * 4);
        else if (type === "d") out[i] = raw.readDoubleLE(i * 8);
        else if (type === "i") out[i] = raw.readInt32LE(i * 4);
        else out[i] = raw[i];
      }
      return out;
    }
    throw new Error("prop " + type);
  }
  function readNode() {
    const end = buf.readUInt32LE(offset); offset += 4;
    const numProps = buf.readUInt32LE(offset); offset += 4;
    offset += 4;
    const nameLen = buf[offset++];
    if (end === 0) return null;
    const name = buf.subarray(offset, offset + nameLen).toString("utf8");
    offset += nameLen;
    const props = [];
    for (let i = 0; i < numProps; i++) props.push(readProp());
    const children = [];
    while (offset < end) {
      const child = readNode();
      if (!child) break;
      children.push(child);
    }
    offset = end;
    return { name, props, children };
  }
  const roots = [];
  while (offset < buf.length - 16) {
    const node = readNode();
    if (!node) break;
    roots.push(node);
  }
  const g = roots.find((n) => n.name === "Objects").children.find((n) => n.name === "Geometry");
  const child = (n, name) => n.children.find((c) => c.name === name);
  const uvLayer = g.children.find((c) => c.name === "LayerElementUV");
  return {
    verts: child(g, "Vertices").props[0],
    idx: child(g, "PolygonVertexIndex").props[0],
    uv: child(uvLayer, "UV").props[0],
    uvIndex: child(uvLayer, "UVIndex").props[0]
  };
}

const fbx = loadFbx(process.argv[2]);
const texPath = process.argv[3];
const outDir = process.argv[4];
const ffmpeg = process.argv[5];
const W = 512, H = 512;
const rawPath = outDir + "\\tex.rgb";
execFileSync(ffmpeg, ["-y", "-i", texPath, "-vf", "scale=512:512", "-f", "rawvideo", "-pix_fmt", "rgb24", rawPath]);
const tex = fs.readFileSync(rawPath);

function sample(u, v) {
  u = u - Math.floor(u);
  v = v - Math.floor(v);
  const x = Math.min(511, Math.max(0, Math.floor(u * 511)));
  const y = Math.min(511, Math.max(0, Math.floor((1 - v) * 511)));
  const i = (y * 512 + x) * 3;
  return [tex[i], tex[i + 1], tex[i + 2]];
}

const views = [
  { name: "negY", ax: 0, ay: 2, depth: 1, sign: -1 },
  { name: "posY", ax: 0, ay: 2, depth: 1, sign: 1 },
  { name: "negX", ax: 1, ay: 2, depth: 0, sign: -1 },
  { name: "posX", ax: 1, ay: 2, depth: 0, sign: 1 }
];

const faces = [];
let poly = [];
let corner = 0;
for (let i = 0; i < fbx.idx.length; i++) {
  let vi = fbx.idx[i];
  const end = vi < 0;
  if (end) vi = ~vi;
  poly.push({ vi, uv: fbx.uvIndex[corner] });
  corner++;
  if (end) {
    for (let t = 1; t < poly.length - 1; t++) faces.push([poly[0], poly[t], poly[t + 1]]);
    poly = [];
  }
}

for (const view of views) {
  const img = Buffer.alloc(W * H * 3, 40);
  const zbuf = new Float32Array(W * H).fill(-1e9);
  for (const tri of faces) {
    const pts = tri.map((c) => {
      const x = fbx.verts[c.vi * 3];
      const y = fbx.verts[c.vi * 3 + 1];
      const z = fbx.verts[c.vi * 3 + 2];
      const p = [x, y, z];
      return {
        sx: p[view.ax],
        sy: p[view.ay],
        d: p[view.depth] * view.sign,
        u: fbx.uv[c.uv * 2],
        v: fbx.uv[c.uv * 2 + 1]
      };
    });
    const minx = Math.min(pts[0].sx, pts[1].sx, pts[2].sx);
    const maxx = Math.max(pts[0].sx, pts[1].sx, pts[2].sx);
    const miny = Math.min(pts[0].sy, pts[1].sy, pts[2].sy);
    const maxy = Math.max(pts[0].sy, pts[1].sy, pts[2].sy);
    const x0 = Math.max(0, Math.floor((minx + 0.35) / 0.7 * (W - 1)));
    const x1 = Math.min(W - 1, Math.ceil((maxx + 0.35) / 0.7 * (W - 1)));
    const y0 = Math.max(0, Math.floor((1 - (maxy + 0.05) / 1.15) * (H - 1)));
    const y1 = Math.min(H - 1, Math.ceil((1 - (miny + 0.05) / 1.15) * (H - 1)));
    const area = (pts[1].sx - pts[0].sx) * (pts[2].sy - pts[0].sy) - (pts[2].sx - pts[0].sx) * (pts[1].sy - pts[0].sy);
    if (Math.abs(area) < 1e-12) continue;
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) {
        const px = (x / (W - 1)) * 0.7 - 0.35;
        const py = (1 - y / (H - 1)) * 1.15 - 0.05;
        const w0 = ((pts[1].sx - px) * (pts[2].sy - py) - (pts[2].sx - px) * (pts[1].sy - py)) / area;
        const w1 = ((pts[2].sx - px) * (pts[0].sy - py) - (pts[0].sx - px) * (pts[2].sy - py)) / area;
        const w2 = 1 - w0 - w1;
        if (w0 < 0 || w1 < 0 || w2 < 0) continue;
        const d = w0 * pts[0].d + w1 * pts[1].d + w2 * pts[2].d;
        const zi = y * W + x;
        if (d < zbuf[zi]) continue;
        zbuf[zi] = d;
        const u = w0 * pts[0].u + w1 * pts[1].u + w2 * pts[2].u;
        const v = w0 * pts[0].v + w1 * pts[1].v + w2 * pts[2].v;
        const rgb = sample(u, v);
        const o = zi * 3;
        img[o] = rgb[0]; img[o + 1] = rgb[1]; img[o + 2] = rgb[2];
      }
    }
  }
  const ppm = outDir + "\\view_" + view.name + ".ppm";
  fs.writeFileSync(ppm, Buffer.concat([Buffer.from("P6\n" + W + " " + H + "\n255\n"), img]));
  execFileSync(ffmpeg, ["-y", "-i", ppm, outDir + "\\view_" + view.name + ".png"]);
  console.log("wrote", view.name);
}
