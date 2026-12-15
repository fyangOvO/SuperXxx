extends SceneTree
## 數值表驗算：抽各品級裝備看命名與詞條，並驗算傷害三池公式。
## 改 Equipment 的資料表後跑一次，確認沒有壞掉。

func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261215
	for grade in 5:
		var item := Equipment.roll("weapon", grade, rng)
		print("%s | %s | 詞條 %d | 傷害 %s | %s" % [
			item["grade_name"], item["name"], item["affixes"].size(),
			str(item.get("damage", 0.0)), item["mythic"],
		])
	for slot_name in ["head", "body", "neck", "hand", "leg", "shin", "foot", "cape"]:
		var item := Equipment.roll(slot_name, 4, rng)
		print("%s → %s" % [slot_name, item["name"]])
	print("傷害驗算 = %s" % str(Equipment.damage(26.0, 1.2, 0.3, 1.8, 1.5)))
	quit()
