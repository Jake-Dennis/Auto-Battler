# portal.gd - Glowing portal that appears after clearing a floor
extends Node2D
class_name Portal

var radius: float = 32.0
var pulse: float = 0.0
var active: bool = true

func _process(delta):
	if not active:
		return
	pulse += delta * 3.0
	queue_redraw()

func _draw():
	if not active:
		return
	var glow = radius + sin(pulse) * 6.0
	# Outer glow ring
	draw_circle(Vector2.ZERO, glow, Color(0.3, 0.1, 0.7, 0.3))
	# Main body
	draw_circle(Vector2.ZERO, radius, Color(0.5, 0.15, 0.85))
	# Mid layer
	draw_circle(Vector2.ZERO, radius * 0.7, Color(0.7, 0.3, 1.0))
	# Bright core
	draw_circle(Vector2.ZERO, radius * 0.35, Color(1.0, 0.8, 1.0))
	# Swirl rays
	var rays = 8
	for i in range(rays):
		var angle = (i * TAU / rays) + pulse * 0.7
		var inner = radius * 0.2
		var outer = radius * 0.9
		var a = Vector2(cos(angle) * inner, sin(angle) * inner)
		var b = Vector2(cos(angle + 0.5) * outer, sin(angle + 0.5) * outer)
		var c = Vector2(cos(angle - 0.5) * outer, sin(angle - 0.5) * outer)
		draw_colored_polygon([a, b, c], Color(0.9, 0.5, 1.0, 0.5))
