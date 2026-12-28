#!/usr/bin/env node
/**
 * 展開 data/themes_combat.json 的主題槽位 → data/theme_units.json（供 export_pixelfx_skills.mjs 消費）。
 *   node tools/build_theme_combat.mjs
 * id 規則：unit_<theme>_<slot>、element_attack_<元素>
 */
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(HERE, "..");
const src = JSON.parse(readFileSync(join(ROOT, "data", "themes_combat.json"), "utf8"));

const units = [];
for (const theme of src.themes) {
  for (const [slot, pair] of Object.entries(theme.slots)) {
    const spec = src.slot_specs[slot];
    if (!spec || !Array.isArray(pair)) continue;
    units.push({
      id: `unit_${theme.id}_${slot}`,
      name: `${theme.display_name}·${spec.desc}`,
      group: "theme_units",
      owner: slot.startsWith("mob") ? "mob" : (slot.startsWith("boss") ? "boss" : "theme"),
      element: theme.palette,
      source: pair[0],
      palette: pair[1],
      fps: spec.fps,
      frames: spec.frames,
      theme: theme.id,
      slot,
      slot_kind: spec.kind,
      desc: spec.desc,
    });
  }
}
for (const [element, pair] of Object.entries(src.element_attacks)) {
  if (!Array.isArray(pair)) continue;
  units.push({
    id: `element_attack_${element}`,
    name: `元素攻擊·${element}`,
    group: "theme_units",
    owner: "hero",
    element,
    source: pair[0],
    palette: pair[1],
    fps: 24,
    frames: 8,
    theme: "global",
    slot: `element_attack_${element}`,
    slot_kind: "projectile",
    desc: `${element}元素攻擊特效`,
  });
}

const output = {
  format_version: 1,
  note: "由 data/themes_combat.json 展開；7 個完整主題各 11 槽位 + 街道 2 彈道槽 + 7 元素攻擊。",
  units,
};
writeFileSync(join(ROOT, "data", "theme_units.json"), `${JSON.stringify(output, null, 1)}\n`);
console.log(`OK themes=${src.themes.length} units=${units.length}`);
