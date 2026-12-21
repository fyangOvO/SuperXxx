"""零 gen：客观判定 rotations 8 张图的真实朝向。
依据：脸部肤色像素的水平中心与-facing偏移；正面肤色多且居中、背面肤色少、侧面肤色偏一侧。
用于判定 v3 输出的朝向标签是否只是固定角度偏移（可用重命名修复）。
"""
from PIL import Image
import os

ROOT = "D:/超級混亂/design/reference/pixellab_test/rotations"
ORDER = ["south", "south-east", "east", "north-east",
         "north", "north-west", "west", "south-west"]


def is_skin(r, g, b):
    # 肤色/脸部高光：R明显>G>B，亮度中高
    return r > 170 and 90 < g < 210 and 70 < b < 190 and r - g > 25 and g - b >= 0


def detect(path):
    im = Image.open(path).convert("RGBA")
    px = im.load(); w, h = im.size
    xs = []
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a > 16 and is_skin(r, g, b):
                xs.append(x)
    n = len(xs)
    cx = sum(xs) / n if n else 0.0
    return n, cx


print("%-12s %8s %10s %s" % ("工具标签", "肤色像素", "脸水平中心", "判定（128为画布中心）"))
rows = []
for name in ORDER:
    p = os.path.join(ROOT, name + ".png")
    if not os.path.exists(p):
        print("%-12s MISSING" % name); continue
    n, cx = detect(p)
    # 中心相对画布中心128：明显>128=脸朝画面右(角色朝东向), <128=脸朝画面左(西向), ~128=正面或背面
    if n < 600:
        verdict = "背面(肤色极少)"
    elif cx > 140:
        verdict = "偏右(东向系)"
    elif cx < 116:
        verdict = "偏左(西向系)"
    else:
        verdict = "正面/近正面"
    rows.append((name, n, cx, verdict))
    print("%-12s %8d %10.1f %s" % (name, n, cx, verdict))

print("\n=== 偏移规律分析 ===")
# 若序列按 south→se→e→ne→n→nw→w→sw 顺序，肤色数应在正面最大、背面最小，呈平滑分布
nums = [r[1] for r in rows]
mx = max(nums); mn = min(nums)
print("肤色数 min=%d(最背) max=%d(最正) 跨度=%d" % (mn, mx, mx - mn))
# 找肤色最多的那张=真实正面
front = max(rows, key=lambda r: r[1])
back = min(rows, key=lambda r: r[1])
print("真实正面(肤色最多): %s  真实背面(肤色最少): %s" % (front[0], back[0]))
idx = {name: i for i, (name, _, _, _) in enumerate(rows)}
print("工具标south的序号=%d, 真实正面序号=%d → 若偏移固定, 标签需整体旋转 %d 格" % (
    idx["south"], idx[front[0]], (idx[front[0]] - idx["south"]) % 8))
