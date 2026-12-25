const fs = require("fs");
const zlib = require("zlib");

const path = process.argv[2];
const buf = fs.readFileSync(path);
let offset = 27;
const version = buf.readUInt32LE(23);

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
    const sizes = { f: 4, d: 8, l: 8, i: 4, b: 1 };
    const size = sizes[type];
    const out = [];
    for (let i = 0; i < count; i++) {
      const p = i * size;
      if (type === "f") out.push(raw.readFloatLE(p));
      else if (type === "d") out.push(raw.readDoubleLE(p));
      else if (type === "i") out.push(raw.readInt32LE(p));
      else if (type === "b") out.push(raw[p]);
      else out.push(Number(raw.readBigInt64LE(p)));
    }
    return out;
  }
  throw new Error("unknown prop " + type + " at " + offset);
}

function readNode() {
  const end = version >= 7500 ? Number(buf.readBigUInt64LE(offset)) : buf.readUInt32LE(offset);
  offset += version >= 7500 ? 8 : 4;
  const numProps = version >= 7500 ? Number(buf.readBigUInt64LE(offset)) : buf.readUInt32LE(offset);
  offset += version >= 7500 ? 8 : 4;
  offset += version >= 7500 ? 8 : 4;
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

function find(node, name) {
  return node.children.find((c) => c.name === name);
}
function findAll(nodes, name, out = []) {
  for (const n of nodes) {
    if (n.name === name) out.push(n);
    findAll(n.children, name, out);
  }
  return out;
}

const objects = roots.find((n) => n.name === "Objects");
const geoms = objects.children.filter((n) => n.name === "Geometry");
console.log("version", version, "geometries", geoms.length);
for (const g of geoms) {
  const verts = find(g, "Vertices").props[0];
  const idx = find(g, "PolygonVertexIndex").props[0];
  let min = [Infinity, Infinity, Infinity];
  let max = [-Infinity, -Infinity, -Infinity];
  for (let i = 0; i < verts.length; i += 3) {
    for (let a = 0; a < 3; a++) {
      min[a] = Math.min(min[a], verts[i + a]);
      max[a] = Math.max(max[a], verts[i + a]);
    }
  }
  const layers = g.children.filter((c) => c.name.startsWith("LayerElement")).map((c) => {
    const mapping = find(c, "MappingInformationType");
    const ref = find(c, "ReferenceInformationType");
    return c.name + " map=" + (mapping && mapping.props[0]) + " ref=" + (ref && ref.props[0]);
  });
  let faces = 0, corners = 0, poly = 0;
  for (const v of idx) {
    poly++;
    corners++;
    if (v < 0) { faces++; poly = 0; }
  }
  console.log(JSON.stringify({
    verts: verts.length / 3,
    corners,
    faces,
    min, max,
    size: max.map((v, i) => v - min[i]),
    layers
  }, null, 2));
}
