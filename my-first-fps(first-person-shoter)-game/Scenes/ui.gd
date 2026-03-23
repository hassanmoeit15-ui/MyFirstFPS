extends CanvasLayer

@onready var flash_rect = find_child("ColorRect")
@onready var heart_container = find_child("HBoxContainer")

func _ready():
	if flash_rect:
		flash_rect.modulate.a = 0
		# This is the "Magic Fix" for the mouse rotation blocking
		flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	if heart_container:
		heart_container.mouse_filter = Control.MOUSE_FILTER_IGNORE

func update_hearts(health_value: int):
	if heart_container:
		var hearts = heart_container.get_children()
		for i in range(hearts.size()):
			hearts[i].visible = i < health_value

func play_damage_flash():
	if flash_rect:
		var tween = create_tween()
		flash_rect.modulate.a = 0.5
		tween.tween_property(flash_rect, "modulate:a", 0.0, 0.3)
