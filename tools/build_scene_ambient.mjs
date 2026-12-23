#!/usr/bin/env node
/**
 * 把 data/scene_ambient.json 展开成可导出的特效条目 data/ambient_units.json。
 * 每个主题 × 每个氛围槽 = 一个条目，id = amb_<theme>_<slot>。
 */
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(HERE, "..");
const catalog = JSON.parse(readFileSync(join(ROOT, "data", "scene_ambient.json"), "utf8"));
const units = [];

for (const theme of catalog.themes) {
  for (const [slot, spec] of Object.entries(catalog.slot_specs)) {
    const value = theme.slots?.[slot];
    if (!Array.isArray(value)) continue;
    units.push({
      id: `amb_${theme.id}_${slot}`,
      name: `${theme.display_name}·${spec.desc.split("：")[0]}`,
      group: "ambient",
      owner: "scene",
      source: value[0],
      palette: value[1],
      fps: spec.fps,
      frames: spec.frames,
      loop: true,
      theme: theme.id,
      slot,
      slot_kind: spec.kind,
      layer: spec.layer,
      blend: spec.blend ?? "normal",
    });
  }
}

const out = { format_version: 1, note: "由 data/scene_ambient.json 展开，勿手改", units };
writeFileSync(join(ROOT, "data", "ambient_units.json"), `${JSON.stringify(out, null, 1)}\n`);
console.log(`ambient units: ${units.length} (${catalog.themes.length} themes x ${Object.keys(catalog.slot_specs).length} slots)`);
