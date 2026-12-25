const fs = require("fs");
const zlib = require("zlib");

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
  const nLayer = g.children.find((c) => c.name === "LayerElementNormal");
  const uvLayer = g.children.find((c) => c.name === "LayerElementUV");
  return {
    verts: child(g, "Vertices").props[0],
    idx: child(g, "PolygonVertexIndex").props[0],
    normals: child(nLayer, "Normals").props[0],
    normalIndex: child(nLayer, "NormalsIndex") ? child(nLayer, "NormalsIndex").props[0] : null,
    uv: child(uvLayer, "UV").props[0],
    uvIndex: child(uvLayer, "UVIndex").props[0]
  };
}

const fbx = loadFbx(process.argv[2]);
const outPath = process.argv[3];
const scale = 96;
const src = [];
for (let i = 0; i < fbx.verts.length; i += 3) {
  const x = fbx.verts[i];
  const y = fbx.verts[i + 1];
  const z = fbx.verts[i + 2];
  src.push([-y, x, z]);
}
let minX = Infinity;
for (const p of src) minX = Math.min(minX, p[0]);
const shiftX = -2 - minX * scale;

function fmt(n) { return n.toFixed(6); }
const lines = [];
lines.push("MODEL", "VERSION 6", "NUMBONES 1", 'BONE 0 -1 "tag_origin"', "", "BONE 0");
lines.push("OFFSET 0.000000, 0.000000, 0.000000");
lines.push("SCALE 1.000000, 1.000000, 1.000000");
lines.push("X 1.000000, 0.000000, 0.000000");
lines.push("Y 0.000000, 1.000000, 0.000000");
lines.push("Z 0.000000, 0.000000, 1.000000", "");
lines.push("NUMVERTS " + src.length);
for (let i = 0; i < src.length; i++) {
  const p = src[i];
  lines.push("VERT " + i);
  lines.push("OFFSET " + fmt(p[0] * scale + shiftX) + ", " + fmt(p[1] * scale) + ", " + fmt(p[2] * scale));
  lines.push("BONES 1", "BONE 0 1.000000", "");
}

const faces = [];
let poly = [];
let corner = 0;
for (let i = 0; i < fbx.idx.length; i++) {
  let vi = fbx.idx[i];
  const end = vi < 0;
  if (end) vi = ~vi;
  const ni = fbx.normalIndex ? fbx.normalIndex[corner] : corner;
  poly.push({
    vi,
    nx: -fbx.normals[ni * 3 + 1],
    ny: fbx.normals[ni * 3],
    nz: fbx.normals[ni * 3 + 2],
    u: fbx.uv[fbx.uvIndex[corner] * 2],
    v: 1 - fbx.uv[fbx.uvIndex[corner] * 2 + 1]
  });
  corner++;
  if (end) {
    // Black Ops III draws the opposite winding from this FBX export, same as the Batmobile.
    for (let t = 1; t < poly.length - 1; t++) faces.push([poly[0], poly[t + 1], poly[t]]);
    poly = [];
  }
}
lines.push("NUMFACES " + faces.length);
for (const tri of faces) {
  lines.push("TRI 0 0 0 0");
  for (const c of tri) {
    lines.push("VERT " + c.vi);
    lines.push("NORMAL " + fmt(c.nx) + " " + fmt(c.ny) + " " + fmt(c.nz));
    lines.push("COLOR 1.000000 1.000000 1.000000 1.000000");
    lines.push("UV 1 " + fmt(c.u) + " " + fmt(c.v));
  }
}
lines.push("", "NUMOBJECTS 1", 'OBJECT 0 "p7_zm_batcave2099_batfizz"', "");
lines.push("NUMMATERIALS 1");
lines.push('MATERIAL 0 "mtl_zm_batcave2099_batfizz" "Lambert" "i_zm_batcave2099_batfizz_c"');
lines.push("COLOR 0.000000 0.000000 0.000000 1.000000");
lines.push("TRANSPARENCY 0.000000 0.000000 0.000000 1.000000");
lines.push("AMBIENTCOLOR 0.000000 0.000000 0.000000 1.000000");
lines.push("INCANDESCENCE 0.000000 0.000000 0.000000 1.000000");
lines.push("COEFFS 0.800000 0.000000");
lines.push("GLOW 0.000000 0");
lines.push("REFRACTIVE 6 1.000000");
lines.push("SPECULARCOLOR -1.000000 -1.000000 -1.000000 1.000000");
lines.push("REFLECTIVECOLOR -1.000000 -1.000000 -1.000000 1.000000");
lines.push("REFLECTIVE -1 -1.000000");
lines.push("BLINN -1.000000 -1.000000");
lines.push("PHONG -1.000000");
fs.writeFileSync(outPath, lines.join("\n") + "\n");

let min = [Infinity, Infinity, Infinity];
let max = [-Infinity, -Infinity, -Infinity];
for (const p of src) {
  const q = [p[0] * scale + shiftX, p[1] * scale, p[2] * scale];
  for (let a = 0; a < 3; a++) { min[a] = Math.min(min[a], q[a]); max[a] = Math.max(max[a], q[a]); }
}
console.log(JSON.stringify({ verts: src.length, faces: faces.length, min, max, shiftX }));
