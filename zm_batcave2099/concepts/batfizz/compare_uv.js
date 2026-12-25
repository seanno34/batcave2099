const fs = require("fs");
const zlib = require("zlib");

function loadFbx(path) {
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
      const out = [];
      for (let i = 0; i < count; i++) {
        if (type === "f") out.push(raw.readFloatLE(i * 4));
        else if (type === "d") out.push(raw.readDoubleLE(i * 8));
        else if (type === "i") out.push(raw.readInt32LE(i * 4));
        else if (type === "b") out.push(raw[i]);
        else out.push(Number(raw.readBigInt64LE(i * 8)));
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
  const objects = roots.find((n) => n.name === "Objects");
  const g = objects.children.find((n) => n.name === "Geometry");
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
const exportText = fs.readFileSync(process.argv[3], "utf8");
const uvLines = [...exportText.matchAll(/UV 1 ([-\d.]+) ([-\d.]+)/g)].slice(0, 8).map((m) => [Number(m[1]), Number(m[2])]);
console.log("export first uvs", uvLines);
console.log("fbx first uvs", fbx.uv.slice(0, 8));
console.log("fbx first uvIndex", fbx.uvIndex.slice(0, 8));
const u0 = fbx.uv[fbx.uvIndex[0] * 2];
const v0 = fbx.uv[fbx.uvIndex[0] * 2 + 1];
console.log("fbx corner0", u0, v0, "flippedV", 1 - v0);
