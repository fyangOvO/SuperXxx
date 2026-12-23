#!/usr/bin/env node
/**
 * 用 tools/pixelfx（MIT）把 data/skills.json 的条目导成 Godot 可直接用的精灵图，
 * 并登记到 data/vfx/manifest.json。可重复执行，同名条目会被覆盖更新。
 *
 *   node tools/export_pixelfx_skills.mjs                 全部
 *   node tools/export_pixelfx_skills.mjs hero_melee      只导一个分组
 *
 * 输出：assets/fx/skills/<id>.png
 *       design/vfx-export/pixelfx-skills.json（导出元数据）
 *       data/vfx/manifest.json（合并 effects）
 */
import { readFileSync, writeFileSync, mkdirSync, statSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { loadEffect, renderFrames, spriteSheet, save } from "./pixelfx/tools/lib/fxlib.mjs";

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(HERE, "..");
const catalogPath = join(ROOT, "data", "skills.json");
const outDir = join(ROOT, "assets", "fx", "skills");
const reportDir = join(ROOT, "design", "vfx-export");
const manifestPath = join(ROOT, "data", "vfx", "manifest.json");

const groupFilter = process.argv[2] ?? "";
const catalog = JSON.parse(readFileSync(catalogPath, "utf8"));
// 分级技能线展开成独立条目：id 即 VFX key，参数随图片一起写进 manifest。
const tierSkills = (catalog.progressions ?? []).flatMap((p) =>
  p.tiers.map((t) => ({
    ...t,
    name: `${p.name}·${t.name}`,
    group: p.kind === "ultimate" ? "ultimate_tiers" : "shot_tiers",
    owner: "hero",
    element: p.element,
    trigger: p.kind === "ultimate" ? "hero_ultimate" : "hero_projectile",
    line: p.line,
    kind: p.kind,
    tier: t.tier,
    count: t.count,
    scale: t.scale,
    damage: t.damage,
    spread: t.spread,
    hit: t.hit,
  })),
);
// 主題戰鬥框架的單位特效：由 data/themes_combat.json 展開而來。
const themeUnitsPath = join(ROOT, "data", "theme_units.json");
const themeUnits = JSON.parse(readFileSync(themeUnitsPath, "utf8")).units;
// 場景氛圍特效：由 data/scene_ambient.json 展開而來。
const ambientUnitsPath = join(ROOT, "data", "ambient_units.json");
const ambientUnits = JSON.parse(readFileSync(ambientUnitsPath, "utf8")).units;
const extraManifestFields = (skill) => skill.theme ? {
  theme: skill.theme, slot: skill.slot, slot_kind: skill.slot_kind,
  ...(skill.layer ? { layer: skill.layer } : {}),
  ...(skill.blend ? { blend: skill.blend } : {}),
} : {};

const manifest = JSON.parse(readFileSync(manifestPath, "utf8"));
if (typeof manifest.effects !== "object" || manifest.effects === null) {
  throw new Error("manifest.effects must be an object");
}
mkdirSync(outDir, { recursive: true });
mkdirSync(reportDir, { recursive: true });

const report = [];
let ok = 0;
let failed = 0;

for (const skill of [...catalog.skills, ...tierSkills, ...themeUnits, ...ambientUnits]) {
  if (groupFilter && skill.group !== groupFilter) continue;
  try {
    const fx = await loadEffect(skill.source);
    const palette = Array.isArray(skill.palette)
      ? skill.palette
      : catalog.palettes[skill.palette];
    const options = {
      ...(palette ? { palette } : {}),
      ...(skill.options ?? {}),
    };
    const rendered = renderFrames(fx, { fps: skill.fps ?? 24, options });
    const wanted = Math.min(skill.frames ?? 8, rendered.frames.length);
    // 长效果的开头经常是空的：取能量峰值附近的一段，而不是死板地取前 N 帧。
    // 氛围层同样适用——天气/法阵的首帧几乎全透明，从 0 起取会得到空图。
    let start = 0;
    if (rendered.frames.length > wanted) {
      const energy = rendered.frames.map((frame) => {
        let sum = 0;
        for (let i = 3; i < frame.clear.length; i += 16) sum += frame.clear[i];
        return sum;
      });
      let peak = 0;
      for (let i = 1; i < energy.length; i++) if (energy[i] > energy[peak]) peak = i;
      start = Math.max(0, Math.min(rendered.frames.length - wanted, peak - Math.floor(wanted / 2)));
    }
    const selected = rendered.frames.slice(start, start + wanted);
    const trimmed = { ...rendered, frames: selected, n: selected.length };
    const sheet = spriteSheet(fx, trimmed, skill.id);
    const pngPath = join(outDir, `${skill.id}.png`);
    save(pngPath, sheet.png);

    const meta = sheet.json.meta.pixelfx;
    const [w, h] = meta.frameSize;
    const pivot = meta.pivot ?? [w / 2, h / 2];
    const anchor = [
      Number(Math.max(0, Math.min(1, pivot[0] / w)).toFixed(4)),
      Number(Math.max(0, Math.min(1, pivot[1] / h)).toFixed(4)),
    ];
    const fps = skill.fps ?? 24;
    const loop = Boolean(skill.loop ?? false);

    manifest.effects[skill.id] = {
      enabled: true,
      path: `res://assets/fx/skills/${skill.id}.png`,
      frame_size: [w, h],
      frame_count: wanted,
      fps,
      pixel_size: 0.018,
      loop,
      anchor,
      source: `pixelfx ${skill.source}`,
      library: "pixelfx v0.3.1 (MIT)",
      group: skill.group,
      owner: skill.owner,
      element: skill.element,
      name: skill.name,
      palette: skill.palette,
      duration_s: Number((wanted / fps).toFixed(3)),
      ...extraManifestFields(skill),
      ...(skill.line ? {
        line: skill.line,
        kind: skill.kind,
        tier: skill.tier,
        count: skill.count,
        scale: skill.scale,
        damage: skill.damage,
        spread: skill.spread,
        hit: skill.hit,
      } : {}),
    };

    report.push({
      id: skill.id,
      name: skill.name,
      group: skill.group,
      owner: skill.owner,
      element: skill.element,
      source: skill.source,
      palette: skill.palette,
      frame_size: [w, h],
      frame_count: wanted,
      source_frame_start: start,
      fps,
      pivot,
      anchor,
      bytes: statSync(pngPath).size,
      ...extraManifestFields(skill),
      ...(skill.line ? {
        line: skill.line, tier: skill.tier, count: skill.count,
        scale: skill.scale, damage: skill.damage, palette_name: skill.palette,
      } : {}),
    });
    ok++;
    console.log(`OK   ${skill.id.padEnd(26)} ${w}x${h} ${wanted}f @${fps}  ${skill.source}`);
  } catch (error) {
    failed++;
    console.error(`FAIL ${skill.id}: ${error?.stack ?? error}`);
  }
}

writeFileSync(join(reportDir, "pixelfx-skills.json"), `${JSON.stringify(report, null, 1)}\n`);
writeFileSync(manifestPath, `${JSON.stringify(manifest, null, 1)}\n`);
console.log(`\nDONE  ok=${ok} fail=${failed}  manifest effects=${Object.keys(manifest.effects).length}`);
process.exit(failed ? 1 : 0);
