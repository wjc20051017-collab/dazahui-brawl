extends RefCounted

const DURATION := 0.23
const SAMPLE_RATE := 22050


static func contact(surface: CanvasItem, at: Vector2, heading: Vector2,
		tint: Color, strength: float, left: float, ranged: bool) -> void:
	var fade := clampf(left / DURATION, 0.0, 1.0)
	var progress := 1.0 - fade
	var radius := lerpf(7.0, 17.0 + 12.0 * strength, progress)
	var side := heading.orthogonal()
	if ranged:
		surface.draw_arc(at, radius, 0.0, TAU, 24, Color(tint, fade * 0.72), 2.0)
	else:
		var arc_angle := heading.angle() - 0.84
		surface.draw_arc(at - heading * 5.0, radius, arc_angle, arc_angle + 1.68, 20, Color(tint, fade * 0.88), 2.0 + strength)
		surface.draw_line(at - side * 7.0, at + side * 7.0, Color(tint.lightened(0.45), fade * 0.7), 1.0)
	for index in range(4 + roundi(strength * 5.0)):
		var ray := heading.rotated(float(index) * 2.39996)
		var point := (at + ray * (4.0 + progress * (12.0 + float(index % 3) * 5.0))).round()
		surface.draw_line(point, (point + ray * (2.0 + strength * 5.0)).round(),
			Color(tint.lightened(0.25), fade * 0.87), 1.0 + strength)
	var core := (at - Vector2.ONE).round()
	surface.draw_rect(Rect2(core, Vector2(2, 2)), Color(tint.lightened(0.65), fade * fade))


static func anticipation(surface: CanvasItem, at: Vector2, heading: Vector2, tint: Color, progress: float) -> void:
	var point := at + heading * (6.0 + progress * 9.0)
	var side := heading.orthogonal() * (5.0 - progress * 3.0)
	for offset in [side, -side]:
		surface.draw_line((point + offset).round(), (point + heading * 5.0 + offset * 0.55).round(),
			Color(tint, progress * 0.55), 1.0)


static func sound(heavy: bool) -> AudioStreamWAV:
	var pcm := PackedByteArray()
	var samples := roundi(SAMPLE_RATE * (0.125 if heavy else 0.070))
	pcm.resize(samples * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7313
	var noise := 0.0
	var phase := 0.0
	for index in range(samples):
		var elapsed := float(index) / SAMPLE_RATE
		var fade := 1.0 - float(index) / samples
		var attack := minf(1.0, elapsed * 1250.0)
		phase += TAU * lerpf(61.0 if heavy else 118.0, 168.0 if heavy else 260.0, fade * fade) / SAMPLE_RATE
		noise = lerpf(noise, rng.randf_range(-1.0, 1.0), 0.52)
		var sample := (sin(phase) * 0.58 + noise * 0.38 * fade + sin(phase * 3.1) * 0.12 * fade)
		pcm.encode_s16(index * 2, roundi(sample * attack * fade * fade * 23500.0))
	var audio := AudioStreamWAV.new()
	audio.format = AudioStreamWAV.FORMAT_16_BITS
	audio.mix_rate = SAMPLE_RATE
	audio.data = pcm
	return audio
