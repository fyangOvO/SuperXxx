extends Node
## 森林敵人 40 張正式表接入探針：對齊 manifest 與 spec-card §八。
## 只測素材接入與狀態機，不改戰鬥數值； wolf 與佔位回退一併回歸。

var _pass := 0
var _fail := 0

func check(ok: bool, label: String) -> void:
	if ok:
		_pass += 1
	else:
		_fail += 1
		print("[FAIL] ", label)

func _ready() -> void:
	# 40 張貼圖在庫且為 8 幀橫排
	var kinds := ["boar", "bison", "swarm", "spider", "centipede", "flower", "vine", "boss"]
	var states := {
		"boar": ["idle", "move", "attack", "hurt", "death"],
		"bison": ["idle", "move", "attack", "hurt", "death"],
		"swarm": ["idle", "move", "attack", "hurt", "death"],
		"spider": ["idle", "move", "attack", "hurt", "death"],
		"centipede": ["idle", "move", "attack", "hurt", "death"],
		"flower": ["idle", "attack", "hurt", "death"],
		"vine": ["idle", "attack", "hurt", "death"],
		"boss": ["idle", "move", "attack", "hurt", "death", "spawn", "phase2"],
	}
	var fw := {"boar": 768, "bison": 768, "swarm": 512, "spider": 512,
	           "centipede": 512, "flower": 512, "vine": 512, "boss": 1536}
	var base := {"boar": 660, "bison": 660, "swarm": 440, "spider": 440,
	             "centipede": 440, "flower": 440, "vine": 440, "boss": 1320}
	var world := {"boar": 200, "bison": 200, "swarm": 120, "spider": 120,
	              "centipede": 120, "flower": 120, "vine": 120, "boss": 550}
	var textures := 0
	for k in kinds:
		for s in states[k]:
			var path := "res://assets/sprites/%s_%s.png" % [k, s]
			var tex := load(path) as Texture2D
			check(tex != null, "load " + path)
			if tex != null:
				textures += 1
				check(tex.get_width() == int(fw[k]) * 8 and tex.get_height() == int(fw[k]),
					"size " + path)
	print("TEXTURES ", textures, "/40")

	const KIND_IDS := [Enemy.BOAR, Enemy.BISON, Enemy.SWARM, Enemy.SPIDER,
	                   Enemy.CENTIPEDE, Enemy.FLOWER, Enemy.VINE, Enemy.BOSS]
	for idx in KIND_IDS.size():
		var kid: int = KIND_IDS[idx]
		var k: String = kinds[idx]
		var e := Enemy.new()
		add_child(e)
		e.setup(kid, 1.0)
		check(e._use_sheet, k + " uses sheet")
		var sc: float = float(world[k]) / float(fw[k])
		var off: float = -(float(base[k]) - float(fw[k]) * 0.5) * sc
		check(absf(e._sprite.scale.x - sc) < 0.0001, k + " scale")
		check(absf(e._sprite.offset.y - off) < 0.001, k + " offset baseline")
		check(e._sprite.hframes == 8 and e._sprite.vframes == 1, k + " hframes=8")
		check(e._sprite.modulate == Color.WHITE, k + " unmodified colour")
		var initial := "spawn" if k == "boss" else "idle"
		check(e._sheet_state == initial, k + " initial state " + initial)
		# 走路狀態（靜扎根的 flower/vine 無 move）
		e._sheet_oneshot_left = 0.0
		e._velocity = Vector2(1.0, 0.0)
		e._animate_sheet(0.2)
		var expect_move := "idle" if k in ["flower", "vine"] else "move"
		check(e._sheet_state == expect_move, k + " walk state " + expect_move)
		# 攻擊狀態
		e._velocity = Vector2.ZERO
		e._trigger_sheet_attack()
		check(e._attack_left > 0.0, k + " attack trigger")
		e._animate_sheet(0.05)
		check(e._sheet_state == "attack", k + " attack state")
		# 受擊狀態
		e._attack_left = 0.0
		e.take_damage(1.0)
		check(e.hp > 0.0 and e._hurt_left > 0.0, k + " hurt trigger")
		e._animate_sheet(0.05)
		check(e._sheet_state == "hurt", k + " hurt state")
		# 死亡狀態（含回收計時）
		e.take_damage(99999.0)
		check(e._dying and not e.is_in_group("enemies"), k + " dying + group removed")
		e._animate_sheet(0.1)
		check(e._sheet_state == "death", k + " death state")
		if k == "boss":
			# 二階段（spawn 已播完）
			var b := Enemy.new()
			add_child(b)
			b.setup(Enemy.BOSS, 1.0)
			b._sheet_oneshot_left = 0.0
			b._animate_sheet(0.1)
			check(b._sheet_state == "idle", "boss spawn -> idle")
			b.take_damage(b.max_hp * 0.75)
			check(b._phase2 and b._sheet_state == "phase2" and b.hp > 0.0, "boss phase2 trigger")
		e.queue_free()

	# 回歸：wolf 仍走 wolf 專用動畫，未誤切表；無表 kind fallback 維持佔位
	var wolf := Enemy.new()
	add_child(wolf)
	wolf.setup(Enemy.WOLF, 1.0)
	check(not wolf._use_sheet and wolf._sprite.texture == Art.WOLF_IDLE, "wolf fallback intact")
	wolf.queue_free()
	var unknown := Enemy.new()
	add_child(unknown)
	unknown.setup(99, 1.0)
	check(not unknown._use_sheet, "unknown kind does not enter sheet mode")
	unknown.queue_free()

	print("FOREST ENEMY SHEET PROBE: %d/%d" % [_pass, _pass + _fail])
	if _fail > 0:
		print("[FAIL] total=", _fail)
