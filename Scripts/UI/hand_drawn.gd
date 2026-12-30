class_name HandDrawn
extends RefCounted
## Draws shapes the way the sprites are drawn: bowed sides, uneven corners and a thick
## black line that wavers. The same seed always gives the same shape.

const STEP := 8.0      ## Distance between points along an edge.
const FEATHER := 1.2   ## Softens the edge of the line, like the sprites.

## A box that fits inside `rect`. Each side bows out by up to `bow` pixels.
static func box(rect: Rect2, radius: float, bow: float, wobble: float, shape_seed: int) -> PackedVector2Array:
	var random := RandomNumberGenerator.new()
	random.seed = shape_seed * 7919 + 13
	var inner := rect.grow(-bow - wobble)
	var limit := minf(inner.size.x, inner.size.y) / 2.0
	var corners := [inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]
	var points := PackedVector2Array()
	var normals := PackedVector2Array()
	var radii: Array[float] = []
	for i in 4:
		radii.append(minf(radius * random.randf_range(0.7, 1.4), limit))
	for i in 4:
		var along: Vector2 = Vector2.RIGHT.rotated(i * PI / 2.0)
		var outward := along.rotated(-PI / 2.0)
		var next := (i + 1) % 4
		var from: Vector2 = corners[i] + along * radii[i]
		var to: Vector2 = corners[next] - along * radii[next]
		var side_bow := bow * random.randf_range(0.3, 1.0)
		var peak := random.randf_range(0.7, 1.4)  # Puts the widest point off-centre.
		var steps := maxi(int(from.distance_to(to) / STEP), 1)
		for step in steps:
			var t := float(step) / steps
			points.append(from.lerp(to, t) + outward * side_bow * sin(PI * pow(t, peak)))
			normals.append(outward)
		var centre := to - outward * radii[next]
		var arc_steps := maxi(int(radii[next] * PI / 2.0 / STEP), 3)
		for step in arc_steps:
			var direction := outward.rotated(PI / 2.0 * step / arc_steps)
			points.append(centre + direction * radii[next])
			normals.append(direction)
	return _waver(points, normals, wobble, random)

static func oval(rect: Rect2, wobble: float, shape_seed: int) -> PackedVector2Array:
	var random := RandomNumberGenerator.new()
	random.seed = shape_seed * 7919 + 13
	var points := PackedVector2Array()
	var normals := PackedVector2Array()
	var half := rect.size / 2.0 - Vector2.ONE * wobble
	for step in 48:
		var direction := Vector2.from_angle(TAU * step / 48.0)
		points.append(rect.get_center() + direction * half)
		normals.append(direction)
	return _waver(points, normals, wobble, random)

static func fill(canvas: RID, points: PackedVector2Array, color: Color) -> void:
	RenderingServer.canvas_item_add_polygon(canvas, points, PackedColorArray([color]))

## Lays a texture over a shape without repeating it, stretching only if the shape is bigger.
static func fill_texture(canvas: RID, points: PackedVector2Array, texture: Texture2D, origin: Vector2, size: Vector2, tint: Color) -> void:
	var span := texture.get_size().max(size)
	var uvs := PackedVector2Array()
	for point in points:
		uvs.append(((point - origin) / span).clamp(Vector2.ZERO, Vector2.ONE))
	RenderingServer.canvas_item_add_polygon(canvas, points, PackedColorArray([tint]), uvs, texture.get_rid())

## A closed line whose thickness varies as if pressed harder in places.
static func stroke(canvas: RID, points: PackedVector2Array, width: float, color: Color, shape_seed: int) -> void:
	var count := points.size()
	var vertices := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var clear := Color(color, 0.0)
	var waves := maxi(roundi(count * STEP / 140.0), 2)
	for i in count:
		var tangent := (points[(i + 1) % count] - points[i - 1]).normalized()
		var normal := tangent.rotated(-PI / 2.0)
		var turn := TAU * i / count
		var half := width / 2.0 * (1.0 + 0.16 * sin(waves * turn + shape_seed) + 0.1 * sin((waves * 2 + 1) * turn + shape_seed * 2.3))
		for ring: Array in [[half + FEATHER, clear], [half, color], [-half, color], [-half - FEATHER, clear]]:
			vertices.append(points[i] + normal * ring[0])
			colors.append(ring[1])
		var here := i * 4
		var there := ((i + 1) % count) * 4
		for band in 3:
			indices.append_array([here + band, here + band + 1, there + band, there + band, here + band + 1, there + band + 1])
	RenderingServer.canvas_item_add_triangle_array(canvas, indices, vertices, colors)

static func _waver(points: PackedVector2Array, normals: PackedVector2Array, amount: float, random: RandomNumberGenerator) -> PackedVector2Array:
	var count := points.size()
	var slow := maxi(roundi(count * STEP / 170.0), 2)
	var quick := maxi(roundi(count * STEP / 65.0), 3)
	var slow_phase := random.randf() * TAU
	var quick_phase := random.randf() * TAU
	var result := PackedVector2Array()
	for i in count:
		var turn := TAU * i / count
		var offset := 0.7 * sin(slow * turn + slow_phase) + 0.3 * sin(quick * turn + quick_phase)
		result.append(points[i] + normals[i] * offset * amount)
	return result
