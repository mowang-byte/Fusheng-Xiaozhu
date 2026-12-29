extends Node2D
## Gentle, camera-independent world-space signpost; no collisions or input.
var pulse: float = 0.0
func _process(delta: float) -> void:
	if not visible:return
	pulse += delta
	queue_redraw()
func _draw() -> void:
	if not visible:return
	var lift := roundf(sin(pulse*2.4)*2.0)
	var center := Vector2(0,-21+lift)
	var p := PackedVector2Array([center+Vector2(0,-5),center+Vector2(4,0),center+Vector2(0,5),center+Vector2(-4,0)])
	draw_colored_polygon(p,Color("#ffedb6"))
	for i in range(p.size()):
		draw_line(p[i],p[(i+1)%p.size()],Color("#67452b"),1.5)
	draw_line(center+Vector2(0,7),Vector2(0,-5),Color("#ffe9ab"),1.0)
	draw_arc(Vector2.ZERO,9.0,0.0,TAU,24,Color(1.0,.91,.62,.55+sin(pulse*2.4)*.2),1.0)
