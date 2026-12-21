class_name Art
extends RefCounted
## 免費佔位素材：Kenney「Tiny Battle」（CC0，可商用不需署名）。
## 之後統一換成正式 HD-2D 美術時，只要換掉 assets/sprites 下的同名檔案。

const GRASS: Texture2D = preload("res://assets/sprites/terrain_grass.png")
const TOWER: Texture2D = preload("res://assets/sprites/tower_arrow.png")
const HERO: Texture2D = preload("res://assets/sprites/hero.png")
const HERO_WALK: Texture2D = preload("res://assets/sprites/hero_walk_S.png")
const GRUNT: Texture2D = preload("res://assets/sprites/enemy_grunt.png")
const SAPPER: Texture2D = preload("res://assets/sprites/enemy_sapper.png")
const ELITE: Texture2D = preload("res://assets/sprites/enemy_elite.png")
## 正式素材：森林狼 8 幀橫向精靈表（pixellab v3，768×768/幀，hframes=8）
const WOLF_IDLE: Texture2D = preload("res://assets/sprites/wolf_idle.png")
const WOLF_WALK: Texture2D = preload("res://assets/sprites/wolf_walk.png")
