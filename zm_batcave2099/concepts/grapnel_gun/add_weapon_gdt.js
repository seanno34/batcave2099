const fs = require("fs");
const gdtPath = "C:/Program Files (x86)/Steam/steamapps/common/Call of Duty Black Ops III/source_data/wpn_t7_loot_ballistic_knife.gdt";
let text = fs.readFileSync(gdtPath, "utf8");
if (text.includes("grapnel_gun_zm")) throw new Error("weapon already present");
const start = text.indexOf('\t"knife_ballistic_zm" ( "projectileweapon.gdf" )');
const end = text.indexOf('\t"ui_cam_cac_knife_ballistic"', start);
if (start < 0 || end < 0) throw new Error("weapon block missing");
let block = text.slice(start, end);
block = block.replace('"knife_ballistic_zm"', '"grapnel_gun_zm"');
block = block.replace(/"displayName" "[^"]*"/, '"displayName" "ZM_BATCAVE2099_GRAPNEL"');
block = block.replace(/"fireSound" "[^"]*"/, '"fireSound" "grapnel_gun_fire"');
block = block.replace(/"fireSoundPlayer" "[^"]*"/, '"fireSoundPlayer" "grapnel_gun_fire"');
block = block.replace(/"gunModel" "[^"]*"/, '"gunModel" "wpn_zm_batcave2099_grapnel"');
block = block.replace(/"worldModel" "[^"]*"/, '"worldModel" "wpn_zm_batcave2099_grapnel"');
block = block.replace(/"projectileModel" "[^"]*"/, '"projectileModel" ""');
text = text.slice(0, end) + block + text.slice(end);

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

let xmodel = grab("p7_zm_batcave2099_batfizz");
xmodel = xmodel.replace(/p7_zm_batcave2099_batfizz/g, "wpn_zm_batcave2099_grapnel");
xmodel = xmodel.replace("zm_batcave2099\\batfizz\\wpn_zm_batcave2099_grapnel.XMODEL_BIN", "weapons_t7\\grapnel_gun\\wpn_zm_batcave2099_grapnel.XMODEL_BIN");
xmodel = xmodel.replace('"usage_view" "0"', '"usage_view" "1"');
xmodel = xmodel.replace('"usage_weapon" "0"', '"usage_weapon" "1"');
xmodel = xmodel.replace('"usage_zombie_world_prop" "1"', '"usage_zombie_world_prop" "0"');
const idx = text.lastIndexOf("}");
const nl = text.includes("\r\n") ? "\r\n" : "\n";
text = text.slice(0, idx).trimEnd() + nl + "\t" + xmodel.replace(/\r\n/g, "\n").replace(/\n/g, nl) + nl + "}" + nl;
fs.writeFileSync(gdtPath, text);
console.log("filename line", (xmodel.match(/"filename" "[^"]+"/) || [])[0]);
