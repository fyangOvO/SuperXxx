# 英雄立绘｜高张力插画提示词母版

> 已确认规则：**立绘不做像素化**，走精致幻想插画，张力满满；游戏内精灵／地图／UI 仍走像素规格（见 `design/art-direction.md`）。
> 已通过的美术母版：`design/hero-key-visual/hero_promo_chatgpt.jpg`（960×1440，ChatGPT Images）
> 角色标准参考：`pixel_chars/hero_swordswoman/upload/1_character.jpg`
> 色票：夜幕深蓝灰 `#17212B`、石板蓝 `#34434B`、苔藓绿 `#52624E`、冷青 `#4D8280`、水晶冰蓝 `#A5D7D8`、旧金 `#B79A60`

---

## 1. 张力立绘母版提示词（已验证有效，复用只需换主体／场景）

上传主角参考图 `1_character.jpg`，粘贴：

```text
保留参考图角色的蓝紫色高马尾、绿色拉链外套（白色侧条纹与白色内搭）、深色长裤及红白运动鞋。
制作高品质奇幻游戏角色宣传立绘，张力满满、动势极强：
动态全身构图，身体重心大幅前倾，肩胯形成强烈自然扭转，前脚逼近镜头、后脚蹬离地面，
衣角、外套下摆与发束顺着风势大幅向外延伸，形成清晰的对角线动线；
低角度仰视透视，明确的前中后景，前景碎石与晶体、中景英雄剪影、远景高耸遗迹与夜空；
冷青色水晶反光打在衣料褶皱与侧脸，旧金色轮廓光勾出发梢、肩线与鞋沿；
水晶能量带与碎晶环绕身体形成螺旋动线，强化冲刺感；表情坚定，眼神锁定前方；
轮廓清楚，强调材质细节与光影层次，精致幻想插画风格，高完成度游戏宣发立绘。
保持角色身份与服装设计一致。避免僵直站姿、正面居中构图、呆板对称、模糊、塑胶 3D 质感、文字和水印。
```

---

## 2. 统一风格锚点（所有立绘／插画共用，确保一套画风）

```text
精致奇幻游戏插画，高张力动态构图，低角度仰视透视，夸张但合理的近大远小，
重心前倾＋肩胯扭转＋衣发顺风大幅延伸，明确前中后景与对角线动线，
冷青水晶反光＋旧金轮廓光，深蓝灰／冷青绿／苔藓绿主调，冰蓝与旧金只作焦点，
锐利清晰的轮廓与丰富材质细节，色彩统一、光影干净，电影级打光，
禁止僵直站姿、正脸居中、对称摆拍、塑胶 3D、粗糙线稿、文字与水印
```

---

## 3. 游戏封面主视觉（Midjourney，16:9 史诗构图）

上传 `hero_promo_chatgpt.jpg` 作角色与动态参考，提示词：

```text
Epic high-tension fantasy game cover illustration, wide 16:9 cinematic composition,
deep night forest with towering ancient mossy trees, broken stone ruins and a colossal
glowing cyan crystal spire rising at center-right, floating crystal shards and ice-blue
dust, dramatic low-angle perspective looking up: the heroine lunges forward from a
broken ledge in the foreground-left, leaning far forward with one hand outstretched
casting swirling cyan crystal ribbons, short sword in the other hand, blue-purple high
ponytail and green jacket tails whipping in the wind, dark trousers, red-and-white
sneakers, determined expression, cold cyan crystal bounce light and old-gold rim light,
strong diagonal motion lines, clear foreground / midground / background,
deep blue-gray #17212B, slate #34434B, moss green #52624E, cyan #4D8280,
ice blue #A5D7D8, old gold #B79A60, sharp silhouette, rich material detail,
high-finish game key art, no text, no watermark, no stiff centered pose --ar 16:9 --style raw
```
> 注意：保持 **森林** 为主体，遗迹高塔只做远景，不要让建筑喧宾夺主；左侧留出约 30% 暗部给主菜单按钮与像素标题。

---

## 4. 英雄档案 / 剧情对话立绘（ChatGPT Images，2:3 半身／全身）

```text
保留参考图角色的蓝紫色高马尾、绿色拉链外套（白色侧条纹与白色内搭）、深色长裤及红白鞋。
制作高张力奇幻游戏角色立绘，半身至膝上构图，身体侧转并向前倾，肩线倾斜，
头微回望镜头、目光坚定，发束与衣角被风扬起，手向前伸出带出冷青水晶光带；
右后方发光水晶提供冷青轮廓光，左上方旧金轮廓光勾出发梢与肩线；
背景为暗色夜森林与浮尘，低对比不抢主体；精致幻想插画风格，
轮廓清楚、材质细节丰富、光影层次分明，避免僵直正面站姿、模糊、塑胶 3D、文字和水印，竖版 2:3
```
> 建议同一套服装与光照出 3 个表情／动作（坚定、警觉、受伤），供 `story_dialogue.gd` 与英雄／装备页使用。

---

## 5. 章节过场与 Boss 登场插画（16:9 演出画面）

```text
高张力奇幻游戏过场插画，宽屏 16:9，低角度仰视，暗色夜森林深处，
巨型发光水晶核心被暗紫与旧金符文侵蚀并迸裂，碎晶向镜头飞溅；
前景是破碎石阶与一名前倾冲刺的英雄剪影（蓝紫高马尾、绿色外套、红白鞋），
中景是压迫感极强的巨型森林 Boss 张开甲壳与尖刺，冷青水晶光从背后透出强烈逆光，
旧金轮廓光勾出首领边缘，明显的前中后景与放射状动线，
深蓝灰 #17212B、石板蓝 #34434B、苔藓绿 #52624E 为主，
冷青 #4D8280 与冰蓝 #A5D7D8 作焦点、旧金 #B79A60 少量点缀，
精致幻想插画，锐利轮廓与材质细节，无文字水印
```
> 对应 `ui_cinematic.play_boss_intro()` 与章节标题卡；与封面共用同一套插画光影，不与像素战斗画面硬拼。

---

## 6. ComfyUI 批量立绘工作流（守军／森林小怪／Boss／其他英雄）

- **身份锁定**：IP-Adapter /reference-only 上传 `1_character.jpg` 或已通过的母版；角色身份靠参考图，不靠文字复述。
- **张力控制**：ControlNet **OpenPose（DwPose）** 锁「前倾＋肩胯扭转＋四肢大开大合」姿势，**Depth** 锁低角度仰视与近大远小，**Lineart** 锁轮廓密度；每个角色都套同一组「冲势」姿势模板，避免站桩。
- **风格一致**：统一使用第 2 节的风格锚点＋同一色票 LoRA／提示词，同一采样器与 seed 组；批次间只换主体描述与参考图。
- **后处理**：只做裁切与尺寸归一化（如 960×1440 / 1600×900），**不做像素化、不做降采样**；导出前核对服装部件、惯用手、光向与轮廓张力。
- **分工边界**：批量立绘用于封面、剧情、档案、过场；游戏内 128×128 分件与 8 向走路仍由固定骨架 `HeroRig` 单独制作。

---

## 7. 落地与授权提醒

1. 已接入：`assets/ui/cover_key_visual.jpg`（16:9 全屏封面主视觉）、`assets/ui/hero_portrait_story.jpg`（2:3 剧情半身立绘与英雄档案缩略）、`assets/ui/boss_intro_visual.jpg`（16:9 Boss 登场过场）、`assets/ui/hero_promo.jpg`（章节开场／通关演出）；全部为独立插画层，游戏内精灵、地图、UI 仍为像素，两层并存不互相降采样。
2. ChatGPT Images / Midjourney 生成图的商用权利与风格条款需按当时服务条款逐项核对；`design/art-asset-register.md` 已登记本张来源、工具、提示词与「授权待核对」状态，核对通过前不进入正式商用发布包。
3. 后续可替换：探索封面 16:9 森林版、对话半身三表情、Boss 登场插画，替换时保持 `assets/ui/` 路径与控件尺寸即可，不必改代码。
