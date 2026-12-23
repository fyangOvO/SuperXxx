# -*- coding: utf-8 -*-
"""生成水晶星盤「增量疊加」互動 UI 原型（單檔離線 HTML）。

資料來源：data/talents/crystal.json + data/talents/index.json（與 Godot 實作同源）。
重跑：python tools/gen_crystal_prototype.py
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = json.loads((ROOT / "data/talents/crystal.json").read_text(encoding="utf-8"))
IDX = json.loads((ROOT / "data/talents/index.json").read_text(encoding="utf-8"))

EFFECT_LABELS = {
    "crystal_hp_flat": ("水晶生命", "flat"),
    "crystal_shield_flat": ("開局護盾", "flat"),
    "crystal_repair_per_sec_pct": ("修復速度", "pct"),
    "crystal_damage_taken_pct": ("受擊減傷", "pct_neg"),
    "crystal_collapse_time_flat": ("崩解倒數", "sec"),
    "shatter_damage_pct": ("碎晶爆傷害", "flat"),
    "tower_damage_pct": ("箭塔傷害", "pct"),
    "tower_fire_rate_pct": ("箭塔射速", "pct"),
    "tower_range_flat": ("箭塔射程", "m"),
    "tower_projectiles_flat": ("每發箭數", "flat"),
    "tower_crit_chance_pct": ("塔暴擊率", "pct"),
    "tower_limit_flat": ("箭塔上限", "flat"),
    "barrack_troops_flat": ("每營兵力", "flat"),
    "barrack_respawn_flat": ("守軍重生", "sec_neg"),
    "barrack_hp_pct": ("守軍生命", "pct"),
    "barrack_damage_pct": ("守軍攻擊", "pct"),
    "barrack_block_flat": ("同時攔截", "flat"),
    "barrack_damage_taken_pct": ("兵營減傷", "pct_neg"),
    "aura_radius_flat": ("光環半徑", "m"),
    "aura_power_pct": ("光環效果", "pct"),
    "resist_pen_pct": ("無視抗性", "pct"),
    "reaction_mastery_pct": ("元素反應傷害", "pct"),
    "cooldown_pct": ("技能冷卻", "pct_neg"),
    "status_duration_pct": ("狀態持續", "pct"),
    "essence_gain_pct": ("結算精華", "pct"),
    "gold_drop_pct": ("擊殺金幣", "pct"),
    "start_gold_flat": ("開局金幣", "flat"),
    "affix_scale_pct": ("裝備詞綴", "pct"),
    "drop_grade_pct": ("高品級權重", "pct"),
    "event_reward_pct": ("事件獎勵", "pct"),
}

GROUPS = [
    {"key": "core", "label": "晶核", "sub": "養分", "color": "#A5D7D8"},
    {"key": "tower", "label": "箭塔", "sub": "火力", "color": "#72B2AC"},
    {"key": "barrack", "label": "防線", "sub": "兵營", "color": "#B79A60"},
    {"key": "res", "label": "共振", "sub": "光環元素", "color": "#7E6098"},
    {"key": "econ", "label": "收穫", "sub": "經濟", "color": "#7EE08A"},
]

BRANCHES = IDX["branch_colors"]

HTML = r"""<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>水晶星盤 · 增量疊加 UI 原型</title>
<style>
  :root{
    --bg:#090E13; --panel:#17212B; --panel2:#111A22; --line:#2C4650;
    --cyan:#A5D7D8; --teal:#4D8280; --gold:#FFD166; --oldgold:#E0C68A;
    --text:#E4ECEF; --muted:#8FA4B4; --dim:#546878; --red:#E06C5A; --green:#7EE08A;
  }
  *{box-sizing:border-box; margin:0; padding:0; user-select:none}
  html,body{width:100%;height:100%;background:#05080C;overflow:hidden;
    font-family:"Microsoft YaHei","PingFang TC","Noto Sans CJK TC",Consolas,monospace;color:var(--text)}
  #stage{position:absolute;left:50%;top:50%;width:1600px;height:900px;
    transform-origin:center center;background:var(--bg);border:2px solid #223844;
    box-shadow:0 0 60px #000;overflow:hidden}
  .px{border:2px solid var(--line);background:var(--panel);box-shadow:inset 0 0 0 2px #0E161D,0 3px 0 #05090D}
  .px-soft{border:1px solid var(--line);background:var(--panel2)}
  /* ---------- top ---------- */
  #top{position:absolute;left:0;top:0;width:1600px;height:76px;display:flex;align-items:center;
    padding:0 20px;gap:18px;background:linear-gradient(180deg,#1A2733,#121C25);
    border-bottom:2px solid #2E4A56;z-index:10}
  .brand{display:flex;align-items:center;gap:12px;min-width:300px}
  .crest{width:40px;height:40px;border:2px solid var(--cyan);background:#0E2329;
    display:grid;place-items:center;transform:rotate(45deg);box-shadow:0 0 14px #4D828055}
  .crest i{display:block;width:14px;height:14px;background:var(--cyan);transform:rotate(-45deg)}
  .brand h1{font-size:19px;letter-spacing:2px;color:var(--cyan);text-shadow:0 0 10px #4D828088}
  .brand .tag{font-size:11px;color:var(--gold);border:1px solid #7A6234;background:#2B2314;
    padding:2px 6px;letter-spacing:1px}
  .hud{display:flex;gap:10px;flex:1;align-items:center}
  .stat{min-width:132px;padding:6px 12px;border:1px solid #2C4650;background:#0E171E}
  .stat .k{font-size:10px;color:var(--muted);letter-spacing:1px}
  .stat .v{font-size:20px;font-weight:700;letter-spacing:1px;line-height:1.25}
  .stat.essence .v{color:var(--gold)}
  .stat.incr .v{color:var(--oldgold)}
  .stat.node .v{color:var(--cyan)}
  .stat.invest .v{color:var(--green)}
  .actions{display:flex;gap:8px}
  button{font-family:inherit;cursor:pointer;color:var(--text);border:2px solid var(--line);
    background:#16232D;letter-spacing:1px;transition:.12s}
  button:hover{border-color:var(--gold);background:#22333F;color:#FFF}
  button:active{transform:translateY(1px)}
  button:disabled{opacity:.42;cursor:not-allowed;border-color:#33434D}
  .btn{padding:9px 13px;font-size:13px}
  .btn.on{border-color:var(--gold);color:var(--gold);background:#2A2416}
  .btn.primary{background:#2D2414;border-color:var(--gold);color:var(--gold);font-weight:700}
  .btn.primary:hover{background:#443417;color:#FFF3D0}
  .btn.close{width:38px;padding:9px 0;font-size:16px}
  /* ---------- chart ---------- */
  #chart{position:absolute;left:0;top:76px;width:1268px;height:778px;overflow:hidden;
    background:radial-gradient(circle at 50% 50%,#0E1A22 0%,#070B10 72%)}
  #cv{display:block;image-rendering:pixelated;cursor:grab}
  #cv.drag{cursor:grabbing}
  /* ---------- left rail ---------- */
  #rail{position:absolute;left:16px;top:96px;width:184px;z-index:5;pointer-events:auto}
  .rail-title{font-size:11px;color:var(--gold);letter-spacing:2px;padding:6px 10px;
    border-left:3px solid var(--gold);background:#101A22}
  .rail-box{padding:8px;margin-top:6px}
  .grp{display:flex;align-items:center;gap:8px;width:100%;padding:7px 8px;margin-bottom:5px;
    font-size:13px;text-align:left;border:1px solid #2A3E48;background:#111C24}
  .grp:hover{border-color:var(--gold)}
  .grp.active{border-color:var(--gold);background:#2A2416;box-shadow:inset 3px 0 0 var(--gold)}
  .grp .dot{width:10px;height:10px;flex:none;border:1px solid #000}
  .grp .gname{flex:1;font-weight:700}
  .grp .gsub{font-size:10px;color:var(--muted)}
  .grp .glv{font-size:12px;color:var(--gold);font-family:Consolas,monospace}
  .rail-note{padding:9px 10px;margin-top:8px;font-size:11px;line-height:1.7;color:var(--muted)}
  .rail-note b{color:var(--gold)}
  .legend{display:flex;flex-direction:column;gap:5px;font-size:11px;color:var(--muted)}
  .legend div{display:flex;align-items:center;gap:7px}
  .sw{width:12px;height:12px;border:1px solid #000;display:inline-block}
  /* ---------- right detail ---------- */
  #side{position:absolute;right:0;top:76px;width:332px;height:778px;z-index:8;
    background:#101921;border-left:2px solid #2E4A56;display:flex;flex-direction:column}
  .sec-head{font-size:11px;letter-spacing:2px;color:var(--gold);padding:8px 14px;
    background:#16222C;border-bottom:1px solid #2C4650}
  #detail{padding:12px 14px;border-bottom:2px solid #2C4650;background:#131E27}
  .d-type{display:flex;align-items:center;gap:8px;margin-bottom:8px}
  .pill{font-size:10px;padding:2px 6px;border:1px solid #7A6234;background:#2B2314;color:var(--gold)}
  .pill.branch{color:var(--cyan);border-color:#3D6E72;background:#102329}
  .d-name{font-size:18px;font-weight:700;letter-spacing:1px;margin-bottom:3px}
  .d-desc{font-size:12px;color:var(--muted);margin-bottom:10px}
  .rank-row{display:flex;align-items:baseline;gap:8px;margin-bottom:7px}
  .rank-big{font-size:30px;font-weight:800;color:var(--gold);font-family:Consolas,monospace;line-height:1}
  .rank-cap{font-size:12px;color:var(--muted)}
  .rank-max{font-size:13px;color:var(--dim)}
  .pips{display:flex;gap:4px;margin-bottom:12px}
  .pip{flex:1;height:12px;border:1px solid #46606C;background:#0C141B}
  .pip.on{background:var(--gold);border-color:#FFE9A8;box-shadow:0 0 8px #FFD16666}
  .pip.next{border-color:var(--gold);background:#2B2415}
  .kv{border:1px solid #253A44;background:#0D161D;margin-bottom:6px;padding:7px 10px}
  .kv .k{font-size:10px;color:var(--muted);letter-spacing:1px}
  .kv .v{font-size:14px;font-weight:700;color:var(--text);margin-top:2px}
  .kv .v.hi{color:var(--gold)}
  .kv .v.cur{color:var(--cyan)}
  .ladder{display:flex;align-items:center;gap:4px;flex-wrap:wrap;margin:7px 0 10px;font-size:11px;color:var(--muted)}
  .ladder span{padding:2px 6px;border:1px solid #2C4650;background:#0C141B;font-family:Consolas,monospace}
  .ladder span.paid{color:var(--green);border-color:#386B4A;background:#12271B}
  .ladder span.now{color:var(--gold);border-color:var(--gold);background:#2B2415;font-weight:700}
  .req{font-size:11px;color:var(--muted);margin-bottom:10px;line-height:1.6}
  .req b.ok{color:var(--green)} .req b.no{color:var(--red)}
  .d-btns{display:flex;gap:8px}
  .d-btns button{flex:1;padding:9px 4px;font-size:12px;font-weight:700}
  /* ---------- summary ---------- */
  #sum-wrap{flex:1;display:flex;flex-direction:column;min-height:0}
  #sum{overflow-y:auto;padding:10px 14px 16px;flex:1}
  #sum::-webkit-scrollbar{width:6px}
  #sum::-webkit-scrollbar-thumb{background:#2C4650}
  .sum-row{margin-bottom:9px;padding:6px 8px;border:1px solid #22343E;background:#0D161D}
  .sum-row.flash{animation:fl .5s ease-out}
  @keyframes fl{0%{background:#3A3018;border-color:var(--gold)}100%{background:#0D161D;border-color:#22343E}}
  .sum-top{display:flex;justify-content:space-between;align-items:baseline;font-size:12px}
  .sum-name{color:var(--text)}
  .sum-val{font-family:Consolas,monospace;font-weight:700;color:var(--cyan)}
  .sum-val.inc{color:var(--gold)}
  .sum-bar{height:4px;background:#172630;margin-top:5px}
  .sum-bar i{display:block;height:100%;background:var(--gold)}
  .sum-src{font-size:10px;color:var(--dim);margin-top:3px}
  .empty{font-size:12px;color:var(--dim);padding:18px 4px;text-align:center;line-height:1.8}
  /* ---------- bottom ---------- */
  #bottom{position:absolute;left:0;bottom:0;width:1600px;height:46px;z-index:10;
    display:flex;align-items:center;justify-content:space-between;padding:0 20px;
    background:#111B23;border-top:2px solid #2E4A56;font-size:12px;color:var(--muted)}
  #bottom b{color:var(--oldgold)}
  .proto{color:var(--gold);font-size:11px;border:1px solid #6C562D;padding:3px 8px;background:#241E12}
  /* ---------- tooltip / float ---------- */
  #tip{position:absolute;z-index:20;pointer-events:none;display:none;max-width:260px;
    padding:8px 10px;background:#0C151C;border:2px solid var(--gold);font-size:12px;line-height:1.6;
    box-shadow:0 4px 18px #000A}
  #tip .tt{color:var(--gold);font-weight:700;margin-bottom:3px}
  #tip .td{color:var(--muted);font-size:11px}
  #floats{position:absolute;inset:0;pointer-events:none;z-index:15;overflow:hidden}
  .flt{position:absolute;font-size:14px;font-weight:800;color:var(--gold);
    text-shadow:0 2px 0 #000,0 0 10px #FFD16688;animation:rise 1.1s ease-out forwards;white-space:nowrap}
  @keyframes rise{0%{opacity:0;transform:translate(-50%,0) scale(.85)}
    15%{opacity:1;transform:translate(-50%,-8px) scale(1.05)}
    100%{opacity:0;transform:translate(-50%,-52px) scale(1)}}
</style>
</head>
<body>
<div id="stage">
  <div id="top">
    <div class="brand">
      <div class="crest"><i></i></div>
      <div><h1>水晶星盤</h1><div class="tag">增量疊加 · UI 原型</div></div>
    </div>
    <div class="hud">
      <div class="stat essence"><div class="k">水晶精華</div><div class="v" id="h-ess">0</div></div>
      <div class="stat invest"><div class="k">已投入</div><div class="v" id="h-inv">0</div></div>
      <div class="stat incr"><div class="k">增量等級</div><div class="v" id="h-lv">0 / 148</div></div>
      <div class="stat node"><div class="k">已投入節點</div><div class="v" id="h-node">0 / 175</div></div>
    </div>
    <div class="actions">
      <button class="btn" id="b-all">顯示全圖</button>
      <button class="btn" id="b-demo">還原演示</button>
      <button class="btn" id="b-reset">重設</button>
      <button class="btn close" id="b-close">×</button>
    </div>
  </div>

  <div id="chart"><canvas id="cv" width="1268" height="778"></canvas></div>

  <div id="rail">
    <div class="rail-title">增量樞紐 · 分組聚焦</div>
    <div class="px rail-box" id="groups"></div>
    <div class="px rail-note">
      <div style="color:var(--gold);font-weight:700;margin-bottom:4px">疊加規則</div>
      • 每次點擊 <b>+1 級</b>，效果逐級累計<br>
      • 成本逐級遞增 <b>+2 精華</b><br>
      • 前置主幹點亮後，外環樞紐才顯形
    </div>
    <div class="px rail-note">
      <div style="color:var(--gold);font-weight:700;margin-bottom:5px">圖例</div>
      <div class="legend">
        <div><i class="sw" style="background:#FFD166"></i>增量樞紐（可疊加 5 級）</div>
        <div><i class="sw" style="background:#A5D7D8"></i>主幹機制（單級解鎖）</div>
        <div><i class="sw" style="background:#2A3A44"></i>增量解鎖霧（未揭開）</div>
        <div><i class="sw" style="background:#FFD166;border-color:#FFF"></i>可升級（前置已滿）</div>
      </div>
    </div>
  </div>

  <div id="side">
    <div class="sec-head">節點詳情 · 增量疊加</div>
    <div id="detail"></div>
    <div id="sum-wrap">
      <div class="sec-head">增量疊加總覽（實時）</div>
      <div id="sum"></div>
    </div>
  </div>

  <div id="floats"></div>
  <div id="tip"></div>

  <div id="bottom">
    <div>左鍵升級 · 拖曳平移 · 滾輪縮放 · 雙擊復位 · <b>1–5</b> 分組聚焦 · <b>T</b> 顯示全圖 · <b>R</b> 復位視圖</div>
    <div class="proto">原型演示 · 不寫入遊戲存檔</div>
  </div>
</div>

<script>
const DATA = __DATA__;
const LABELS = __LABELS__;
const GROUPS = __GROUPS__;
const COLORS = __COLORS__;
const NODES = DATA.nodes;
const BY_ID = Object.fromEntries(NODES.map(n => [n.id, n]));
const CENTER = [1000, 800];
const CW = 1268, CH = 778;
const cv = document.getElementById('cv');
const ctx = cv.getContext('2d');
const tip = document.getElementById('tip');
const BR_ANGLES = {core:-90,tower:-50,barrack:-10,aura:30,skill:70,element:110,econ:150,event:190,armory:230};
const BR_SHORT = {core:'本體',tower:'箭塔',barrack:'兵營',aura:'光環',skill:'主動',element:'元素',econ:'經濟',event:'事件',armory:'軍械',root:'核心',incr:'增量'};
const DEMO_RANKS = {
  root:1, core_hp_1:1, core_hp_2:1, core_shield_1:1, core_regen_1:1,
  tower_dmg_1:1, tower_rate_1:1, barrack_hp_1:1, barrack_troops_1:1,
  econ_essence_1:1, aura_might_1:1,
  incr_core_hp:3, incr_core_shield:2, incr_core_regen:1,
  incr_tower_dmg:2, incr_barrack_hp:1, incr_econ_essence:1
};
const state = {
  ranks:{}, essence:60, spent:0, showAll:false, group:'',
  selected:'incr_core_hp', hover:'', cam:{x:0,y:0,s:0.55},
  drag:false, dragStart:null, dragCam:null, moved:false
};

function fmtVal(key, v){
  const meta = LABELS[key] || [key, 'flat'];
  const unit = meta[1];
  if(unit === 'pct') return (v>=0?'+':'') + (v*100).toFixed(0).replace(/\.0$/,'') + '%';
  if(unit === 'pct_neg') return (v<=0?'−':'+') + Math.abs(v*100).toFixed(0).replace(/\.0$/,'') + '%';
  if(unit === 'sec_neg') return (v<=0?'−':'+') + Math.abs(v).toFixed(1).replace(/\.0$/,'') + ' 秒';
  if(unit === 'm') return (v>=0?'+':'−') + Math.abs(v).toFixed(1) + 'm';
  if(unit === 'sec') return (v>=0?'+':'−') + Math.abs(v).toFixed(0) + ' 秒';
  return (v>=0?'+':'−') + Math.abs(v).toFixed(1).replace(/\.0$/,'');
}
function isIncr(n){ return n.max_rank > 1; }
function groupOf(n){ return isIncr(n) ? n.id.split('_')[1] : ''; }
function rank(id){ return state.ranks[id] || 0; }
function costOf(n, r){ return Math.max(0, n.cost + n.cost_step * r); }
function totalCost(n, r){ let s=0; for(let i=0;i<r;i++) s+=costOf(n,i); return s; }
function visible(n){
  if(state.showAll) return true;
  if(!n.requires.length) return true;
  return n.requires.some(r => rank(r) > 0);
}
function reqOk(n){ return n.requires.every(r => rank(r) > 0); }
function effAt(n, r){
  const out = {};
  if(r<=0) return out;
  for(const k in n.effects) out[k] = (out[k]||0) + n.effects[k];
  for(const k in n.effects_per_rank) out[k] = (out[k]||0) + n.effects_per_rank[k]*r;
  return out;
}
function sumEffects(){
  const tot = {};
  for(const n of NODES){
    const r = rank(n.id); if(r<=0) continue;
    const e = effAt(n,r);
    for(const k in e) tot[k] = (tot[k]||0) + e[k];
  }
  return tot;
}
function incrGroupLevel(g){
  let s=0;
  for(const n of NODES) if(isIncr(n) && groupOf(n)===g) s += rank(n.id);
  return s;
}
function toScreen(p){
  return [ (p[0]-CENTER[0])*state.cam.s + CW/2 + state.cam.x,
           (p[1]-CENTER[1])*state.cam.s + CH/2 + state.cam.y ];
}
function toWorld(x,y){
  return [ (x-CW/2-state.cam.x)/state.cam.s + CENTER[0],
           (y-CH/2-state.cam.y)/state.cam.s + CENTER[1] ];
}
function hitNode(x,y){
  let best=null, bd=1e9;
  const rad = Math.max(16, 27*state.cam.s);
  for(const n of NODES){
    if(!visible(n)) continue;
    const [sx,sy] = toScreen(n.pos);
    const d = Math.hypot(sx-x, sy-y);
    if(d <= rad && d < bd){ best=n; bd=d; }
  }
  return best;
}
function pathTo(id){
  const set = new Set(); let cur=id, guard=0;
  while(cur && guard++<40){
    set.add(cur);
    const n = BY_ID[cur];
    cur = (n && n.requires.length) ? n.requires[0] : '';
  }
  return set;
}

/* ------------------------------- reset / demo ------------------------------- */
function loadDemo(){
  state.ranks = Object.assign({}, DEMO_RANKS);
  let spent=0;
  for(const id in state.ranks) spent += totalCost(BY_ID[id], state.ranks[id]);
  state.spent = spent;
  state.essence = 60;
  state.showAll = false;
  state.group = '';
  state.selected = 'incr_core_hp';
  state.cam = {x:0,y:0,s:0.55};
  renderAll();
}
function resetTree(){
  state.ranks = {root:1};
  state.essence = 60 + state.spent;
  state.spent = 0;
  state.showAll = false;
  state.group = '';
  state.selected = 'root';
  state.cam = {x:0,y:0,s:0.55};
  renderAll();
}
function rankUp(id, toMax){
  const n = BY_ID[id]; if(!n) return false;
  if(!n.implemented || !reqOk(n)) return false;
  const r = rank(id);
  if(r >= n.max_rank) return false;
  const target = toMax ? n.max_rank : r+1;
  let need = 0;
  for(let i=r;i<target;i++) need += costOf(n,i);
  if(state.essence < need) return false;
  state.essence -= need;
  state.spent += need;
  state.ranks[id] = target;
  state.selected = id;
  const [sx,sy] = toScreen(n.pos);
  floatText(sx, sy-18, '+' + (target-r) + ' 級 · ' + firstEffect(n));
  renderAll();
  return true;
}
function firstEffect(n){
  const e = n.effects_per_rank;
  const k = Object.keys(e)[0];
  return k ? fmtVal(k, e[k]) : n.desc;
}
function floatText(x,y,text){
  const el = document.createElement('div');
  el.className='flt'; el.textContent=text;
  el.style.left=x+'px'; el.style.top=y+'px';
  document.getElementById('floats').appendChild(el);
  setTimeout(()=>el.remove(),1150);
}

/* ------------------------------- rendering ------------------------------- */
function renderAll(){
  document.getElementById('h-ess').textContent = state.essence;
  document.getElementById('h-inv').textContent = state.spent;
  const incrMax = NODES.filter(n=>isIncr(n)).reduce((a,n)=>a+n.max_rank,0);
  const incrNow = NODES.filter(n=>isIncr(n)).reduce((a,n)=>a+rank(n.id),0);
  document.getElementById('h-lv').textContent = incrNow + ' / ' + incrMax;
  const lit = NODES.filter(n=>rank(n.id)>0).length;
  document.getElementById('h-node').textContent = lit + ' / ' + NODES.length;
  document.getElementById('b-all').classList.toggle('on', state.showAll);
  renderGroups();
  renderDetail();
  renderSummary();
  draw();
}
function renderGroups(){
  const box = document.getElementById('groups');
  box.innerHTML = '';
  for(const g of GROUPS){
    const b = document.createElement('button');
    b.className = 'grp' + (state.group===g.key?' active':'');
    b.innerHTML = '<i class="dot" style="background:'+g.color+'"></i>'+
      '<span class="gname">'+g.label+'</span><span class="gsub">'+g.sub+'</span>'+
      '<span class="glv">'+incrGroupLevel(g.key)+'/30</span>';
    b.onclick = ()=> focusGroup(state.group===g.key ? '' : g.key);
    box.appendChild(b);
  }
}
function focusGroup(g){
  state.group = g;
  if(g){
    const ns = NODES.filter(n=>isIncr(n) && groupOf(n)===g);
    const cx = ns.reduce((a,n)=>a+n.pos[0],0)/ns.length;
    const cy = ns.reduce((a,n)=>a+n.pos[1],0)/ns.length;
    state.cam.s = 0.85;
    state.cam.x = (CENTER[0]-cx)*state.cam.s;
    state.cam.y = (CENTER[1]-cy)*state.cam.s;
    state.selected = ns[0].id;
    state.showAll = true;
  }else{
    state.cam = {x:0,y:0,s:0.55};
    state.showAll = false;
  }
  renderAll();
}
function renderDetail(){
  const box = document.getElementById('detail');
  const n = BY_ID[state.selected] || BY_ID.root;
  const r = rank(n.id), mr = n.max_rank, incr = isIncr(n);
  const col = COLORS[n.branch] || '#4D8280';
  const nextCost = r<mr ? costOf(n,r) : 0;
  const needMax = totalCost(n,mr)-totalCost(n,r);
  const can = n.implemented && reqOk(n) && r<mr && state.essence>=nextCost;
  const cur = effAt(n,r), nxt = effAt(n,r+1);
  let pips='';
  for(let i=0;i<mr;i++) pips += '<div class="pip'+(i<r?' on':(i===r?' next':''))+'"></div>';
  let ladder='';
  for(let i=0;i<mr;i++){
    ladder += '<span class="'+(i<r?'paid':(i===r?'now':''))+'">'+(i<r?'✓':'')+costOf(n,i)+'</span>';
    if(i<mr-1) ladder += '<span style="border:0;background:none;color:#546878">→</span>';
  }
  const reqLine = n.requires.length
    ? n.requires.map(id=>'<b class="'+(rank(id)>0?'ok':'no')+'">'+(rank(id)>0?'✓':'✗')+' '+(BY_ID[id]?BY_ID[id].name:id)+'</b>').join('　')
    : '<b class="ok">✓ 起點</b>';
  const perRankKeys = Object.keys(n.effects_per_rank);
  let effHtml = '';
  if(perRankKeys.length){
    effHtml += '<div class="kv"><div class="k">每級增量</div><div class="v hi">'+
      perRankKeys.map(k=>fmtVal(k,n.effects_per_rank[k])+' '+LABELS[k][0]).join('　')+'</div></div>';
    effHtml += '<div class="kv"><div class="k">當前累計（'+r+' 級）</div><div class="v cur">'+
      (r>0 ? Object.keys(cur).map(k=>fmtVal(k,cur[k])+' '+LABELS[k][0]).join('　') : '尚未投入')+'</div></div>';
    if(r<mr) effHtml += '<div class="kv"><div class="k">下一級預覽（'+(r+1)+' 級）</div><div class="v">'+
      Object.keys(nxt).map(k=>fmtVal(k,nxt[k])+' '+LABELS[k][0]).join('　')+'</div></div>';
  }else{
    const ks = Object.keys(cur);
    effHtml += '<div class="kv"><div class="k">效果</div><div class="v cur">'+
      (ks.length ? ks.map(k=>fmtVal(k,cur[k])+' '+LABELS[k][0]).join('　') : n.desc)+'</div></div>';
  }
  box.innerHTML =
    '<div class="d-type"><span class="pill">'+(incr?'增量樞紐 · 可疊加':'主幹機制 · 單級')+'</span>'+
      '<span class="pill branch" style="color:'+col+';border-color:'+col+'55">'+BR_SHORT[n.branch]+'</span></div>'+
    '<div class="d-name">'+n.name+'</div><div class="d-desc">'+n.desc+'</div>'+
    '<div class="rank-row"><span class="rank-big">'+r+'</span><span class="rank-max">/ '+mr+' 級</span>'+
      (r===mr?'<span class="rank-cap" style="color:var(--green)">已點滿</span>':'')+'</div>'+
    '<div class="pips">'+pips+'</div>'+
    effHtml +
    (incr ? '<div class="kv"><div class="k">逐級成本階梯（精華）</div><div class="ladder">'+ladder+'</div></div>' : '')+
    '<div class="req">前置：'+reqLine+'</div>'+
    '<div class="d-btns">'+
      '<button class="btn primary" id="b-up" '+(can?'':'disabled')+'>'+
        (r>=mr?'已滿級':(n.implemented ? (reqOk(n)?'升一級 · '+nextCost+' 精華':'前置未滿') : '未開放'))+'</button>'+
      (incr && r<mr ? '<button class="btn" id="b-max" '+((n.implemented && reqOk(n) && state.essence>=needMax)?'':'disabled')+'>直達滿級 · '+needMax+'</button>' : '')+
    '</div>';
  const up = document.getElementById('b-up'); if(up) up.onclick = ()=>rankUp(n.id,false);
  const mx = document.getElementById('b-max'); if(mx) mx.onclick = ()=>rankUp(n.id,true);
}
function renderSummary(flashKeys){
  const box = document.getElementById('sum');
  const tot = sumEffects();
  const keys = Object.keys(tot).sort((a,b)=>Math.abs(tot[b])-Math.abs(tot[a]));
  if(!keys.length){
    box.innerHTML = '<div class="empty">尚未投入增量<br>點擊星盤上的星金樞紐開始疊加</div>';
    return;
  }
  const maxAbs = Math.max(...keys.map(k=>Math.abs(tot[k])), 1);
  // 計算來自增量樞紐的份額
  const fromIncr = {};
  for(const n of NODES){
    if(!isIncr(n) || rank(n.id)<=0) continue;
    const e = effAt(n, rank(n.id));
    for(const k in e) fromIncr[k] = (fromIncr[k]||0) + e[k];
  }
  box.innerHTML = keys.map(k=>{
    const meta = LABELS[k]||[k,'flat'];
    const share = Math.min(100, Math.abs(fromIncr[k]||0)/maxAbs*100);
    return '<div class="sum-row'+((flashKeys||[]).includes(k)?' flash':'')+'">'+
      '<div class="sum-top"><span class="sum-name">'+meta[0]+'</span>'+
      '<span class="sum-val'+((fromIncr[k]||0)!==0?' inc':'')+'">'+fmtVal(k,tot[k])+'</span></div>'+
      '<div class="sum-bar"><i style="width:'+share.toFixed(1)+'%"></i></div>'+
      '<div class="sum-src">增量樞紐貢獻：'+((fromIncr[k]||0)?fmtVal(k,fromIncr[k]):'—')+'</div></div>';
  }).join('');
}

/* ------------------------------- canvas draw ------------------------------- */
const STARS = (()=>{ let s=1337, arr=[]; for(let i=0;i<150;i++){s=(s*1103515245+12345)&0x7fffffff;
  const x=s%2000, y=(s>>8)%1600; arr.push([x,y,(s>>16)%3+1]);} return arr; })();
function draw(){
  ctx.imageSmoothingEnabled = false;
  ctx.fillStyle = '#090E13'; ctx.fillRect(0,0,CW,CH);
  const [cx,cy] = toScreen(CENTER);
  const s = state.cam.s;
  // 星點
  for(const st of STARS){
    const [sx,sy] = toScreen(st);
    if(sx<0||sx>CW||sy<0||sy>CH) continue;
    ctx.fillStyle = st[2]===3?'#2C4650':'#1B2C36';
    ctx.fillRect(Math.round(sx),Math.round(sy),1,1);
  }
  // 星軌（分段）
  ctx.strokeStyle = 'rgba(77,130,128,0.28)'; ctx.lineWidth = 1;
  for(const rad of [130,260,400,540,680]){
    const R = rad*s;
    for(let i=0;i<96;i+=3){
      const a0=Math.PI*2*i/96, a1=Math.PI*2*(i+1)/96;
      ctx.beginPath();
      ctx.moveTo(Math.round(cx+Math.cos(a0)*R),Math.round(cy+Math.sin(a0)*R));
      ctx.lineTo(Math.round(cx+Math.cos(a1)*R),Math.round(cy+Math.sin(a1)*R));
      ctx.stroke();
    }
  }
  // 主幹放射線
  for(const b in BR_ANGLES){
    const a = BR_ANGLES[b]*Math.PI/180;
    ctx.strokeStyle = hexA(COLORS[b]||'#2F5C5C', 0.16);
    ctx.beginPath(); ctx.moveTo(cx,cy);
    ctx.lineTo(cx+Math.cos(a)*720*s, cy+Math.sin(a)*720*s); ctx.stroke();
  }
  // 分組聚焦星區（依該組 6 個樞紐實際包圍盒）
  if(state.group){
    const g = GROUPS.find(x=>x.key===state.group);
    const ns = NODES.filter(n=>isIncr(n)&&groupOf(n)===g.key);
    const pts = ns.map(n=>toScreen(n.pos));
    const xs = pts.map(p=>p[0]), ys = pts.map(p=>p[1]);
    const pad = 28;
    const bx = Math.min(...xs)-pad, by = Math.min(...ys)-pad;
    const bw = Math.max(...xs)-Math.min(...xs)+pad*2, bh = Math.max(...ys)-Math.min(...ys)+pad*2;
    ctx.fillStyle = hexA(g.color, 0.07);
    ctx.fillRect(Math.round(bx),Math.round(by),Math.round(bw),Math.round(bh));
    ctx.strokeStyle = hexA(g.color, 0.65); ctx.lineWidth = 2; ctx.setLineDash([6,4]);
    ctx.strokeRect(Math.round(bx),Math.round(by),Math.round(bw),Math.round(bh));
    ctx.setLineDash([]);
    ctx.font='bold 12px "Microsoft YaHei",sans-serif'; ctx.textAlign='center';
    ctx.fillStyle = g.color;
    ctx.fillText(g.label+' · '+g.sub+'（6 樞紐 / 30 級）', Math.round(bx+bw/2), Math.round(by-8));
  }
  const focus = state.hover || state.selected;
  const path = pathTo(focus);
  const dimOthers = state.group !== '';
  // 連線
  for(const n of NODES){
    if(!visible(n)) continue;
    const [tx,ty] = toScreen(n.pos);
    const col = COLORS[n.branch] || '#4D8280';
    for(const rid of n.requires){
      const p = BY_ID[rid]; if(!p || !visible(p)) continue;
      const [fx,fy] = toScreen(p.pos);
      const pr = rank(rid), cr = rank(n.id);
      const inc = isIncr(n);
      let lc = '#22323C', lw = 1.2;
      if(pr>0 && cr>0){ lc = inc ? '#FFD166' : hexA(col,0.7); lw = inc ? 2.4 : 1.8; }
      else if(pr>0){ lc = inc ? '#B08C4A' : '#344B57'; lw = inc ? 1.8 : 1.2; }
      if(path.has(n.id) && path.has(rid)){ lc = '#FFD166'; lw = 3.0; }
      if(dimOthers){
        const inGroup = isIncr(n)&&groupOf(n)===state.group;
        if(!inGroup && !path.has(n.id)) lc = hexA(lc,0.22);
      }
      ctx.strokeStyle = lc; ctx.lineWidth = lw;
      ctx.beginPath();
      ctx.moveTo(Math.round(fx),Math.round(fy));
      ctx.lineTo(Math.round(fx),Math.round(ty));
      ctx.lineTo(Math.round(tx),Math.round(ty));
      ctx.stroke();
    }
  }
  // 節點
  for(const n of NODES){ if(visible(n)) drawNode(n, path.has(n.id)); }
  ctx.textAlign='left';
}
function hexA(hex,a){
  const h=hex.replace('#',''), r=parseInt(h.slice(0,2),16), g=parseInt(h.slice(2,4),16), b=parseInt(h.slice(4,6),16);
  return 'rgba('+r+','+g+','+b+','+a+')';
}
function drawNode(n, onPath){
  const [x,y] = toScreen(n.pos);
  const s = state.cam.s;
  const r = rank(n.id), mr = n.max_rank;
  const incr = isIncr(n), root = n.tier===0;
  const done = r>=mr, can = n.implemented && reqOk(n) && r<mr && state.essence>=costOf(n,r);
  const hov = state.hover===n.id || state.selected===n.id;
  const dim = state.group && !(incr && groupOf(n)===state.group) && !onPath;
  const size = Math.round((root?50:(incr?54:32)) * Math.max(0.76, s));
  const half = Math.round(size/2);
  let col = COLORS[n.branch] || '#4D8280';
  if(incr) col = '#FFD166';
  let border = '#4C6270', fill = '#131E27';
  if(!n.implemented){ border='#33414B'; }
  else if(r>0){ border = col; fill = hexA(col, incr?0.24:0.26); }
  else if(incr && can){ border = '#FFD166'; fill = '#2A2415'; }
  else if(onPath){ border = '#E0C68A'; }
  if(dim){ border = hexA(border,0.35); fill = '#111A22'; }
  ctx.save();
  if(dim) ctx.globalAlpha = 0.38;
  // 光暈（增量樞紐更強，凸顯疊加主角）
  if(incr && (r>0 || can)){
    ctx.fillStyle = hexA(col, r>0?0.16:0.10);
    ctx.fillRect(x-half-9,y-half-9,size+18,size+18);
    ctx.fillStyle = hexA(col, r>0?0.22:0.14);
    ctx.fillRect(x-half-4,y-half-4,size+8,size+8);
  }else if(r>0 || root || hov){
    ctx.fillStyle = hexA(col, r>0?0.11:0.08);
    ctx.fillRect(x-half-4,y-half-4,size+8,size+8);
  }
  // 主體
  ctx.fillStyle = fill; ctx.fillRect(x-half,y-half,size,size);
  ctx.strokeStyle = border; ctx.lineWidth = (r>0 || (incr && can)) ? 2.5 : 1.2;
  ctx.strokeRect(x-half,y-half,size,size);
  if(incr){
    // 增量樞紐：內框 + 四角切口
    ctx.strokeStyle = hexA(col, r>0?0.75:0.35); ctx.lineWidth=1;
    ctx.strokeRect(x-half+4,y-half+4,size-8,size-8);
    ctx.fillStyle = border;
    const c=3;
    ctx.fillRect(x-half-2,y-half-2,c,c); ctx.fillRect(x+half-c,y-half-2,c,c);
    ctx.fillRect(x-half-2,y+half-c,c,c); ctx.fillRect(x+half-c,y+half-c,c,c);
  }
  if(hov){
    ctx.strokeStyle = '#FFFFFF'; ctx.lineWidth=1;
    ctx.strokeRect(x-half-2,y-half-2,size+4,size+4);
  }
  // 中心像素符號
  const m = Math.max(4, Math.round(size*0.19));
  ctx.fillStyle = border;
  if(root){
    ctx.beginPath(); ctx.moveTo(x,y-m-2); ctx.lineTo(x+m+2,y);
    ctx.lineTo(x,y+m+2); ctx.lineTo(x-m-2,y); ctx.closePath(); ctx.fill();
    ctx.fillStyle = '#0E1A20';
    ctx.beginPath(); ctx.moveTo(x,y-m*0.5); ctx.lineTo(x+m*0.5,y);
    ctx.lineTo(x,y+m*0.5); ctx.lineTo(x-m*0.5,y); ctx.closePath(); ctx.fill();
  }else{
    ctx.fillRect(x-m,y-m,m*2,m*2);
    ctx.fillStyle = fill;
    ctx.fillRect(x-Math.round(m*0.42),y-Math.round(m*0.42),Math.round(m*0.84),Math.round(m*0.84));
    if(incr && r>0){
      ctx.fillStyle = '#FFE9A8';
      ctx.fillRect(x-2,y-2,4,4);
    }
  }
  // 增量等級槽（底部 5 格）
  if(incr && s>=0.45){
    const pw=8, ph=5, gap=2, totalW=mr*pw+(mr-1)*gap;
    const bx=Math.round(x-totalW/2), by=y+half-3;
    for(let i=0;i<mr;i++){
      ctx.fillStyle = i<r ? '#FFD166' : '#1E2C36';
      ctx.fillRect(bx+i*(pw+gap), by, pw, ph);
      ctx.strokeStyle = i<r ? '#FFE9A8' : '#3B505C'; ctx.lineWidth=1;
      ctx.strokeRect(bx+i*(pw+gap)+0.5, by+0.5, pw-1, ph-1);
    }
  }
  // 等級標籤
  const label = !n.implemented ? '—' : (done ? (mr>1?'MAX':'✓') : (r+'/'+mr));
  ctx.font = (incr?'bold ':'') + (incr?11:10) + 'px Consolas,monospace'; ctx.textAlign='center';
  ctx.fillStyle = (r>0 && !done) ? '#FFD166' : (done ? '#A5D7D8' : '#5D7382');
  ctx.fillText(label, Math.round(x), Math.round(y+half+12));
  if(hov && !root){
    ctx.font = '12px "Microsoft YaHei",sans-serif';
    ctx.fillStyle = '#E4ECEF';
    ctx.fillText(n.name, Math.round(x), Math.round(y-half-8));
  }
  ctx.restore();
}

/* ------------------------------- interaction ------------------------------- */
function localPos(e){
  const r = cv.getBoundingClientRect();
  return [ (e.clientX-r.left)*CW/r.width, (e.clientY-r.top)*CH/r.height ];
}
function showTip(n, x, y){
  const r = rank(n.id), mr = n.max_rank;
  const nc = r<mr ? costOf(n,r) : 0;
  const p = Object.keys(n.effects_per_rank).map(k=>fmtVal(k,n.effects_per_rank[k])+' '+LABELS[k][0]).join('，');
  tip.innerHTML = '<div class="tt">'+n.name+'　<span style="color:#A5D7D8">'+r+'/'+mr+'</span></div>'+
    '<div>'+n.desc+'</div>'+
    (p?'<div class="td">每級：'+p+'</div>':'')+
    '<div class="td">'+(r>=mr?'已點滿':(reqOk(n)?'升級花費：'+nc+' 精華':'前置未滿'))+'</div>';
  tip.style.display='block';
  const st = document.getElementById('stage').getBoundingClientRect();
  const scale = st.width/1600;
  let tx = (x+CW+16)*scale, ty=(y+76+10)*scale;
  if(tx+270>st.width) tx = (x-270)*scale;
  tip.style.left = Math.max(8,tx)+'px';
  tip.style.top = Math.max(8,ty)+'px';
}
cv.addEventListener('mousedown', e=>{
  const [x,y]=localPos(e);
  state.drag=true; state.moved=false;
  state.dragStart=[x,y]; state.dragCam=[state.cam.x,state.cam.y];
  cv.classList.add('drag');
});
window.addEventListener('mousemove', e=>{
  if(state.drag){
    const [x,y]=localPos(e);
    if(Math.hypot(x-state.dragStart[0], y-state.dragStart[1])>4){
      state.moved=true;
      state.cam.x = state.dragCam[0] + x-state.dragStart[0];
      state.cam.y = state.dragCam[1] + y-state.dragStart[1];
      tip.style.display='none'; draw();
    }
    return;
  }
  const [x,y]=localPos(e);
  if(x<0||x>CW||y<0||y>CH){ state.hover=''; tip.style.display='none'; draw(); return; }
  const n = hitNode(x,y);
  const hid = n?n.id:'';
  if(hid!==state.hover){ state.hover=hid; draw(); }
  if(n) showTip(n,x,y); else tip.style.display='none';
});
window.addEventListener('mouseup', e=>{
  if(!state.drag) return;
  state.drag=false; cv.classList.remove('drag');
  if(state.moved) return;
  const [x,y]=localPos(e);
  const n = hitNode(x,y);
  if(n){
    state.selected = n.id;
    if(!rankUp(n.id,false)) renderAll();
  }
});
cv.addEventListener('wheel', e=>{
  e.preventDefault();
  const [x,y]=localPos(e);
  const [wx,wy]=toWorld(x,y);
  const ns = Math.max(0.34, Math.min(1.65, state.cam.s*(e.deltaY<0?1.12:0.89)));
  state.cam.s = ns;
  state.cam.x = x - CW/2 - (wx-CENTER[0])*ns;
  state.cam.y = y - CH/2 - (wy-CENTER[1])*ns;
  draw();
},{passive:false});
cv.addEventListener('dblclick', ()=>{ state.cam={x:0,y:0,s:0.55}; state.group=''; state.showAll=false; renderAll(); });

document.getElementById('b-all').onclick = ()=>{ state.showAll=!state.showAll;
  if(!state.showAll) state.group=''; renderAll(); };
document.getElementById('b-reset').onclick = resetTree;
document.getElementById('b-demo').onclick = loadDemo;
document.getElementById('b-close').onclick = ()=>{ state.group=''; state.showAll=false;
  state.cam={x:0,y:0,s:0.55}; renderAll(); };
window.addEventListener('keydown', e=>{
  if(e.key>='1'&&e.key<='5') focusGroup(GROUPS[+e.key-1].key);
  else if(e.key==='Escape') focusGroup('');
  else if(e.key.toLowerCase()==='t'){ state.showAll=!state.showAll; renderAll(); }
  else if(e.key.toLowerCase()==='r'){ state.cam={x:0,y:0,s:0.55}; renderAll(); }
});
function fitStage(){
  const sc = Math.min(window.innerWidth/1600, window.innerHeight/900);
  document.getElementById('stage').style.transform = 'translate(-50%,-50%) scale('+sc+')';
}
window.addEventListener('resize', fitStage);
fitStage();
loadDemo();
</script>
</body>
</html>
"""

def main():
    labels = {k: list(v) for k, v in EFFECT_LABELS.items()}
    out = (HTML
           .replace("__DATA__", json.dumps(DATA, ensure_ascii=False, separators=(",", ":")))
           .replace("__LABELS__", json.dumps(labels, ensure_ascii=False, separators=(",", ":")))
           .replace("__GROUPS__", json.dumps(GROUPS, ensure_ascii=False, separators=(",", ":")))
           .replace("__COLORS__", json.dumps(BRANCHES, ensure_ascii=False, separators=(",", ":"))))
    p = ROOT / "design/crystal-tree-ui-prototype.html"
    p.write_text(out, encoding="utf-8")
    print("wrote", p, len(out), "chars")

if __name__ == "__main__":
    main()
