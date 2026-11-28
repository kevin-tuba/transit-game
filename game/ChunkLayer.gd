class_name ChunkLayer
extends Node2D

var recs: Array = []

# widths in world metres, tune to taste
const ROAD_W := [14.0, 12.0, 10.0, 8.0, 6.0, 5.0, 3.0]
const ROAD_COL := Color(0.35, 0.35, 0.4)
const BUILDING_COL := Color(0.72, 0.68, 0.62)
const WATER_COL := Color(0.55, 0.75, 0.95)
const PARK_COL := Color(0.7, 0.88, 0.65)

func _draw():
	for r in recs:
		var pts: PackedVector2Array = r.pts
		match r.layer:
			0:
				draw_polyline(pts, ROAD_COL, ROAD_W[r.kind])
			1:
				draw_colored_polygon(pts, BUILDING_COL)
			2:
				if r.poly: draw_colored_polygon(pts, WATER_COL)
				else: draw_polyline(pts, WATER_COL, 8.0)
			3:
				draw_colored_polygon(pts, PARK_COL)
