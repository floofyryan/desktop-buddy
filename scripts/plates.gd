class_name Plates
## The licence plate game. About one car in PLATE_ONE_IN coming the other way
## has a plate you can make out: mostly the state you're driving through,
## often one from along the trip, and now and then one from far away. A plate
## you haven't got yet glints; click the car before it's gone to spot it, and
## it goes on the plate board in the Collection.
##
## The plates here are drawn simply, in each place's colours with its
## nickname, not copies of the real designs.

const PLATE_ONE_IN := 4
## Bonus feet for each new plate.
const FIRST_PLATE_FEET := 200
## How much bigger than the car the click box is (art px), as they go by fast.
const GRAB := 3.0

## [code, name, nickname, background, letters, band (a stripe of colour along
## the top and bottom, or "" for none)].
const PLATES := [
	["AL", "Alabama", "Heart of Dixie", "f4f2ec", "1f3d7a", "c8102e"],
	["AK", "Alaska", "The Last Frontier", "f2c72e", "1f3d7a", ""],
	["AZ", "Arizona", "Grand Canyon State", "f4e2c4", "6a2a1a", "c85a2a"],
	["AR", "Arkansas", "The Natural State", "f4f2ec", "1f3d7a", "b03030"],
	["CA", "California", "The Golden State", "f6f6f4", "1f3d7a", "c8102e"],
	["CO", "Colorado", "Centennial State", "f4f6f4", "1e5a32", "1e5a32"],
	["CT", "Connecticut", "Constitution State", "dfe8f2", "1f3d7a", "8aa8d0"],
	["DE", "Delaware", "The First State", "1f3d7a", "f2c72e", ""],
	["DC", "Washington DC", "Taxation Without Representation", "f6f6f4", "c8102e", "1f3d7a"],
	["FL", "Florida", "Sunshine State", "f6f6f4", "1e6a3a", "f08a2a"],
	["GA", "Georgia", "Peach State", "f6f2ea", "1a1a1a", "f0a070"],
	["HI", "Hawaii", "The Aloha State", "f6f6f4", "1a1a1a", "e05a8a"],
	["ID", "Idaho", "Famous Potatoes", "dfe9f2", "8a1a2a", "c8102e"],
	["IL", "Illinois", "Land of Lincoln", "f6f6f4", "8a1a2a", "1f3d7a"],
	["IN", "Indiana", "Crossroads of America", "f6f6f4", "1f3d7a", "2a6ab0"],
	["IA", "Iowa", "Hawkeye State", "f6f6f4", "1f3d7a", "6a9ad0"],
	["KS", "Kansas", "Sunflower State", "f4f2ec", "1f3d7a", "f2c72e"],
	["KY", "Kentucky", "Bluegrass State", "f6f6f4", "1f3d7a", "3a6ab8"],
	["LA", "Louisiana", "Sportsman's Paradise", "f6f6f4", "1f3d7a", "c8102e"],
	["ME", "Maine", "Vacationland", "f6f6f4", "1f3d7a", "3a7a4a"],
	["MD", "Maryland", "Old Line State", "f6f6f4", "1a1a1a", "c8102e"],
	["MA", "Massachusetts", "The Spirit of America", "f6f6f4", "c8102e", ""],
	["MI", "Michigan", "Great Lakes State", "f6f6f4", "1f3d7a", "3a7ab8"],
	["MN", "Minnesota", "10,000 Lakes", "e4eef6", "1f3d7a", "2a5aa0"],
	["MS", "Mississippi", "Magnolia State", "f6f6f4", "1f3d7a", "d8a030"],
	["MO", "Missouri", "Show-Me State", "f4f6f4", "1f3d7a", "3a8a5a"],
	["MT", "Montana", "Big Sky Country", "1f3d7a", "f6f6f4", "f2c72e"],
	["NE", "Nebraska", "Cornhusker State", "f6f6f4", "1a1a1a", "d0a050"],
	["NV", "Nevada", "Silver State", "c4ccd6", "1f3d7a", "f08a4a"],
	["NH", "New Hampshire", "Live Free or Die", "e8f0e8", "1e5a32", "1e5a32"],
	["NJ", "New Jersey", "Garden State", "f4e8b0", "1a1a1a", ""],
	["NM", "New Mexico", "Land of Enchantment", "f2c72e", "c8102e", "c8102e"],
	["NY", "New York", "Empire State", "f6f6f4", "1f3d7a", "f2a02a"],
	["NC", "North Carolina", "First in Flight", "f6f6f4", "c8102e", "1f3d7a"],
	["ND", "North Dakota", "Peace Garden State", "f6f6f4", "1f3d7a", "6a9ad0"],
	["OH", "Ohio", "Birthplace of Aviation", "f6f6f4", "1f3d7a", "c8102e"],
	["OK", "Oklahoma", "Native America", "dfe9f2", "1f3d7a", "8ab0d0"],
	["OR", "Oregon", "Beaver State", "f6f6f4", "1f3d7a", "2a6a3a"],
	["PA", "Pennsylvania", "Keystone State", "f6f6f4", "1f3d7a", "f2c72e"],
	["RI", "Rhode Island", "Ocean State", "f6f6f4", "1f3d7a", "6ab0d8"],
	["SC", "South Carolina", "Palmetto State", "f6f6f4", "1f3d7a", "f08a4a"],
	["SD", "South Dakota", "Mount Rushmore State", "f6f6f4", "1f3d7a", "5a8ac8"],
	["TN", "Tennessee", "Volunteer State", "f6f6f4", "1f3d7a", "3a7ab8"],
	["TX", "Texas", "The Lone Star State", "f6f6f4", "1a1a1a", "c8102e"],
	["UT", "Utah", "Life Elevated", "f6f6f4", "1f3d7a", "c85a2a"],
	["VT", "Vermont", "Green Mountain State", "2e6a3a", "f6f6f4", ""],
	["VA", "Virginia", "Old Dominion", "f6f6f4", "1f3d7a", "1f3d7a"],
	["WA", "Washington", "Evergreen State", "f6f6f4", "1f3d7a", "6a8ab0"],
	["WV", "West Virginia", "Mountain State", "f6f6f4", "1f3d7a", "f2c72e"],
	["WI", "Wisconsin", "America's Dairyland", "f6f6f4", "1a1a1a", "3a6ab8"],
	["WY", "Wyoming", "Equality State", "f6f6f4", "8a1a2a", "3a6ab8"],
	["BC", "British Columbia", "Beautiful British Columbia", "f6f6f4", "1f3d7a", "3a7ab8"],
	["AB", "Alberta", "Wild Rose Country", "f6f6f4", "c8102e", ""],
	["YT", "Yukon", "The Klondike", "f6f6f4", "1a1a1a", "f2c72e"],
	["BY", "Bavaria", "Free State of Bavaria", "f6f6f4", "1f3d7a", "6aa8e0"],
	["BW", "Baden-Württemberg", "We Can Do Anything But High German", "f6f6f4", "1a1a1a", "f2c72e"],
]

## Plates from these places are rare, except on the trips that go there.
const FAR := {AK = 8, HI = 12, YT = 5}


static func find(code: String) -> Dictionary:
	for plate in PLATES:
		if plate[0] == code:
			return {code = plate[0], name = plate[1], nickname = plate[2], back = Color(plate[3]),
					ink = Color(plate[4]), band = Color(plate[5]) if plate[5] != "" else Color(0, 0, 0, 0)}
	return {}


static func codes() -> Array:
	return PLATES.map(func(plate): return plate[0])


## Whether the car with this traffic roll has a plate you can make out.
static func has_plate(roll: int) -> bool:
	return (roll / 31) % PLATE_ONE_IN == 0


## The plate on the car with this traffic roll, while driving through `here`
## (a state code) on a trip through `trip_states`: about half the time
## the state you're in, a third of the time one along the trip, otherwise any.
static func for_car(roll: int, here: String, trip_states: Array) -> String:
	var pick := (roll / 131) % 100
	var known := codes()
	if pick < 48 and here in known:
		return here
	var along := trip_states.filter(func(code): return code in known)
	if pick < 82 and not along.is_empty():
		return along[(roll / 1301) % along.size()]
	var code: String = known[(roll / 1709) % known.size()]
	# Alaska and Hawaii plates (and the Yukon's) are rare a long way off:
	# most of the time it's a car from where you are after all.
	if FAR.has(code) and code not in trip_states and (roll / 7919) % FAR[code] != 0:
		return here if here in known else "TX"
	return code


## Draws a plate with its top-left at `at`, `size` big: its colour, a band
## along the top and bottom, the place's name above and its nickname below.
## `letters` is the plate number shown in the middle.
static func draw_plate(canvas: CanvasItem, code: String, at: Vector2, size: Vector2, letters := "", shade := 1.0) -> void:
	var plate := find(code)
	if plate.is_empty():
		return
	var tint := func(c: Color) -> Color: return Color(c.r * shade, c.g * shade, c.b * shade, c.a)
	var rect := Rect2(at, size)
	canvas.draw_rect(Rect2(at + Vector2(1.5, 2), size), Color(0, 0, 0, 0.3))
	canvas.draw_rect(rect, tint.call(plate.back))
	if plate.band.a > 0.0:
		canvas.draw_rect(Rect2(at, Vector2(size.x, size.y * 0.1)), tint.call(plate.band))
		canvas.draw_rect(Rect2(at + Vector2(0, size.y * 0.9), Vector2(size.x, size.y * 0.1)), tint.call(plate.band))
	canvas.draw_rect(rect.grow(-1.0), Color(tint.call(plate.ink), 0.6), false, 1.0)
	# Bolt holes.
	for x in [size.x * 0.22, size.x * 0.78]:
		canvas.draw_circle(at + Vector2(x, size.y * 0.2), maxf(0.8, size.y * 0.035), Color(0, 0, 0, 0.35))
	var font: Font = UiTheme.FONT_BOLD
	_centred(canvas, font, plate.name.to_upper(), at + Vector2(size.x / 2.0, size.y * 0.27), size.x * 0.8,
			int(size.y * 0.16), tint.call(plate.ink))
	if letters != "":
		_centred(canvas, font, letters, at + Vector2(size.x / 2.0, size.y * 0.62), size.x * 0.86, int(size.y * 0.36),
				tint.call(plate.ink))
	_centred(canvas, UiTheme.FONT, plate.nickname, at + Vector2(size.x / 2.0, size.y * 0.84),
			size.x * 0.86, int(size.y * 0.13), tint.call(plate.ink))


## The made-up number on a plate: three letters and three digits, the same
## for a place every time.
static func number(code: String) -> String:
	var seed := absi(hash(code + " plate"))
	var letters := ""
	for i in 3:
		letters += char(65 + (seed / int(pow(26, i))) % 26)
	return "%s %03d" % [letters, (seed / 17576) % 1000]


static func _centred(canvas: CanvasItem, font: Font, text: String, centre: Vector2, room: float, size: int, ink: Color) -> void:
	size = maxi(5, size)
	while size > 5 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	canvas.draw_string(font, centre + Vector2(-width / 2.0, font.get_ascent(size) * 0.36), text,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, ink)
