const fs = require("fs");
const path = "C:/Program Files (x86)/Steam/steamapps/common/Call of Duty Black Ops III/source_data/zm_batcave2099_batarang.gdt";
let text = fs.readFileSync(path, "utf8");
if (text.includes("mtl_zm_batcave2099_grapnel")) throw new Error("already present");
function grab(name) {
  const s = text.indexOf('"' + name + '"');
  const brace = text.indexOf("{", s);
  let depth = 0;
  for (let i = brace; i < text.length; i++) {
    if (text[i] === "{") depth++;
    else if (text[i] === "}") {
      depth--;
      if (depth === 0) return text.slice(s, i + 1);
    }
  }
  throw new Error("unclosed " + name);
}
const names = [
  ["i_zm_batcave2099_batfizz_c", "i_zm_batcave2099_grapnel_c"],
  ["i_zm_batcave2099_batfizz_n", "i_zm_batcave2099_grapnel_n"],
  ["i_zm_batcave2099_batfizz_e", "i_zm_batcave2099_grapnel_e"],
  ["mtl_zm_batcave2099_batfizz", "mtl_zm_batcave2099_grapnel"]
];
let block = "";
for (const [from, to] of names) {
  let piece = grab(from).split(from).join(to);
  piece = piece.split("zm_batcave2099\\batfizz\\i_zm_batcave2099_grapnel_").join("weapons_t7\\grapnel_gun\\i_zm_batcave2099_grapnel_");
  piece = piece.split("i_zm_batcave2099_batfizz_").join("i_zm_batcave2099_grapnel_");
  block += "\t" + piece + "\n";
}
const idx = text.lastIndexOf("}");
const nl = text.includes("\r\n") ? "\r\n" : "\n";
text = text.slice(0, idx).trimEnd() + nl + block.replace(/\n/g, nl) + "}" + nl;
fs.writeFileSync(path, text);
console.log("material gdt updated");
