#!/usr/bin/env node
/**
 * 生成 data/skills.json 的 palettes(分级色票) + progressions(技能分级表)。
 * 可重複執行：只更新這兩個欄位，保留既有 skills 阵列不动。
 *   node tools/build_skill_progressions.mjs
 */
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(HERE, "..");
const path = join(ROOT, "data", "skills.json");
const catalog = JSON.parse(readFileSync(path, "utf8"));

// 每级配色由暗到亮、色相逐级偏移；局部焦点色遵守 art-direction.md 的基底/焦点原则。
const tierPalettes = {
  fire_ember:    ["#17212B", "#7A2418", "#C04320", "#FF6A2B", "#FFC46B", "#FFF0C8"],
  fire_white:    ["#17212B", "#8C3A28", "#D6602F", "#FFC46B", "#FFF4D0", "#FFFFFF"],
  water_tide:    ["#17212B", "#2A3A52", "#3F6C8E", "#6FC4E8", "#BCEEFF", "#FFFFFF"],
  water_abyss:   ["#101A2B", "#1E3C5E", "#31688C", "#68D0E8", "#CFFAFF", "#FFFFFF"],
  ice_frost:     ["#17212B", "#2E4757", "#5A8FA8", "#A8E4FF", "#E0F7FF", "#FFFFFF"],
  ice_glacial:   ["#0E1826", "#274C66", "#6FB3D8", "#D6F6FF", "#F2FFFF", "#FFFFFF"],
  lightning_azure: ["#101A2B", "#283A5E", "#4E76C0", "#7FD8FF", "#D6F2FF", "#FFFFFF"],
  lightning_white: ["#17212B", "#3B3A6E", "#7A6FD0", "#D6C8FF", "#FFFBE0", "#FFFFFF"],
  poison_acid:   ["#17212B", "#3C4A2A", "#6E8A32", "#C8E84A", "#F0FF9A", "#FFFFFF"],
  poison_violet: ["#17212B", "#3A2A4A", "#6E4A9E", "#C07BE8", "#F0C0FF", "#FFFFFF"],
  holy_pure:     ["#17212B", "#5A5038", "#A89458", "#FFF0A8", "#FFFBDC", "#FFFFFF"],
  holy_radiant:  ["#1A1622", "#6E5A2E", "#D0A84A", "#FFE9A0", "#FFFDF0", "#FFFFFF"],
  shadow_abyss:  ["#0A0A14", "#1E1830", "#3A2458", "#7A4EC0", "#B98CF0", "#EDE0FF"],
  shadow_void:   ["#0A0A14", "#241A38", "#4E3078", "#A468F0", "#E0B8FF", "#FFFFFF"],
  wind_storm:    ["#17212B", "#2A4A4E", "#3F8E86", "#8CF2D8", "#DFFFF4", "#FFFFFF"],
  wind_void:     ["#101426", "#2E2A5A", "#5A54A8", "#B0A0F0", "#E0D8FF", "#FFFFFF"],
};

// count = 同時發射/釋放數量；scale = 精靈縮放；damage = 傷害倍率；spread = 相鄰彈扇形夾角(rad)
const specs = [
  { line: "slash", name: "劍斬", element: "風", kind: "melee", source: "melee/sword-slash", hit: "",
    tiers: [
      { name: "新月劍斬", palette: "ice",        count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "交錯雙斬", palette: "wind_storm", count: 2, scale: 1.26, damage: 1.25, spread: 0.50 },
      { name: "烈焰重斬", palette: "fire_white", count: 3, scale: 1.56, damage: 1.55, spread: 0.60 },
    ]},
  { line: "fire", name: "火球術", element: "火", kind: "shot", source: "fire/fireball", hit: "skill_fire_impact",
    tiers: [
      { name: "火球術",   palette: "fire",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "烈焰連珠", palette: "fire_ember", count: 2, scale: 1.20, damage: 1.18, spread: 0.14 },
      { name: "流星火雨", palette: "fire_white", count: 3, scale: 1.42, damage: 1.42, spread: 0.20 },
    ]},
  { line: "water", name: "水球術", element: "冰", kind: "shot", source: "water/water-orb", hit: "skill_water_burst",
    tiers: [
      { name: "水球術",   palette: "ice",         count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "潮汐水球", palette: "water_tide",  count: 2, scale: 1.22, damage: 1.18, spread: 0.15 },
      { name: "深淵水球", palette: "water_abyss", count: 3, scale: 1.46, damage: 1.44, spread: 0.21 },
    ]},
  { line: "ice", name: "寒冰槍", element: "冰", kind: "shot", source: "ice/ice-lance", hit: "skill_water_burst",
    tiers: [
      { name: "寒冰槍",   palette: "ice",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "霜稜槍",   palette: "ice_frost", count: 2, scale: 1.18, damage: 1.16, spread: 0.13 },
      { name: "極寒冰矛", palette: "ice_glacial", count: 3, scale: 1.38, damage: 1.40, spread: 0.19 },
    ]},
  { line: "lightning", name: "雷球", element: "雷", kind: "shot", source: "lightning/ball-lightning", hit: "skill_thunderclap",
    tiers: [
      { name: "雷球",     palette: "lightning",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "蒼雷球",   palette: "lightning_azure", count: 2, scale: 1.20, damage: 1.18, spread: 0.15 },
      { name: "天罰雷球", palette: "lightning_white", count: 3, scale: 1.42, damage: 1.45, spread: 0.21 },
    ]},
  { line: "poison", name: "毒霧球", element: "毒", kind: "shot", source: "nature/poison-cloud", hit: "skill_toxic_burst",
    tiers: [
      { name: "毒霧球",   palette: "poison",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "腐蝕毒球", palette: "poison_acid",  count: 2, scale: 1.22, damage: 1.18, spread: 0.15 },
      { name: "瘴氣毒球", palette: "poison_violet", count: 3, scale: 1.44, damage: 1.42, spread: 0.21 },
    ]},
  { line: "holy", name: "聖光彈", element: "光", kind: "shot", source: "projectiles/magic-missile", hit: "skill_holy_smite",
    tiers: [
      { name: "聖光彈",   palette: "holy",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "審判光彈", palette: "holy_pure",  count: 2, scale: 1.20, damage: 1.18, spread: 0.14 },
      { name: "聖裁光彈", palette: "holy_radiant", count: 3, scale: 1.42, damage: 1.44, spread: 0.20 },
    ]},
  { line: "shadow", name: "虛空球", element: "暗", kind: "shot", source: "shadow/void-orb", hit: "skill_shadow_burst",
    tiers: [
      { name: "虛空球",   palette: "shadow",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "深淵暗球", palette: "shadow_abyss", count: 2, scale: 1.22, damage: 1.18, spread: 0.15 },
      { name: "虛空吞噬", palette: "shadow_void",  count: 3, scale: 1.46, damage: 1.46, spread: 0.21 },
    ]},
  { line: "tornado", name: "旋風", element: "風", kind: "ultimate", source: "nature/tornado",
    tiers: [
      { name: "旋風",     palette: "wind",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "暴風龍卷", palette: "wind_storm", count: 2, scale: 1.30, damage: 1.25, spread: 0.45 },
      { name: "虛空龍卷", palette: "wind_void",  count: 3, scale: 1.62, damage: 1.55, spread: 0.52 },
    ]},
  { line: "tide_fire", name: "焰潮", element: "火", kind: "ultimate", source: "fire/fire-ring",
    tiers: [
      { name: "焰潮",     palette: "fire",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "烈焰潮",   palette: "fire_ember", count: 2, scale: 1.30, damage: 1.25, spread: 0.45 },
      { name: "末日焰潮", palette: "fire_white", count: 3, scale: 1.62, damage: 1.55, spread: 0.52 },
    ]},
  { line: "tide_ice", name: "冰潮", element: "冰", kind: "ultimate", source: "ice/blizzard-vortex",
    tiers: [
      { name: "冰潮",     palette: "ice",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "極寒冰潮", palette: "ice_frost", count: 2, scale: 1.30, damage: 1.25, spread: 0.45 },
      { name: "永凍冰潮", palette: "ice_glacial", count: 3, scale: 1.62, damage: 1.55, spread: 0.52 },
    ]},
  { line: "tide_storm", name: "雷潮", element: "雷", kind: "ultimate", source: "lightning/storm-cloud",
    tiers: [
      { name: "雷潮",     palette: "lightning",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "雷暴潮",   palette: "lightning_azure", count: 2, scale: 1.30, damage: 1.25, spread: 0.45 },
      { name: "天罰雷潮", palette: "lightning_white", count: 3, scale: 1.62, damage: 1.55, spread: 0.52 },
    ]},
  { line: "tide_shadow", name: "暗潮", element: "暗", kind: "ultimate", source: "shadow/black-hole",
    tiers: [
      { name: "暗潮",     palette: "shadow",       count: 1, scale: 1.00, damage: 1.00, spread: 0.00 },
      { name: "深淵暗潮", palette: "shadow_abyss", count: 2, scale: 1.30, damage: 1.25, spread: 0.45 },
      { name: "虛空暗潮", palette: "shadow_void",  count: 3, scale: 1.62, damage: 1.55, spread: 0.52 },
    ]},
];

const progressions = specs.map((s) => ({
  line: s.line,
  name: s.name,
  element: s.element,
  kind: s.kind,
  source: s.source,
  hit: s.hit ?? "",
  tiers: s.tiers.map((t, i) => ({
    tier: i + 1,
    id: `tier_${s.line}_${i + 1}`,
    name: t.name,
    palette: t.palette,
    source: s.source,
    fps: 24,
    frames: 8,
    count: t.count,
    scale: t.scale,
    damage: t.damage,
    spread: t.spread,
    hit: s.hit ?? "",
    line: s.line,
    kind: s.kind,
  })),
}));

catalog.palettes = { ...(catalog.palettes ?? {}), ...tierPalettes };
catalog.progressions = progressions;
catalog.format_version = 2;
catalog.note = "技能分级目录：progressions 每线 3 级（数量/体积/配色/伤害递增）；tier id 同时作为 VFX manifest key。";
writeFileSync(path, `${JSON.stringify(catalog, null, 1)}\n`);
console.log(`OK palettes=${Object.keys(catalog.palettes).length} lines=${progressions.length} tiers=${progressions.reduce((n, p) => n + p.tiers.length, 0)} skills=${catalog.skills.length}`);
