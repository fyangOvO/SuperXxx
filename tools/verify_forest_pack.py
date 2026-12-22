# -*- coding: utf-8 -*-
"""Independent L1 + multi-frame + manifest audit for the full forest-enemies pack (40 sheets).

Own implementation (numpy/PIL only); does NOT import the generator's l1_metrics.py / diag_flat.py / furstyle.py.
Usage: python verify_forest_pack.py [kind ...]
Writes design/forest_enemies_pack_audit.json and exits 1 if any gate fails.
"""
import json, sys, time
from pathlib import Path

import numpy as np
from PIL import Image

DELIV = Path(r"C:/Users/11265/Doubao/chats/2026-12-16/new-chat-0/art_delivery/forest_enemies")
OUT = Path(r"D:/超級混亂/design/forest_enemies_pack_audit.json")

STD = dict(frame=768, baseline=660, world=[200, 200], col_lo=40, col_hi=72)
SMALL = dict(frame=512, baseline=440, world=[120, 120], col_lo=40, col_hi=72)
BOSS = dict(frame=1536, baseline=1320, world=[550, 550], col_lo=80, col_hi=120)
FPS = dict(idle=(5, True), move=(8, True), attack=(12, False), hurt=(12, False), death=(10, False), spawn=(8, False), phase2=(8, False))
FIVE = ['idle', 'move', 'attack', 'hurt', 'death']
SPEC = {
    'boar': (STD, FIVE), 'bison': (STD, FIVE), 'swarm': (SMALL, FIVE), 'spider': (SMALL, FIVE), 'centipede': (SMALL, FIVE),
    'flower': (SMALL, ['idle', 'attack', 'hurt', 'death']), 'vine': (SMALL, ['idle', 'attack', 'hurt', 'death']),
    'boss': (BOSS, ['idle', 'move', 'attack', 'hurt', 'death', 'spawn', 'phase2']),
}
TH = dict(cov_min=45.0, adj_lo=4.0, adj_hi=8.0, jump_max=12.0, same_min=55.0, iso_max=5.0, mono_max=24,
          baseline_drift=2.0, centroid_drift=8.0, wh_diff=3.0)


def frame_metrics(fr):
    a = fr[:, :, 3]
    m = a > 0
    n = int(m.sum())
    H, W = m.shape
    rgb = fr[:, :, :3].astype(np.int16)
    cols = np.unique(rgb[m].reshape(-1, 3), axis=0)
    d = []
    take = m[:, :-1] & m[:, 1:]
    d.append((np.abs(rgb[:, 1:, :] - rgb[:, :-1, :]).sum(axis=2) / 3.0)[take])
    take = m[:-1, :] & m[1:, :]
    d.append((np.abs(rgb[1:, :, :] - rgb[:-1, :, :]).sum(axis=2) / 3.0)[take])
    d = np.concatenate(d)
    pad = np.zeros((H + 2, W + 2, 3), np.int16)
    pad[1:-1, 1:-1] = rgb
    pm = np.zeros((H + 2, W + 2), bool)
    pm[1:-1, 1:-1] = m
    same = np.zeros(m.shape, bool)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx == 0 and dy == 0:
                continue
            nb = pad[1 + dy:1 + dy + H, 1 + dx:1 + dx + W]
            nm = pm[1 + dy:1 + dy + H, 1 + dx:1 + dx + W]
            same |= nm & np.all(nb == rgb, axis=2)
    iso = int((m & ~same).sum())
    # maximal same-colour square DP (row-wise, python loop)
    dp = np.zeros(W, np.int32)
    best = 0
    for y in range(1, H):
        eq_up = m[y] & m[y - 1] & np.all(rgb[y] == rgb[y - 1], axis=1)
        eq_left = np.zeros(W, bool)
        eq_left[1:] = m[y, 1:] & m[y, :-1] & np.all(rgb[y, 1:] == rgb[y, :-1], axis=1)
        eq_diag = np.zeros(W, bool)
        eq_diag[1:] = m[y, 1:] & m[y - 1, :-1] & np.all(rgb[y, 1:] == rgb[y - 1, :-1], axis=1)
        ok = eq_up & eq_left & eq_diag
        if not ok.any():
            dp = m[y].astype(np.int32)
            best = max(best, 1 if dp.any() else 0)
            continue
        nd = np.where(m[y], 1, 0).astype(np.int32)
        prev = dp.copy()
        for x in np.nonzero(ok)[0]:
            nd[x] = 1 + min(prev[x], nd[x - 1], prev[x - 1])
        dp = nd
        best = max(best, int(dp.max()))
    ys, xs = np.nonzero(m)
    return dict(opaque=n, coverage=round(100.0 * n / (H * W), 2), colours=int(len(cols)),
                adj=round(float(d.mean()), 3), jump=round(float(100.0 * (d > 30).mean()), 3),
                same=round(float(100.0 * (d == 0).mean()), 3),
                isolated=round(100.0 * iso / n, 3), mono_sq=int(best),
                alpha_vals=[int(v) for v in np.unique(a)],
                bbox=[int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())],
                centroid=[round(float(xs.mean()), 2), round(float(ys.mean()), 2)])


def audit_sheet(kind, state, spec):
    errs, warns = [], []
    F = spec['frame']; base = spec['baseline']
    path = DELIV / ('%s_%s.png' % (kind, state))
    if not path.exists():
        return dict(ok=False, errs=['missing file'], warns=[])
    im = Image.open(path).convert('RGBA')
    if im.size != (F * 8, F):
        errs.append('sheet size %s != %s' % (im.size, (F * 8, F)))
    arr = np.asarray(im)
    per = []
    for i in range(8):
        m = frame_metrics(arr[:, F * i:F * (i + 1)])
        f = []
        if m['coverage'] < TH['cov_min']: f.append('coverage')
        if not (spec['col_lo'] <= m['colours'] <= spec['col_hi']): f.append('colours')
        if not (TH['adj_lo'] <= m['adj'] <= TH['adj_hi']): f.append('adj')
        if m['jump'] > TH['jump_max']: f.append('jump')
        if m['same'] < TH['same_min']: f.append('same')
        if m['isolated'] > TH['iso_max']: f.append('isolated')
        if m['mono_sq'] > TH['mono_max']: f.append('mono_sq')
        if m['alpha_vals'] != [0, 255]: f.append('alpha')
        m['fails'] = f
        per.append(m)
        if f:
            errs.append('F%d L1 fail %s' % (i, f))
    bl = [m['bbox'][3] for m in per]
    cx = [m['centroid'][0] for m in per]; cy = [m['centroid'][1] for m in per]
    w = [m['bbox'][2] - m['bbox'][0] + 1 for m in per]; h = [m['bbox'][3] - m['bbox'][1] + 1 for m in per]
    bdrift = max(bl) - min(bl)
    cdrift = [round(max(cx) - min(cx), 2), round(max(cy) - min(cy), 2)]
    wv = round(100.0 * (max(w) - min(w)) / (sum(w) / 8.0), 2); hv = round(100.0 * (max(h) - min(h)) / (sum(h) / 8.0), 2)
    if bdrift > TH['baseline_drift']: errs.append('baseline drift %d (%s)' % (bdrift, sorted(set(bl))))
    # spec §一/§五: foot baseline is fixed at nominal y and the drift across the 8 frames must be <= 2px
    if any(abs(b - base) > TH['baseline_drift'] for b in bl): errs.append('baseline off nominal %d: %s' % (base, sorted(set(bl))))
    # multi-frame discipline: strict on loop states (idle/move = cycle, must not jitter); one-shot action states (attack/hurt/death/spawn/phase2)
    # legitimately change silhouette -> informational + relaxed ceiling only
    loop_state = state in ('idle', 'move')
    lim_c, lim_wh = (TH['centroid_drift'], TH['wh_diff']) if loop_state else (26.0, 12.0)
    note = []
    if max(cdrift) > lim_c:
        (errs if loop_state else note).append('centroid drift %s' % cdrift)
    if wv > lim_wh:
        (errs if loop_state else note).append('width var %.2f%%' % wv)
    if hv > lim_wh:
        (errs if loop_state else note).append('height var %.2f%%' % hv)
    if (not loop_state) and (max(cdrift) > TH['centroid_drift'] or wv > TH['wh_diff'] or hv > TH['wh_diff']):
        warns.append('pose-change drift (one-shot state, informational): centroid %s wv %.2f hv %.2f' % (cdrift, wv, hv))
    # pairwise difference
    frames = [arr[:, F * i:F * (i + 1)].astype(np.int16) for i in range(8)]
    pairs = []
    for i in range(8):
        for j in range(i + 1, 8):
            a = frames[i]; b = frames[j]
            ia = a[..., 3] > 0; ib = b[..., 3] > 0
            ch = int(((np.abs(a[..., :3] - b[..., :3]).sum(axis=2) > 0) | (ia != ib)).sum())
            pairs.append((ch, i, j))
    pairs.sort()
    nan = np.mean([m['opaque'] for m in per])
    mind = pairs[0]
    # near-duplicate rule: any pair < 1.2% of subject is a dup, EXCEPT death F6/F7 (landed and settled)
    bad_pairs = [(c, i, j) for (c, i, j) in pairs if c < 0.012 * nan and not (state == 'death' and (i, j) == (6, 7))]
    if bad_pairs:
        errs.append('near-duplicate frames %s' % bad_pairs[:3])
    return dict(ok=not errs, errs=errs, warns=warns, size=list(im.size), per_frame=per,
                baseline_y=bl, baseline_drift=bdrift, centroid_drift=cdrift, width_var_pct=wv, height_var_pct=hv,
                min_pair_diff=[mind[0], mind[1], mind[2]], min_pair_pct=round(100.0 * mind[0] / nan, 2))


def main():
    kinds = sys.argv[1:] or list(SPEC)
    res = dict(generated_at=time.strftime('%Y-%m-%d %H:%M:%S'), kinds={})
    total_err = 0
    for kind in kinds:
        spec, states = SPEC[kind]
        res['kinds'][kind] = {}
        for st in states:
            t0 = time.time()
            r = audit_sheet(kind, st, spec)
            r['sec'] = round(time.time() - t0, 1)
            res['kinds'][kind][st] = r
            total_err += 0 if r['ok'] else 1
            per = r.get('per_frame', [])
            if per:
                print('%-10s %-7s %s cov %.1f-%.1f col %d-%d adj %.2f-%.2f jump %.1f same %.1f iso %.2f mono %d bl %s cen %s wv %.2f hv %.2f mind %d (%.2f%%)' % (
                    kind, st, 'PASS' if r['ok'] else 'FAIL', min(m['coverage'] for m in per), max(m['coverage'] for m in per),
                    min(m['colours'] for m in per), max(m['colours'] for m in per), min(m['adj'] for m in per), max(m['adj'] for m in per),
                    max(m['jump'] for m in per), min(m['same'] for m in per), max(m['isolated'] for m in per), max(m['mono_sq'] for m in per),
                    r['baseline_y'], r['centroid_drift'], r['width_var_pct'], r['height_var_pct'], r['min_pair_diff'][0], r['min_pair_pct']))
            else:
                print('%-10s %-7s FAIL %s' % (kind, st, r['errs']))
            for e in r['errs']:
                if not e.startswith('F'): print('    !', e)
            sys.stdout.flush()
        if kind == 'boss':
            # phase2 must be distinguishable from idle frame-by-frame (not a near-copy) and must be a hue/heat shift
            # (ice-blue antlers -> dark purple crimson + glowing cracks), not a flat whole-image recolour.
            try:
                F = BOSS['frame']
                a_i = np.asarray(Image.open(DELIV / 'boss_idle.png').convert('RGBA')).astype(np.int16)
                a_p = np.asarray(Image.open(DELIV / 'boss_phase2.png').convert('RGBA')).astype(np.int16)
                per_p2 = []
                for i in range(8):
                    p = a_p[:, F * i:F * (i + 1)]
                    pm = p[..., 3] > 0
                    best = None
                    for j in range(8):
                        q = a_i[:, F * j:F * (j + 1)]
                        qm = q[..., 3] > 0
                        ch = (np.abs(p[..., :3] - q[..., :3]).sum(axis=2) > 0) | (pm != qm)
                        frac = float(ch.sum()) / float(np.mean([pm.sum(), qm.sum()]))
                        if best is None or frac < best[0]:
                            best = (frac, j)
                    # colour shift restricted to pixels where both frames are opaque and differ
                    q = a_i[:, F * best[1]:F * (best[1] + 1)]
                    both = pm & (q[..., 3] > 0)
                    diff = both & (np.abs(p[..., :3] - q[..., :3]).sum(axis=2) > 0)
                    drb = float((p[..., 0] - p[..., 2])[diff].mean() - (q[..., 0] - q[..., 2])[diff].mean()) if diff.any() else 0.0
                    # fraction of the frame that stayed identical (a "whole-image recolour" would change ~everything)
                    subj = pm | qm
                    same_frac = float((~ch & subj).sum()) / float(subj.sum())
                    per_p2.append(dict(frame=i, nearest_idle=best[1], diff_frac=round(best[0], 4),
                                       warm_shift_rb=round(drb, 2), unchanged_frac=round(same_frac, 4)))
                p2_err = []
                if min(x['diff_frac'] for x in per_p2) < 0.05:
                    p2_err.append('phase2 frame too close to idle (min diff_frac %.3f)' % min(x['diff_frac'] for x in per_p2))
                if min(x['warm_shift_rb'] for x in per_p2) < 12.0:
                    p2_err.append('phase2 changed pixels are not a cold->crimson shift (min mean d(R-B) %.1f)' % min(x['warm_shift_rb'] for x in per_p2))
                if max(x['unchanged_frac'] for x in per_p2) < 0.10:
                    p2_err.append('phase2 looks like a whole-image recolour (unchanged_frac < 0.10)')
                res['boss_phase2_vs_idle'] = dict(per_frame=per_p2, errs=p2_err, ok=not p2_err)
                total_err += len(p2_err)
                print('boss phase2 vs idle:', 'PASS' if not p2_err else p2_err,
                      'min diff_frac %.3f warm_shift %.1f unchanged %.3f' % (min(x['diff_frac'] for x in per_p2),
                                                                              min(x['warm_shift_rb'] for x in per_p2),
                                                                              max(x['unchanged_frac'] for x in per_p2)))
            except Exception as e:  # noqa
                res['boss_phase2_vs_idle'] = dict(errs=['check failed: %r' % (e,)], ok=False)
                total_err += 1
        # manifest reconciliation
        man_err = []
        mp = DELIV / 'manifest.json'
        man = json.loads(mp.read_text(encoding='utf-8')) if mp.exists() else {}
        res['manifest_keys'] = sorted(man)
        if 'manifest' in kinds or len(kinds) == len(SPEC):
            exp_keys = set(SPEC)
            if set(man) != exp_keys: man_err.append('manifest kinds %s != %s' % (sorted(man), sorted(exp_keys)))
            for k2, (sp2, st2) in SPEC.items():
                if k2 not in man: continue
                if set(man[k2]) != set(st2): man_err.append('manifest %s states %s != %s' % (k2, sorted(man[k2]), sorted(st2)))
                for s2 in st2:
                    if s2 not in man[k2]: continue
                    got = man[k2][s2]; fps, loop = FPS[s2]
                    want = dict(frame_w=sp2['frame'], frame_h=sp2['frame'], cols=8, rows=1, frames=8, fps=fps, loop=loop,
                                foot_baseline=sp2['baseline'], world_size=sp2['world'])
                    if got != want: man_err.append('manifest %s.%s %s != %s' % (k2, s2, got, want))
            res['manifest_errs'] = man_err
            total_err += len(man_err)
            print('manifest:', 'PASS (40/40 entries exact)' if not man_err else man_err[:6])
    res['total_errs'] = total_err
    res['ok'] = total_err == 0
    OUT.parent.mkdir(parents=True, exist_ok=True)
    if len(kinds) == len(SPEC):
        OUT.write_text(json.dumps(res, ensure_ascii=False, indent=1), encoding='utf-8')
    print('TOTAL', 'PASS' if res['ok'] else 'FAIL', 'errs', total_err)
    sys.exit(0 if res['ok'] else 1)


if __name__ == '__main__':
    main()