extends SceneTree
## 一次性工具：重建 scenes/hero_rig.tscn（路線 B 2D 外殼）。
## 2D Skeleton2D / Bone2D 與部件掛點由 scripts/hero_rig.gd::_ready() 動態搭建；
## 本工具不再生成 3D Skeleton3D / BoneAttachment3D / Sprite3D（舊 3D 時代遺留），
## 只產出掛有 HeroRig 腳本的 Node2D 場景，避免誤跑覆蓋現行 2D 場景。
## 想改骨骼位置或部件錨點，直接改 HeroRig.BONES / PARTS / ANCHORS 即可，無需重跑本工具。

const OUT := "res://scenes/hero_rig.tscn"


func _init() -> void:
	var rig := Node2D.new()
	rig.name = "HeroRig"
	rig.set_script(load("res://scripts/hero_rig.gd"))

	var packed := PackedScene.new()
	print("pack -> ", error_string(packed.pack(rig)))
	print("save -> ", error_string(ResourceSaver.save(packed, OUT)))
	quit()
