extends Camera2D

func _unhandled_input(e):
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
		position -= e.relative / zoom.x
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:   zoom *= 1.15
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom /= 1.15
		zoom = zoom.clamp(Vector2(0.1, 0.1), Vector2(8, 8))
