const fs = require('fs');
const path = require('path');
const { createCanvas } = require('@napi-rs/canvas');

const ROOT = __dirname;
const registry = {};

global.window = global;
global.document = {
  createElement(tag) {
    const c = createCanvas(80, 80);
    c.tagName = String(tag).toUpperCase();
    return c;
  },
};
global.Image = class {};
global.requestAnimationFrame = (fn) => setTimeout(fn, 16);

window.pixelBatch = function (key, arr) {
  registry[key] = arr;
};

const collDir = path.join(ROOT, 'collection');
for (const f of fs.readdirSync(collDir).filter((x) => x.endsWith('.js'))) {
  const code = fs.readFileSync(path.join(collDir, f), 'utf8');
  try {
    new Function('window', 'document', code)(global.window, global.document);
  } catch (e) {
    console.error('LOAD FAIL', f, e.message);
  }
}

function nameOf(fn) {
  const s = fn.toString();
  const m = [...s.matchAll(/return\s+([A-Za-z0-9_]+_(?:iso|hi|16bit|8bit|mono))\s*;/g)];
  return m.length ? m[m.length - 1][1] : null;
}

const frames = [0, 4, 8, 12, 16, 20];
const outIso = path.join(ROOT, 'out', 'iso');
const outAnim = path.join(ROOT, 'out', 'iso_anim');
const outHi = path.join(ROOT, 'out', 'hi');
for (const d of [outIso, outAnim, outHi]) fs.mkdirSync(d, { recursive: true });

let count = 0;
for (const [bkey, arr] of Object.entries(registry)) {
  const style = bkey.split('-')[1];
  arr.forEach((factory, i) => {
    const nm = nameOf(factory) || `${bkey}_${i}`;
    try {
      const fn = typeof factory() === 'function' ? factory() : factory;
      const c0 = fn(0);
      const buf0 = c0.toBuffer('image/png');
      const target = style === 'iso' ? outIso : style === 'hi' ? outHi : null;
      if (!target) return;
      fs.writeFileSync(path.join(target, nm + '.png'), buf0);
      if (style === 'iso') {
        const strip = createCanvas(c0.width * frames.length, c0.height);
        const sctx = strip.getContext('2d');
        for (let k = 0; k < frames.length; k++) {
          const c = fn(frames[k]);
          sctx.drawImage(c, k * c.width, 0);
        }
        fs.writeFileSync(path.join(outAnim, nm + '.png'), strip.toBuffer('image/png'));
      }
      count++;
    } catch (e) {
      console.error('RENDER FAIL', bkey, i, nm, e.message);
    }
  });
}
console.log('rendered', count, 'sprite files; registry keys:', Object.keys(registry).length);
