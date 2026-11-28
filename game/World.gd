extends Node2D

const CHUNK_DIR := "res://chunks/"
const BUILDING_MIN_ZOOM := 0.3
const MAX_LOADS_PER_FRAME := 4

var chunk_size := 1000.0
var available := {}      # Vector2i -> true
var chunks := {}         # Vector2i -> Node2D (holds Base + Buildings layers)
var buildings_on := true

@onready var cam: Camera2D = $Camera2D

func _ready():
	var idx = JSON.parse_string(FileAccess.get_file_as_string(CHUNK_DIR + "index.json"))
	chunk_size = idx["chunk_size"]
	for c in idx["chunks"]:
		available[Vector2i(c[0], c[1])] = true

func _process(_d):
	var view: Rect2 = get_canvas_transform().affine_inverse() * get_viewport_rect()
	var x0 := floori(view.position.x / chunk_size) - 1
	var x1 := floori(view.end.x / chunk_size) + 1
	var y0 := floori(view.position.y / chunk_size) - 1
	var y1 := floori(view.end.y / chunk_size) + 1

	# load missing chunks (a few per frame so panning doesn't stutter)
	var loads := 0
	for cx in range(x0, x1 + 1):
		for cy in range(y0, y1 + 1):
			var key := Vector2i(cx, cy)
			if available.has(key) and not chunks.has(key) and loads < MAX_LOADS_PER_FRAME:
				chunks[key] = _make_chunk(key)
				loads += 1

	# free chunks well outside the view
	for key in chunks.keys():
		if key.x < x0 - 1 or key.x > x1 + 1 or key.y < y0 - 1 or key.y > y1 + 1:
			chunks[key].queue_free()
			chunks.erase(key)

	# hide buildings when zoomed out
	var show_b := cam.zoom.x >= BUILDING_MIN_ZOOM
	if show_b != buildings_on:
		buildings_on = show_b
		for c in chunks.values():
			c.get_child(1).visible = buildings_on

func _make_chunk(key: Vector2i) -> Node2D:
	var base_recs := []
	var bld_recs := []
	var f := FileAccess.open(CHUNK_DIR + "%d_%d.bin" % [key.x, key.y], FileAccess.READ)
	while f.get_position() < f.get_length():
		var layer := f.get_8()
		var kind := f.get_8()
		var n := f.get_32()
		var pts := PackedVector2Array()
		pts.resize(n)
		for i in n:
			pts[i] = Vector2(f.get_float(), f.get_float())
		var rec := {"layer": layer, "kind": kind, "pts": pts, "poly": false}

		if layer != 0:
			var closed := n >= 4 and pts[0] == pts[n - 1]
			if closed:
				pts.remove_at(n - 1)   # triangulation dislikes the duplicate end point
				if Geometry2D.triangulate_polygon(pts).is_empty():
					continue           # bad polygon, drop it
				rec.poly = true
			elif layer != 2:
				continue               # open buildings/parks make no sense; open water = river line
		(bld_recs if layer == 1 else base_recs).append(rec)

	var chunk := Node2D.new()
	var base := ChunkLayer.new()
	base.recs = base_recs
	var bld := ChunkLayer.new()
	bld.recs = bld_recs
	bld.visible = buildings_on
	chunk.add_child(base)   # child 0
	chunk.add_child(bld)    # child 1
	add_child(chunk)
	return chunk
