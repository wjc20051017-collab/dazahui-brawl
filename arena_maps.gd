extends RefCounted

enum { STREET, TECH, ANCIENT, CAMPUS, RESIDENTIAL, NEON }
enum Prop { SOLID, VEHICLE, PLANTER, CRATE, MACHINE }

const SOURCE_SIZE := Vector2(1152, 672)
const DUEL_BOUNDS := Rect2(16, 16, 780, 330)
const NAMES := ["旧城街口", "零号科技竞技场", "荒关古战场", "校园田径场", "松园住宅区", "霓虹第九街"]

# Each footprint is authored on the full team map and adapted for duel size.
const LAYOUTS := [
	[
		[Rect2(182, 88, 148, 68), Prop.SOLID], [Rect2(524, 70, 110, 54), Prop.SOLID],
		[Rect2(872, 113, 91, 42), Prop.VEHICLE], [Rect2(203, 280, 100, 37), Prop.VEHICLE],
		[Rect2(461, 199, 46, 94), Prop.SOLID], [Rect2(678, 391, 134, 35), Prop.VEHICLE],
		[Rect2(301, 509, 116, 66), Prop.SOLID], [Rect2(845, 481, 120, 58), Prop.SOLID],
		[Rect2(354, 237, 34, 31), Prop.CRATE], [Rect2(606, 438, 33, 33), Prop.CRATE],
		[Rect2(520, 533, 49, 30), Prop.MACHINE], [Rect2(786, 218, 35, 34), Prop.CRATE],
		[Rect2(910, 321, 36, 33), Prop.MACHINE], [Rect2(205, 425, 40, 33), Prop.CRATE],
	],
	[
		[Rect2(215, 157, 106, 37), Prop.SOLID], [Rect2(215, 478, 106, 37), Prop.SOLID],
		[Rect2(831, 157, 106, 37), Prop.SOLID], [Rect2(831, 478, 106, 37), Prop.SOLID],
		[Rect2(426, 257, 40, 145), Prop.SOLID], [Rect2(686, 257, 40, 145), Prop.SOLID],
		[Rect2(496, 142, 158, 34), Prop.SOLID], [Rect2(496, 496, 158, 34), Prop.SOLID],
		[Rect2(544, 318, 62, 36), Prop.MACHINE], [Rect2(349, 302, 33, 33), Prop.MACHINE],
		[Rect2(764, 332, 33, 33), Prop.MACHINE], [Rect2(523, 224, 36, 29), Prop.CRATE],
		[Rect2(590, 426, 36, 29), Prop.CRATE], [Rect2(247, 342, 40, 29), Prop.CRATE],
		[Rect2(864, 301, 40, 29), Prop.CRATE],
	],
	[
		[Rect2(189, 161, 198, 35), Prop.SOLID], [Rect2(273, 196, 38, 100), Prop.SOLID],
		[Rect2(555, 93, 47, 57), Prop.SOLID], [Rect2(688, 192, 162, 34), Prop.SOLID],
		[Rect2(814, 226, 36, 112), Prop.SOLID], [Rect2(394, 407, 165, 34), Prop.SOLID],
		[Rect2(569, 489, 42, 97), Prop.SOLID], [Rect2(751, 482, 194, 38), Prop.SOLID],
		[Rect2(375, 290, 41, 31), Prop.CRATE], [Rect2(466, 257, 37, 29), Prop.CRATE],
		[Rect2(654, 342, 39, 35), Prop.CRATE], [Rect2(888, 392, 40, 36), Prop.CRATE],
		[Rect2(211, 499, 46, 37), Prop.CRATE], [Rect2(893, 105, 36, 35), Prop.CRATE],
	],
	[
		[Rect2(180, 89, 240, 57), Prop.SOLID], [Rect2(741, 86, 224, 62), Prop.SOLID],
		[Rect2(300, 245, 94, 41), Prop.PLANTER], [Rect2(762, 386, 94, 41), Prop.PLANTER],
		[Rect2(209, 482, 112, 46), Prop.PLANTER], [Rect2(843, 153, 119, 46), Prop.PLANTER],
		[Rect2(453, 538, 120, 33), Prop.SOLID], [Rect2(622, 237, 96, 27), Prop.SOLID],
		[Rect2(485, 205, 37, 33), Prop.CRATE], [Rect2(586, 457, 35, 33), Prop.CRATE],
		[Rect2(682, 516, 38, 29), Prop.MACHINE], [Rect2(230, 350, 37, 36), Prop.CRATE],
		[Rect2(884, 261, 37, 36), Prop.CRATE], [Rect2(420, 417, 44, 29), Prop.MACHINE],
	],
	[
		[Rect2(204, 95, 142, 83), Prop.SOLID], [Rect2(424, 114, 153, 74), Prop.SOLID],
		[Rect2(775, 114, 166, 84), Prop.SOLID], [Rect2(208, 484, 154, 80), Prop.SOLID],
		[Rect2(522, 472, 146, 83), Prop.SOLID], [Rect2(792, 450, 152, 87), Prop.SOLID],
		[Rect2(442, 355, 92, 41), Prop.VEHICLE], [Rect2(664, 260, 96, 39), Prop.VEHICLE],
		[Rect2(275, 263, 74, 34), Prop.PLANTER], [Rect2(841, 334, 79, 35), Prop.PLANTER],
		[Rect2(369, 220, 31, 33), Prop.CRATE], [Rect2(362, 444, 38, 28), Prop.MACHINE],
		[Rect2(597, 211, 35, 31), Prop.CRATE], [Rect2(709, 498, 37, 32), Prop.CRATE],
	],
	[
		[Rect2(190, 90, 134, 58), Prop.SOLID], [Rect2(396, 114, 50, 126), Prop.SOLID],
		[Rect2(570, 90, 174, 54), Prop.SOLID], [Rect2(828, 134, 122, 52), Prop.SOLID],
		[Rect2(222, 453, 145, 60), Prop.SOLID], [Rect2(538, 468, 54, 118), Prop.SOLID],
		[Rect2(720, 428, 171, 50), Prop.SOLID], [Rect2(885, 516, 68, 39), Prop.VEHICLE],
		[Rect2(569, 269, 109, 36), Prop.VEHICLE], [Rect2(665, 359, 108, 37), Prop.VEHICLE],
		[Rect2(298, 303, 39, 34), Prop.MACHINE], [Rect2(445, 406, 38, 32), Prop.CRATE],
		[Rect2(749, 235, 34, 34), Prop.MACHINE], [Rect2(900, 292, 38, 35), Prop.CRATE],
		[Rect2(365, 543, 40, 36), Prop.MACHINE], [Rect2(643, 537, 37, 32), Prop.CRATE],
	],
]


static func draw_number(rng: RandomNumberGenerator, last: int) -> int:
	if last < 0:
		return rng.randi_range(0, NAMES.size() - 1)
	var choice := rng.randi_range(0, NAMES.size() - 2)
	return choice + int(choice >= last)


static func spawn(bounds: Rect2, seat: int, side_count: int) -> Vector2:
	var side_slot := seat % side_count
	var y := 0.5 if side_count == 1 else lerpf(0.143, 0.857, float(side_slot) / (side_count - 1))
	var x := 112.0 / SOURCE_SIZE.x if seat < side_count else 1.0 - 112.0 / SOURCE_SIZE.x
	return (bounds.position + bounds.size * Vector2(x, y)).round()


static func footprint(bounds: Rect2, source: Rect2) -> Rect2:
	var scale := bounds.size / SOURCE_SIZE
	return Rect2((bounds.position + source.position * scale).round(), (source.size * scale).round())
