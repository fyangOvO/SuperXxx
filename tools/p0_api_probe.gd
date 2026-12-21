extends Node
## P0 API 探測：打印 Godot 4.7.2 中 TileSet 的真實等角相關屬性。
## 用場景 + --quit-after 兜底退出，避免 --script 下 quit() 不生效。

func _ready() -> void:
	var ts := TileSet.new()
	print("[API] tile_shape = ", str(ts.get("tile_shape")))
	print("[API] tile_size = ", str(ts.tile_size))
	print("[API] has tile_shape = ", str("tile_shape" in ts))
	print("[API] has tile_orientation = ", str("tile_orientation" in ts))
	var layer := TileMapLayer.new()
	print("[API] layer y_sort_enabled = ", str("y_sort_enabled" in layer))
	print("[API] layer map_to_local exists = ", str(layer.has_method("map_to_local")))
