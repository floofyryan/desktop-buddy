class_name Scenery
extends RefCounted
## The road trip's roadside: a strip of road along the taskbar and props
## (trees, barns, cacti, palms...) that fit the part of the trip you're on.
##
## The road is fixed to the screen, so it stays put as the buddy drives
## along it, and it also drifts past a little with every key typed. Only the
## part behind the buddy's window is visible, fading out at the sides.
##
## It follows your clock: pink at dawn, golden in the evening and blue at
## night, when barn lofts light up, lighthouses sweep their beams and
## fireflies come out. Mornings in the redwoods, on the coast and on the Blue Ridge are foggy.
## Set DESKTOP_BUDDY_HOUR (e.g. 21.5) to see another time of day.

const PROPS := {
	"barn": preload("res://art/scenery/barn.png"),
	"barrel_cactus": preload("res://art/scenery/barrel_cactus.png"),
	"birch": preload("res://art/scenery/birch.png"),
	"cabin": preload("res://art/scenery/cabin.png"),
	"flamingo": preload("res://art/scenery/flamingo.png"),
	"mangrove": preload("res://art/scenery/mangrove.png"),
	"umbrella": preload("res://art/scenery/umbrella.png"),
	"sign_mm": preload("res://art/scenery/sign_mm.png"),
	"church": preload("res://art/scenery/church.png"),
	"bush": preload("res://art/scenery/bush.png"),
	"corn": preload("res://art/scenery/corn.png"),
	"cotton": preload("res://art/scenery/cotton.png"),
	"cypress": preload("res://art/scenery/cypress.png"),
	"fence": preload("res://art/scenery/fence.png"),
	"fern": preload("res://art/scenery/fern.png"),
	"fir": preload("res://art/scenery/fir.png"),
	"grass": preload("res://art/scenery/grass.png"),
	"hay": preload("res://art/scenery/hay.png"),
	"lighthouse": preload("res://art/scenery/lighthouse.png"),
	"maple": preload("res://art/scenery/maple.png"),
	"mesa": preload("res://art/scenery/mesa.png"),
	"palm": preload("res://art/scenery/palm.png"),
	"pole": preload("res://art/scenery/pole.png"),
	"pumpjack": preload("res://art/scenery/pumpjack.png"),
	"rock": preload("res://art/scenery/rock.png"),
	"saguaro": preload("res://art/scenery/saguaro.png"),
	"sign66": preload("res://art/scenery/sign66.png"),
	"sign101": preload("res://art/scenery/sign101.png"),
	"sign_grr": preload("res://art/scenery/sign_grr.png"),
	"sign90": preload("res://art/scenery/sign90.png"),
	"sign_brp": preload("res://art/scenery/sign_brp.png"),
	"stonewall": preload("res://art/scenery/stonewall.png"),
	"silo": preload("res://art/scenery/silo.png"),
	"tree": preload("res://art/scenery/tree.png"),
	"tumbleweed": preload("res://art/scenery/tumbleweed.png"),
	"windmill": preload("res://art/scenery/windmill.png"),
	"arch": preload("res://art/scenery/arch.png"),
	"hoodoo": preload("res://art/scenery/hoodoo.png"),
	"juniper": preload("res://art/scenery/juniper.png"),
	"sage": preload("res://art/scenery/sage.png"),
	"sign12": preload("res://art/scenery/sign12.png"),
	"shack": preload("res://art/scenery/shack.png"),
	"traps": preload("res://art/scenery/traps.png"),
	"sign_us1": preload("res://art/scenery/sign_us1.png"),
	"sign_us24": preload("res://art/scenery/sign_us24.png"),
	"stump": preload("res://art/scenery/stump.png"),
	"volcano": preload("res://art/scenery/volcano.png"),
	"waterfall": preload("res://art/scenery/waterfall.png"),
	"lavarock": preload("res://art/scenery/lavarock.png"),
	"sign_us97": preload("res://art/scenery/sign_us97.png"),
	"longhorn": preload("res://art/scenery/longhorn.png"),
	"peach_stand": preload("res://art/scenery/peach_stand.png"),
	"ocotillo": preload("res://art/scenery/ocotillo.png"),
	"yucca": preload("res://art/scenery/yucca.png"),
	"sign_us90": preload("res://art/scenery/sign_us90.png"),
	"cherry_tree": preload("res://art/scenery/cherry_tree.png"),
	"pasty_shack": preload("res://art/scenery/pasty_shack.png"),
	"sign_us2": preload("res://art/scenery/sign_us2.png"),
	"chimney": preload("res://art/scenery/chimney.png"),
	"covered_wagon": preload("res://art/scenery/covered_wagon.png"),
	"pronghorn": preload("res://art/scenery/pronghorn.png"),
	"sign_us26": preload("res://art/scenery/sign_us26.png"),
	"teton": preload("res://art/scenery/teton.png"),
	"geyser": preload("res://art/scenery/geyser.png"),
	"bison": preload("res://art/scenery/bison.png"),
	"moose": preload("res://art/scenery/moose.png"),
	"goat": preload("res://art/scenery/goat.png"),
	"sign_us89": preload("res://art/scenery/sign_us89.png"),
	"liveoak": preload("res://art/scenery/liveoak.png"),
	"seaoats": preload("res://art/scenery/seaoats.png"),
	"shrimpboat": preload("res://art/scenery/shrimpboat.png"),
	"sign_us17": preload("res://art/scenery/sign_us17.png"),
	"sign_us30": preload("res://art/scenery/sign_us30.png"),
	"lh_marker": preload("res://art/scenery/lh_marker.png"),
	"wildflowers": preload("res://art/scenery/wildflowers.png"),
	"sign_akhwy": preload("res://art/scenery/sign_akhwy.png"),
	"spruce": preload("res://art/scenery/spruce.png"),
	"sign_hi360": preload("res://art/scenery/sign_hi360.png"),
	"sign_ab93": preload("res://art/scenery/sign_ab93.png"),
	"sign_us395": preload("res://art/scenery/sign_us395.png"),
	"joshua": preload("res://art/scenery/joshua.png"),
	"tufa": preload("res://art/scenery/tufa.png"),
	"halfdome": preload("res://art/scenery/halfdome.png"),
	"sign_romantic": preload("res://art/scenery/sign_romantic.png"),
	"halftimber": preload("res://art/scenery/halftimber.png"),
	"vineyard": preload("res://art/scenery/vineyard.png"),
	"onion": preload("res://art/scenery/onion.png"),
	"maypole": preload("res://art/scenery/maypole.png"),
	"castle": preload("res://art/scenery/castle.png"),
	"cow": preload("res://art/scenery/cow.png"),
	"towerwall": preload("res://art/scenery/towerwall.png"),
	"alps": preload("res://art/scenery/alps.png"),
}

## The numbers on the road signs, written on in the game's font so they're
## easy to read: sign -> [number, its centre (in the sign's image pixels),
## font size (screen pixels), colour].
const SIGN_NUMBERS := {
	"sign66": ["66", Vector2(8, 8.6), 13, Color("1a1228")],
	"sign101": ["101", Vector2(9, 6.6), 12, Color("1a1228")],
	"sign90": ["90", Vector2(9, 8), 13, Color.WHITE],
	"sign12": ["12", Vector2(8, 8.8), 13, Color("1a1228")],
	"sign_us1": ["1", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_us24": ["24", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_us97": ["97", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_us90": ["90", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_us2": ["2", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_us26": ["26", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_us89": ["89", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_us17": ["17", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_us30": ["30", Vector2(9, 6.6), 13, Color("1a1228")],
	"sign_akhwy": ["ALCAN", Vector2(12, 6.2), 11, Color("f4e6c4")],
	"sign_hi360": ["360", Vector2(9, 7.6), 11, Color("1a1228")],
	"sign_ab93": ["93", Vector2(9, 7.6), 11, Color("1a1228")],
	"sign_us395": ["395", Vector2(9, 6.6), 10, Color("1a1228")],
	"sign_romantic": ["RS", Vector2(11, 7.3), 10, Color("fff8e8")],
}

## Which props grow where, with how often each turns up. "sign" is the road
## sign of the trip you're on (`sign` in Route.TRIPS).
const REGIONS := {
	"plains": {tree = 4, fence = 3, corn = 3, hay = 2, barn = 1, silo = 1, pole = 2, sign = 1},
	"prairie": {windmill = 2, grass = 4, pumpjack = 1, fence = 2, hay = 1, pole = 2, sign = 1},
	"desert": {saguaro = 3, barrel_cactus = 3, rock = 3, mesa = 1, tumbleweed = 2, pole = 1, sign = 1},
	"coast": {palm = 4, bush = 3, pole = 1, sign = 1},
	# The Pacific Coast Highway: palms and lighthouses, then fir forest up north.
	"pacific": {palm = 3, bush = 3, rock = 2, lighthouse = 1, pole = 1, sign = 1},
	"forest": {fir = 6, fern = 3, rock = 1, lighthouse = 1, pole = 1, sign = 1},
	# The Great River Road: pines and birches up north, cypress and cotton in the delta.
	"northwoods": {fir = 4, birch = 4, fern = 2, rock = 1, pole = 1, sign = 1},
	"delta": {cypress = 4, cotton = 3, bush = 2, tree = 1, pole = 1, sign = 1},
	# I-90: maples and white churches in New England, the Badlands, the Rockies.
	"newengland": {maple = 5, tree = 2, stonewall = 3, church = 1, barn = 1, pole = 1, sign = 1, covered_bridge = 1,
			cider_stand = 1},
	"badlands": {rock = 3, mesa = 3, grass = 4, fence = 1, pole = 1, sign = 1},
	"rockies": {fir = 6, rock = 3, grass = 2, birch = 1, pole = 1, sign = 1},
	# The Blue Ridge: hardwoods and log cabins on the ridges; then the Trace's
	# quiet woods and fields, with cypress swamps down in Mississippi.
	"blueridge": {maple = 4, tree = 2, fir = 2, birch = 1, stonewall = 2, cabin = 1, rock = 1, sign = 1},
	"trace": {tree = 4, cypress = 2, fence = 2, grass = 2, barn = 1, cabin = 1, sign = 1},
	# The Gulf Coast: palms, live oaks and beach umbrellas; sawgrass, cypress and
	# flamingos in the Everglades; palms and mangroves out on the Keys.
	"gulf": {palm = 4, tree = 2, umbrella = 2, bush = 2, lighthouse = 1, pole = 1, sign = 1},
	"everglades": {grass = 4, cypress = 3, mangrove = 2, flamingo = 2, sign = 1},
	# Canyon country: red rock, arches and hoodoos among junipers and sagebrush;
	# pines along the Grand Canyon's rim.
	"redrock": {juniper = 3, sage = 3, rock = 3, mesa = 2, hoodoo = 2, arch = 1, pole = 1, sign = 1},
	"canyon": {fir = 4, juniper = 3, sage = 2, rock = 2, sign = 1},
	# The New England coast: spruce and birch on rocky shores, lighthouses,
	# grey-shingled lobster shacks and traps stacked on the docks.
	"seacoast": {fir = 3, birch = 2, rock = 3, lighthouse = 1, shack = 1, traps = 2, stonewall = 1, pole = 1, sign = 1,
			cider_stand = 1},
	"keys": {palm = 4, mangrove = 3, umbrella = 1, flamingo = 1, bush = 1, sign = 2},
	# Colorado: ponderosa and grassland along the Front Range, aspen groves and
	# elk in the mountain valleys, bare tundra and snow fences above the trees,
	# and the dunes piled against the Sangre de Cristos.
	"frontrange": {ponderosa = 3, grass = 4, rabbitbrush = 2, fence = 2, rock = 1, pole = 1, sign = 1},
	"aspens": {fir = 4, aspen = 4, ponderosa = 2, rock = 2, elk = 1, cabin = 1, pole = 1, sign = 1},
	"alpine": {rock = 4, grass = 3, snowfence = 2, fir = 1, elk = 1, sign = 1},
	"sanddunes": {dune = 3, rabbitbrush = 3, grass = 2, sage = 2, fence = 1, pole = 1, sign = 1},
	# The Cascades: deep fir forest with ferns and mossy old stumps, a snowy
	# volcano showing through now and then; waterfalls down the cliffs of the
	# Columbia River Gorge; wildflower meadows high on the volcanoes; and
	# juniper, sage and black lava rock out in the high desert.
	"cascades": {fir = 6, fern = 3, stump = 2, volcano = 1, rock = 1, pole = 1, sign = 1},
	"gorge": {fir = 4, waterfall = 2, fern = 2, rock = 2, stump = 1, pole = 1, sign = 1},
	"meadows": {fir = 2, wildflowers = 3, rock = 3, volcano = 2, sign = 1},
	"highdesert": {juniper = 3, sage = 4, lavarock = 2, ponderosa = 2, fence = 1, volcano = 1, pole = 1, sign = 1},
	# Texas: live oaks, cedar and pale limestone in the Hill Country, with
	# longhorns behind the fence and peach stands by the road; the Trans-Pecos
	# grassland with its windmills and yuccas under a big sky; and the
	# Chihuahuan Desert of Big Bend, all ocotillo, yucca and cactus.
	"hillcountry": {tree = 4, juniper = 3, rock = 2, fence = 2, longhorn = 1, windmill = 1, peach_stand = 1, pole = 1, sign = 1},
	"transpecos": {grass = 4, yucca = 2, windmill = 1, fence = 2, mesa = 2, longhorn = 1, pole = 2, sign = 1},
	"chihuahuan": {ocotillo = 3, yucca = 3, barrel_cactus = 2, rock = 3, mesa = 2, tumbleweed = 1, pole = 1, sign = 1},
	# The Great Lakes: Lake Michigan's shore, with cherry orchards, birches,
	# beach grass on the dunes and lighthouses; and the rocky shore of Lake
	# Superior, all pines and birches, waterfalls, lighthouses and the odd
	# pasty shop (the north woods inland are the "northwoods" above).
	"lakeshore": {cherry_tree = 4, birch = 2, tree = 2, grass = 2, dune = 1, lighthouse = 1, fence = 1, pole = 1, sign = 1},
	"superior": {fir = 4, birch = 3, rock = 3, waterfall = 1, lighthouse = 1, pasty_shack = 1, cabin = 1, pole = 1, sign = 1},
	# The Pioneer Trail: the Platte River valley, grass and cottonwoods with
	# bluffs and Chimney Rock off across the plain and an old wagon by the
	# road; Wyoming's sagebrush, with pronghorn; and the Snake River plain,
	# sage and black lava rock and irrigated fields.
	"trail": {grass = 4, tree = 2, chimney = 1, mesa = 1, covered_wagon = 1, fence = 1, pole = 1, sign = 1},
	"sagebrush": {sage = 4, rabbitbrush = 2, grass = 2, rock = 2, mesa = 1, pronghorn = 1, snowfence = 1, pole = 1, sign = 1},
	"snakeriver": {sage = 3, grass = 2, lavarock = 2, rock = 1, hay = 1, covered_wagon = 1, pole = 1, sign = 1},
	# Big Sky Country: sage flats and aspens under the jagged Tetons, with
	# moose in the willows; Yellowstone's lodgepole pines, steaming geysers
	# and bison; Montana's wide ranch valleys; and Glacier's firs, waterfalls
	# and mountain goats.
	"tetons": {sage = 3, aspen = 2, fir = 2, grass = 2, teton = 1, moose = 1, fence = 1, sign = 1},
	"geysers": {fir = 5, geyser = 2, bison = 2, grass = 2, rock = 1, sign = 1},
	"bigsky": {grass = 4, hay = 2, fence = 2, barn = 1, bison = 1, ponderosa = 1, pole = 2, sign = 1},
	"glacier": {fir = 5, rock = 3, waterfall = 1, goat = 1, birch = 1, sign = 1},
	# The Atlantic coast: dunes and sea oats, lighthouses and kites on the
	# Outer Banks; live oaks hung with moss, palmettos and shrimp boats in the
	# Lowcountry.
	"outerbanks": {seaoats = 4, dune = 2, grass = 2, lighthouse = 1, shack = 1, pole = 1, sign = 1},
	"lowcountry": {liveoak = 3, palm = 2, grass = 2, shrimpboat = 1, cypress = 1, church = 1, pole = 1, sign = 1},
	# The Lincoln Highway through Pennsylvania: farms and stone barns, covered
	# bridges in the Alleghenies, and the old road's red, white and blue posts.
	"keystone": {maple = 3, tree = 2, barn = 2, silo = 1, stonewall = 2, covered_bridge = 1, lh_marker = 1, pole = 1, sign = 1},
	# Up the Alaska Highway: farms and aspen in the Peace River country; then
	# black spruce for a thousand miles, with fireweed in the clearings and
	# moose, bears and caribou by the road; bare peaks and sheep in the
	# Northern Rockies; log caches and the Sign Post Forest in the Yukon;
	# glaciers over Kluane; and the pipeline across interior Alaska.
	"peace": {aspen = 3, hay = 2, fence = 2, grass = 2, barn = 1, silo = 1, spruce = 1, pole = 1, sign = 1},
	"boreal": {spruce = 6, birch = 2, aspen = 1, fireweed = 2, moose = 1, grizzly = 1, cabin = 1, pole = 1, sign = 1},
	"northrockies": {spruce = 4, rock = 2, teton = 1, sheep = 1, caribou = 1, fireweed = 1, sign = 1},
	"yukon": {spruce = 5, aspen = 2, fireweed = 2, cache = 1, cabin = 1, signposts = 1, caribou = 1, pole = 1, sign = 1},
	"kluane": {spruce = 4, icefield = 2, sheep = 1, grizzly = 1, fireweed = 1, grass = 1, sign = 1},
	"interior": {spruce = 5, birch = 2, pipeline = 1, cache = 1, cabin = 1, bison = 1, moose = 1, fireweed = 1, pole = 1,
			sign = 1},
	# The Road to Hana: palms and surf shacks along Maui's north shore; then
	# the rainforest, rainbow eucalyptus and bamboo, waterfalls round every
	# bend, taro patches, banana bread stands and one-lane bridges; and the
	# black lava coast down past Hana.
	"northshore": {palm = 4, bush = 2, banana = 2, fruit_stand = 1, lavarock = 1, pole = 1, sign = 1},
	"rainforest": {eucalyptus = 2, bamboo = 2, banana = 2, fern = 3, waterfall = 2, taro = 1, fruit_stand = 1, onelane = 1,
			sign = 1},
	"hanacoast": {palm = 3, lavarock = 2, banana = 2, fern = 1, waterfall = 1, fruit_stand = 1, onelane = 1, sign = 1},
	# The Icefields Parkway: elk grazing the Bow Valley outside Banff; then
	# spruce and fir under the peaks, bighorn sheep on the verges, glaciers
	# hanging over the road by the Columbia Icefield and mountain goats on
	# the cliffs; and waterfalls down the Athabasca to Jasper.
	"bowvalley": {spruce = 4, fir = 2, elk = 2, grass = 2, rock = 1, cabin = 1, pole = 1, sign = 1},
	"icefields": {spruce = 3, fir = 2, icefield = 2, rock = 2, sheep = 1, goat = 1, grizzly = 1, sign = 1},
	"athabasca": {spruce = 4, fir = 2, waterfall = 1, rock = 1, elk = 1, goat = 1, fireweed = 1, sign = 1},
	# Death Valley to Yosemite: salt flats, dunes and bare rock below sea
	# level; then sagebrush and Joshua trees up the Owens Valley under the
	# Sierra wall, tufa towers at Mono Lake; and over Tioga Pass into the
	# pines, the granite domes and Half Dome.
	"deathvalley": {rock = 4, dune = 2, sage = 2, mesa = 1, tumbleweed = 1, pole = 1, sign = 1},
	"eastsierra": {sage = 4, joshua = 2, rabbitbrush = 2, rock = 2, teton = 1, tufa = 1, fence = 1, pole = 1, sign = 1},
	"highsierra": {fir = 4, ponderosa = 3, rock = 3, wildflowers = 1, halfdome = 1, waterfall = 1, sign = 1},
	# The Romantic Road: vineyards and half-timbered villages up the Tauber
	# valley; walled towns, woods and hayfields in Franconia; wheat and castles
	# round the Ries crater; onion-domed churches and maypoles down the Lech;
	# then cows in the meadows of the Pfaffenwinkel and the Allgäu, the Alps
	# rising behind, and King Ludwig's castles.
	"taubertal": {vineyard = 3, halftimber = 2, tree = 2, cherry_tree = 1, wildflowers = 1, pole = 1, sign = 1},
	"franconia": {halftimber = 3, tree = 3, hay = 2, fir = 2, towerwall = 1, maypole = 1, fence = 1, sign = 1},
	"ries": {corn = 3, hay = 2, tree = 2, castle = 1, onion = 1, halftimber = 1, pole = 1, sign = 1},
	"lechfeld": {corn = 2, hay = 2, tree = 3, onion = 2, maypole = 1, spruce = 1, sign = 1},
	"pfaffenwinkel": {spruce = 3, cow = 2, grass = 2, onion = 2, maypole = 1, wildflowers = 1, fence = 1, sign = 1},
	"allgau": {spruce = 3, cow = 3, alps = 2, castle = 1, onion = 1, wildflowers = 1, fence = 1, sign = 1},
}
## On the Keys the road mostly runs on low bridges between the islands, with
## the sea on both sides: these stand in the water instead.
const KEYS_WATER := {marker = 2, pelican = 2, mangrove = 1, sign = 1}
const BRIDGE_SPAN := 150.0  ## art px of each bridge or island
const BRIDGE_EMPTY_CHANCE := 0.55
const SEA_HEIGHT := 7.0  ## art px of sea showing above the bridge
const SHORE := 12.0  ## art px over which an island's beach slopes into the sea
const SEA := Color("3f9fc4")
const SEA_LIGHT := Color("7fd0e0")
const SEA_DARK := Color("2d7aa0")
const SEA_FOAM := Color("e8f8ff")
const SAND := Color("e8d6a6")
const SAND_DARK := Color("cdb680")
const CONCRETE := Color("cfc9c0")
const CONCRETE_DARK := Color("8f8a86")

const SLOT := 11.0  ## art px between possible props
const EMPTY_CHANCE := 0.2
const STEP_DISTANCE := 0.35  ## art px the scenery drifts per key typed
const FADE := 12.0  ## art px over which things fade out at the window's sides

const ROAD_EDGE := Color("9a8fae")
const ASPHALT := Color("4a4458")
const ASPHALT_DARK := Color("2e2a40")
const LINE := Color("f7cf4a")
const ASPHALT_LIGHT := Color("5d5670")
const GRAVEL := Color("b3a7bf")

const NIGHT := Color(0.42, 0.46, 0.72)
## How the scenery is tinted through the day: [hour, tint].
const DAYLIGHT := [
	[0.0, NIGHT], [5.0, NIGHT], [6.5, Color(1.0, 0.8, 0.82)], [8.0, Color.WHITE],
	[17.5, Color.WHITE], [19.0, Color(1.0, 0.8, 0.6)], [20.5, Color(0.6, 0.56, 0.8)], [22.0, NIGHT], [24.0, NIGHT],
]
const LAMP := Color(1.0, 0.86, 0.45)
const FIREFLY := Color(0.85, 1.0, 0.45)
const BALLAST := Color("8a8079")
const BALLAST_LIGHT := Color("a89e94")
const TIE := Color("5a3a26")
const RAIL := Color("54525e")
const RAIL_SHINE := Color("c9cbd6")
const FOG := Color(0.9, 0.93, 0.97)
## Where props light up at night, in their art pixels.
const WINDOWS := {barn = Rect2(8.75, 5.25, 2.5, 2.25), church = Rect2(3.0, 17.0, 1.5, 3.0),
		cabin = Rect2(3.5, 7.0, 2.0, 2.0), shack = Rect2(3.0, 7.0, 2.0, 2.0),
		pasty_shack = Rect2(8.5, 7.5, 3.0, 2.5), halftimber = Rect2(3.0, 10.5, 2.0, 2.25),
		onion = Rect2(2.5, 17.0, 1.25, 3.0)}
const LAMPS := {lighthouse = Vector2(4.0, 4.5)}
## Where a pair of coyote eyes may glint out of the brush after dark.
const COYOTE_COUNTRY := ["desert", "badlands", "redrock", "sanddunes", "highdesert", "transpecos", "chihuahuan",
		"sagebrush", "snakeriver"]
const EYESHINE := Color(0.85, 1.0, 0.55)
## Lanterns hung under the stands' awnings (art px), lit after dark.
const LANTERNS := {fruit_stand = Vector2(7.25, 4.0), cider_stand = Vector2(7.25, 4.0), peach_stand = Vector2(7.25, 4.0),
		ice_cream = Vector2(7.25, 8.5)}
## How foggy each region gets, by hour.
const FOGGY := {delta = [[0.0, 0.0], [4.0, 0.0], [6.5, 0.8], [9.0, 0.3], [10.5, 0.0], [24.0, 0.0]],
		northwoods = [[0.0, 0.0], [5.0, 0.0], [7.0, 0.5], [9.0, 0.0], [24.0, 0.0]],
		forest = [[0.0, 0.5], [5.0, 0.6], [7.0, 1.0], [10.0, 0.6], [12.0, 0.0], [19.0, 0.0], [22.0, 0.5], [24.0, 0.5]],
		pacific = [[0.0, 0.0], [5.0, 0.0], [7.0, 0.8], [10.0, 0.4], [11.5, 0.0], [24.0, 0.0]],
		canyon = [[0.0, 0.0], [5.0, 0.2], [7.0, 0.8], [9.0, 0.5], [11.0, 0.0], [24.0, 0.0]],
		seacoast = [[0.0, 0.3], [4.0, 0.5], [6.5, 1.0], [9.0, 0.6], [11.0, 0.0], [18.0, 0.0], [21.0, 0.2], [24.0, 0.3]],
		blueridge = [[0.0, 0.2], [5.0, 0.4], [7.0, 0.9], [9.5, 0.5], [11.5, 0.0], [18.0, 0.0], [21.0, 0.3], [24.0, 0.2]],
		geysers = [[0.0, 0.3], [5.0, 0.5], [7.0, 0.9], [9.5, 0.5], [11.5, 0.15], [24.0, 0.3]],
		lowcountry = [[0.0, 0.1], [5.0, 0.3], [7.0, 0.6], [9.0, 0.2], [10.5, 0.0], [24.0, 0.05]],
		taubertal = [[0.0, 0.1], [5.0, 0.3], [7.0, 0.7], [9.5, 0.3], [11.0, 0.0], [24.0, 0.05]]}

## Weather, picked afresh every few hours from the region, the month and the
## time: how likely rain is in each region, how likely snow is there in the
## depths of winter, and where it gets hot enough for the air to shimmer.
const RAINY := {forest = 0.45, pacific = 0.25, newengland = 0.25, delta = 0.25, northwoods = 0.2, plains = 0.12,
		prairie = 0.08, coast = 0.06, blueridge = 0.3, trace = 0.2, gulf = 0.15,
		everglades = 0.3, keys = 0.12, redrock = 0.06, canyon = 0.12, seacoast = 0.25,
		frontrange = 0.08, aspens = 0.12, alpine = 0.12, sanddunes = 0.04,
		cascades = 0.5, gorge = 0.45, meadows = 0.2, highdesert = 0.05,
		hillcountry = 0.12, transpecos = 0.05, chihuahuan = 0.03, lakeshore = 0.2, superior = 0.3,
		trail = 0.12, sagebrush = 0.05, snakeriver = 0.06, tetons = 0.12, geysers = 0.15, bigsky = 0.1, glacier = 0.25,
		outerbanks = 0.18, lowcountry = 0.22, keystone = 0.3,
		peace = 0.12, boreal = 0.15, northrockies = 0.2, yukon = 0.12, kluane = 0.15, interior = 0.1,
		bowvalley = 0.15, icefields = 0.2, athabasca = 0.15,
		deathvalley = 0.01, eastsierra = 0.05, highsierra = 0.15,
		taubertal = 0.2, franconia = 0.2, ries = 0.18, lechfeld = 0.2, pfaffenwinkel = 0.28, allgau = 0.3,
		northshore = 0.2, rainforest = 0.55, hanacoast = 0.35}
const SNOWY := {northwoods = 0.7, newengland = 0.55, rockies = 0.7, badlands = 0.4, plains = 0.35, prairie = 0.3,
		forest = 0.15, blueridge = 0.35, trace = 0.08, redrock = 0.2, canyon = 0.45, seacoast = 0.5,
		frontrange = 0.35, aspens = 0.75, alpine = 0.85, sanddunes = 0.3,
		cascades = 0.15, gorge = 0.2, meadows = 0.9, highdesert = 0.4,
		hillcountry = 0.04, transpecos = 0.12, chihuahuan = 0.03, lakeshore = 0.6, superior = 0.85,
		trail = 0.4, sagebrush = 0.6, snakeriver = 0.35, tetons = 0.85, geysers = 0.9, bigsky = 0.6, glacier = 0.85,
		outerbanks = 0.03, lowcountry = 0.01, keystone = 0.45,
		peace = 0.8, boreal = 0.9, northrockies = 0.95, yukon = 0.9, kluane = 0.95, interior = 0.9,
		bowvalley = 0.85, icefields = 0.95, athabasca = 0.9,
		deathvalley = 0.0, eastsierra = 0.35, highsierra = 0.9,
		taubertal = 0.35, franconia = 0.45, ries = 0.4, lechfeld = 0.45, pfaffenwinkel = 0.7, allgau = 0.8}
const WINTER := {12: 1.0, 1: 1.0, 2: 0.9, 11: 0.4, 3: 0.5}
## Up the Alaska Highway, where winter comes early and stays late, and the
## northern lights dance on clear nights from August to April.
const NORTH := ["peace", "boreal", "northrockies", "yukon", "kluane", "interior", "bowvalley", "icefields", "athabasca"]
const NORTH_WINTER := {10: 0.5, 11: 0.9, 12: 1.0, 1: 1.0, 2: 1.0, 3: 0.9, 4: 0.5}
const AURORA_MONTHS := [8, 9, 10, 11, 12, 1, 2, 3, 4]
const AURORA := [Color(0.35, 1.0, 0.55), Color(0.55, 1.0, 0.75), Color(0.85, 0.4, 0.95)]
## Regions whose fog only comes in some months: the clouds that fill the
## Grand Canyon below the rim on cold winter mornings.
const FOG_MONTHS := {canyon = [11, 12, 1, 2, 3]}
## The Southwest's summer monsoon: thunderstorms build on July, August and
## September afternoons, with lightning over the mesas.
const MONSOON := ["desert", "redrock", "canyon", "transpecos", "chihuahuan"]
## The Colorado mountains get the same afternoon thunderstorms (without the
## desert's spring flowers).
const MOUNTAIN_STORMS := ["aspens", "alpine", "frontrange"]
const MONSOON_MONTHS := [7, 8, 9]
const MONSOON_CHANCE := 0.35
const MONSOON_HOURS := [13.0, 19.0]
## After the spring rains the desert flowers: some of the props by the road
## are wildflowers from March to May.
const BLOOM_MONTHS := [3, 4, 5]
## Where the spring flowers come out: the desert, and the Hill Country's
## bluebonnets along the roadsides.
const BLOOM_REGIONS := ["desert", "redrock", "canyon", "transpecos", "chihuahuan", "hillcountry"]
const BLOOM_CHANCE := 3  ## one ground prop in this many
const LIGHTNING := Color(0.95, 0.95, 1.0)
const STRIKE_EVERY := 9.0  ## seconds, give or take
const THUNDER_EVERY := 3  ## one strike in this many is close enough to hear
const HOT_REGIONS := ["desert", "everglades", "keys", "redrock", "chihuahuan", "deathvalley"]
## Trees that change with the seasons (art/scenery/<name>_<season>.png).
const SEASONAL := ["tree", "birch", "maple"]
## Where it's warm all year, the trees stay green (and no snowmen turn up
## by the road at the holidays, only the string lights).
const EVERGREEN := ["gulf", "everglades", "keys", "northshore", "rainforest", "hanacoast"]
## New England's fall: in these regions, leaves drift down across the road
## from September to November, thickest at the October peak, when more of
## the trees are maples; and cider stands open by the road (only in the fall).
const FOLIAGE := ["newengland", "seacoast"]
const FOLIAGE_MONTHS := [9, 10, 11]
const FOLIAGE_PEAK := 10
const PEAK_MAPLE_CHANCE := 2  ## one other tree in this many is a maple at the peak
const AUTUMN_ONLY := ["cider_stand"]
## Summer, June to August: county fairs (a Ferris wheel, lit up at night)
## and ice-cream stands by the road in farm country (see fair_country()).
const SUMMER_MONTHS := [6, 7, 8]
const FAIR_PROPS := ["barn", "silo", "corn", "hay", "fence", "cabin", "church", "fruit_stand", "peach_stand",
		"cider_stand", "covered_bridge", "stonewall"]
const FAIR_CHANCE := 16  ## one ground prop in about this many
const ICE_CREAM_CHANCE := 7
## The Ferris wheel's hub and the radius its bulbs go round (art px).
const FAIR_WHEEL := [Vector2(10.0, 10.5), 8.2]
## Spring, where the trees blossom: petals drifting down in April and May.
const BLOSSOM_MONTHS := [4, 5]
const PETAL_COLORS := [Color("ffc4d8"), Color("ffe3ec"), Color("f59fbe"), Color("ffffff")]
const LEAF_COLORS := [Color("d9452b"), Color("e8862a"), Color("f2c230"), Color("b8322a")]
const RAIN := Color(0.72, 0.8, 0.95)
const SNOWFLAKE := Color(0.97, 0.98, 1.0)
const SHIMMER := Color(1.0, 0.97, 0.86)
const DUST := Color(0.86, 0.72, 0.52)
const BANK_GRASS := Color("5f9e4e")
const BANK_EARTH := Color("7a5a3f")
const BANK_STONE := Color("a39a8c")

## On holidays, some props by the road are swapped for one of these.
const HOLIDAY_PROPS := {winter = "snowman", halloween = "pumpkin", fourth = "flag", valentine = "heart_sign",
		stpatricks = "pot_of_gold", thanksgiving = "cornshock", birthday = "balloons"}
## Where it's too warm in December for a snowman by the road.
const NO_SNOWMEN := ["gulf", "everglades", "keys", "northshore", "rainforest", "hanacoast", "coast", "pacific", "desert",
		"chihuahuan", "transpecos", "lowcountry", "deathvalley"]
const HOLIDAY_CHANCE := 4  ## one prop in this many
## String lights in the holidays: red, green, gold and blue bulbs.
const BULBS := [Color("ff4a4a"), Color("5ee05e"), Color("ffd54a"), Color("5ab4ff")]
const FIREWORKS := [Color("ff5a5a"), Color("ffffff"), Color("5aa8ff"), Color("ffd54a")]

var _weather := "clear"
## The cars (Traffic.cars_now n) whose plates were spotted, so a plate stops
## glinting once it's clicked.
var spotted := {}
## The animals by the road at the last draw (Wildlife.in_view, with `alpha`),
## for the buddy's clicks.
var critters: Array = []
## The props in plain view at the last draw (by name; the trip's road sign is
## "sign"), for road bingo.
var seen_props := {}
## And where they are: {prop, box (art px)}, for I Spy.
var prop_boxes: Array = []
## The hitchhikers by the road at the last draw (Hitchhikers.in_view), when
## you've no one riding with you.
var hitchers: Array = []
## The lit fireflies at the last draw, to catch (FireflyJar): {slot, at}.
var fireflies: Array = []
## The fireflies caught (by slot), gone from the fields.
var caught_fireflies := {}
## The shells lying by the road at the last draw (Seashells): {slot, id, at}.
var shells: Array = []
## The shells picked up (by slot), gone from the beach.
var picked_shells := {}
## The yard sales by the road at the last draw (YardSale.in_view), by day.
var sales: Array = []
## The car washes by the road at the last draw (CarWash.in_view), by day.
var washes: Array = []
## The drive-ins by the road at the last draw (DriveIn.in_view), after dark.
var drive_ins: Array = []
var _season := "summer"
var _holiday := ""  ## see holiday()
var _new_year := false  ## see new_year_hour()
var _loaded := {}  ## seasonal and snow art, loaded the first time it's needed
var _left := 0.0
var _floor_y := 0.0
var _drift := 0.0
var _shown_drift := 0.0
var _tint := Color.WHITE
var _dark := 0.0  ## 0 in the day, 1 at night
var _canvas: CanvasItem
var _sign := "sign66"
var _time := 0.0
var _month := 1
var _thunder_beat := -1
var _traffic := Traffic.new()
var _works := 0.0  ## how far the road works have come in (0 to 1)


## The local time in hours (14.5 is half past two in the afternoon).
static func hour() -> float:
	var forced := OS.get_environment("DESKTOP_BUDDY_HOUR")
	if forced:
		return fposmod(forced.to_float(), 24.0)
	var now := Time.get_time_dict_from_system()
	return now.hour + now.minute / 60.0


## The tint for an hour of the day.
static func daylight(at_hour: float) -> Color:
	return _along(DAYLIGHT, at_hour)


## How dark it is, 0 (day) to 1 (night).
static func darkness(at_hour: float) -> float:
	return clampf((1.0 - daylight(at_hour).g) / (1.0 - NIGHT.g), 0.0, 1.0)


## Looks up a value in a list of [hour, value] pairs, blending between them.
static func _along(table: Array, at_hour: float):
	for i in range(1, table.size()):
		if at_hour <= table[i][0]:
			var a: Array = table[i - 1]
			var b: Array = table[i]
			return lerp(a[1], b[1], (at_hour - a[0]) / (b[0] - a[0]))
	return table[-1][1]


## Today's date, or another month if DESKTOP_BUDDY_MONTH is set (to preview
## the seasons).
static func date_now() -> Dictionary:
	var date := Time.get_date_dict_from_system()
	var forced := OS.get_environment("DESKTOP_BUDDY_MONTH")
	if forced:
		date.month = clampi(forced.to_int(), 1, 12)
	var forced_day := OS.get_environment("DESKTOP_BUDDY_DAY")
	if forced_day:
		date.day = clampi(forced_day.to_int(), 1, 31)
	return date


## The holiday on a date, if any: "winter" from December 15 to New Year's Day
## (snowmen, and string lights on the trees, fences and cabins), "halloween"
## for the last two weeks of October (pumpkins that glow after dark) and
## "fourth" around the Fourth of July (flags, and fireworks at night).
## Your buddy's birthday: the first day you typed ("YYYY-MM-DD", set by
## GameState), or "". From a year on, that day is a holiday of its own.
static var birthday := ""


## Whether `date` is your buddy's birthday (a year or more on).
static func is_birthday(date: Dictionary) -> bool:
	if birthday.length() < 10:
		return false
	var first := birthday.split("-")
	return int(first[1]) == date.month and int(first[2]) == date.day and date.get("year", 0) > int(first[0])


## How many years your buddy's been on the road with you on `date` (0 before
## the first birthday).
static func birthday_years(date: Dictionary) -> int:
	if birthday.length() < 10:
		return 0
	var first := birthday.split("-")
	var years: int = date.get("year", 0) - int(first[0])
	if date.month < int(first[1]) or date.month == int(first[1]) and date.day < int(first[2]):
		years -= 1
	return maxi(0, years)


## The day of Thanksgiving in `year` (the fourth Thursday of November).
static func thanksgiving_day(year: int) -> int:
	var first: int = Time.get_datetime_dict_from_unix_time(
			Time.get_unix_time_from_datetime_dict({year = year, month = 11, day = 1, hour = 12})).weekday
	return 1 + (4 - first + 7) % 7 + 21


static func holiday(date: Dictionary) -> String:
	if is_birthday(date):
		return "birthday"
	if date.month == 2 and date.day >= 10 and date.day <= 14:
		return "valentine"
	if date.month == 3 and date.day >= 14 and date.day <= 17:
		return "stpatricks"
	if date.month == 11:
		var thursday := thanksgiving_day(date.get("year", 2026))
		if date.day >= thursday - 3 and date.day <= thursday + 3:
			return "thanksgiving"
	if date.month == 12 and date.day >= 15 or date.month == 1 and date.day == 1:
		return "winter"
	if date.month == 10 and date.day >= 18:
		return "halloween"
	if date.month == 7 and date.day >= 3 and date.day <= 5:
		return "fourth"
	return ""


## What the buddy says on a holiday (the day itself first), or "".
static func holiday_greeting(date: Dictionary) -> String:
	if is_birthday(date):
		var years := birthday_years(date)
		return "It's my birthday! %s on the road together!" % ("A whole year" if years == 1 else "%d years" % years)
	var special := {"12-24": "Merry Christmas Eve!", "12-25": "Merry Christmas!", "12-31": "Happy New Year's Eve!",
			"1-1": "Happy New Year!", "10-31": "Happy Halloween! Boo!", "7-4": "Happy Fourth of July!",
			"2-14": "Happy Valentine's Day!", "3-17": "Happy St. Patrick's Day!"}
	var key := "%d-%d" % [date.month, date.day]
	if special.has(key):
		return special[key]
	if date.month == 11 and date.day == thanksgiving_day(date.get("year", 2026)):
		return "Happy Thanksgiving!"
	return {winter = "Happy holidays!", halloween = "Boo! Spooky season!", fourth = "Happy Fourth!",
			valentine = "Love is in the air!", stpatricks = "Top o' the morning!", thanksgiving = "Happy Thanksgiving week!"
			}.get(holiday(date), "")


## The minutes to midnight on New Year's Eve when your buddy says how long
## is left, and what they say.
const COUNTDOWN := {60: "An hour to go till the New Year!", 30: "Half an hour to midnight!",
		10: "Ten minutes to the New Year!", 5: "Five minutes to go! Keep typing!",
		1: "One minute to midnight!"}


## How many whole minutes are left until the New Year, on December 31 (from
## the hour, with minutes as its fraction), or -1 on any other day.
static func minutes_to_new_year(date: Dictionary, at_hour: float) -> int:
	if date.month != 12 or date.day != 31:
		return -1
	return maxi(roundi((24.0 - at_hour) * 60.0), 0)


## What your buddy says with `minutes` left to the New Year, or "" if it's not
## one of the times they say it (see COUNTDOWN).
static func countdown_line(minutes: int) -> String:
	return COUNTDOWN.get(minutes, "")


## Whether it's the first hour of New Year's Day: fireworks over the road at
## night, and your buddy cheers you typing into the new year.
static func new_year_hour(date: Dictionary, at_hour: float) -> bool:
	return date.month == 1 and date.day == 1 and at_hour < 1.0


## Things the buddy says now and then during a holiday.
const HOLIDAY_CHATTER := {
	winter = ["Happy holidays!", "Do you want to build a snowman?", "Look at all the lights!", "Brrr! Hot cocoa time.",
			"Jingle all the way!"],
	halloween = ["Boo!", "Trick or treat!", "Spooky pumpkins out tonight.", "I'm not scared. Much.",
			"Did that pumpkin just grin at me?"],
	fourth = ["Happy Fourth!", "Wait for the fireworks!", "Red, white and blue!", "Who brought the sparklers?"],
	valentine = ["Roses are red, roads are long...", "Be my Valentine?", "I heart road trips.", "Who sent all these hearts?"],
	stpatricks = ["Wear something green!", "I'm looking for the end of the rainbow.", "Feeling lucky!",
			"Is that a pot of gold?"],
	thanksgiving = ["I'm thankful for you!", "Save me some pie!", "Gobble gobble!", "Who's carving?",
			"Is it time for leftovers yet?"],
	birthday = ["It's my birthday!", "Is that cake I smell?", "Thanks for all the miles!", "Make a wish!",
			"Another year on the road!"],
}


## Things the buddy says now and then in each season (see
## outdoor_season()), when it isn't a holiday.
const SEASON_CHATTER := {
	spring = ["Smell the blossom!", "Spring is in the air.", "Achoo! Pollen."],
	summer = ["Ice cream weather!", "Windows down, music up.", "Is that a fair up ahead?"],
	autumn = ["Crunchy leaves!", "Sweater weather.", "Look at those colours."],
	winter = ["Chilly out there.", "Bare trees, open roads."],
	snow = ["Brrr! Keep the heater on.", "Snow on the hills!"],
}


## The Garage's banner for a holiday: [title, text], or [] on other days.
static func holiday_banner(date: Dictionary) -> Array:
	match holiday(date):
		"winter":
			return ["Happy holidays!", "Snowmen by the road and string lights on the trees until New Year's Day."]
		"halloween":
			return ["Spooky season!", "Pumpkins by the road until Halloween. They glow after dark."]
		"fourth":
			return ["Happy Fourth!", "Flags along the road, and fireworks at night."]
		"valentine":
			return ["Happy Valentine's!", "Hearts by the road and along the garage beam until the 14th."]
		"stpatricks":
			return ["Happy St. Patrick's!", "Pots of gold at the ends of little rainbows by the road until the 17th."]
		"thanksgiving":
			return ["Happy Thanksgiving!", "Corn shocks and pumpkins by the road all Thanksgiving week."]
		"birthday":
			var years := birthday_years(date)
			return ["Happy birthday, %s!" % GameState.buddy_called("buddy"),
					"%s on the road together today. Balloons by the road, and a present: %s bonus feet." % [
					"One year" if years == 1 else "%d years" % years, Fmt.with_commas(GameState.BIRTHDAY_FEET)]]
	return []


## The season for a month: blossom in April and May, leaves turning from
## September to November, bare branches from December to March.
static func season(month: int) -> String:
	if month in [4, 5]:
		return "spring"
	if month in [9, 10, 11]:
		return "autumn"
	if month in [12, 1, 2, 3]:
		return "winter"
	return "summer"


## The season out of doors, for the garage windows and the buddy's chatter:
## "spring", "summer", "autumn", "winter" (bare trees, still brown in March)
## or "snow" (December to February: snow lying on the hills).
static func outdoor_season(date := date_now()) -> String:
	var season_now := season(date.month)
	if season_now == "winter" and date.month in [12, 1, 2]:
		return "snow"
	return season_now


func _season_suffix(prop: String) -> String:
	return "_" + _season if _season != "summer" and prop in SEASONAL else ""


## A prop's art by name, from PROPS or loaded from art/scenery.
func _art(name: String) -> Texture2D:
	if PROPS.has(name):
		return PROPS[name]
	if not _loaded.has(name):
		_loaded[name] = load("res://art/scenery/%s.png" % name)
	return _loaded[name]


## The weather in `region` now: "clear", "rain", "storm" (rain with
## lightning), "snow" or "heat". The
## DESKTOP_BUDDY_WEATHER environment variable forces one.
static func weather(region: String, at_hour: float, date := date_now()) -> String:
	var forced := OS.get_environment("DESKTOP_BUDDY_WEATHER")
	if forced:
		return forced
	var winter: float = (NORTH_WINTER if region in NORTH else WINTER).get(date.month, 0.0)
	var spell := "%d-%d-%d-%d" % [date.year, date.month, date.day, int(at_hour / 4.0)]
	var roll := (_hash(date.day * 6 + int(at_hour / 4.0), spell + region) % 1000) / 1000.0
	var snow: float = SNOWY.get(region, 0.0) * winter
	if roll < snow:
		return "snow"
	var rain: float = RAINY.get(region, 0.0) * (1.0 - winter * 0.4)
	if roll < snow + rain:
		return "rain"
	if (region in MONSOON or region in MOUNTAIN_STORMS) and date.month in MONSOON_MONTHS and at_hour >= MONSOON_HOURS[0] \
			and at_hour <= MONSOON_HOURS[1] and roll < snow + rain + MONSOON_CHANCE:
		return "storm"
	if region in HOT_REGIONS and date.month in [5, 6, 7, 8, 9] and at_hour >= 11.0 and at_hour <= 18.0:
		return "heat"
	return "clear"


## Sets the weather for the region the buddy is in (called every frame,
## even when the scenery itself isn't drawn).
func set_region(region: String) -> void:
	var date := date_now()
	_season = "summer" if region in EVERGREEN else season(date.month)
	_holiday = holiday(date)
	_new_year = new_year_hour(date, hour())
	_month = date.month
	_weather = weather(region, hour(), date) if GameState.settings.get("weather", true) else "clear"
	GameState.note_weather(_weather)


## The weather on the road now: clear, rain, storm, snow or heat.
func weather_now() -> String:
	return _weather


## Whether the northern lights are out over the road now.
func aurora_now(region: String) -> bool:
	return region in NORTH and _month in AURORA_MONTHS and darkness(hour()) > 0.5 and _weather == "clear"


## Typing moves the scenery past, the opposite way to where the buddy faces.
## `steps` is how far to drift, in walking steps (faster vehicles count for more).
func advance(steps: float, facing: float) -> void:
	_drift += steps * STEP_DISTANCE * facing


func update(delta: float) -> void:
	_shown_drift = lerpf(_shown_drift, _drift, minf(1.0, delta * 4.0))
	_works = move_toward(_works, 1.0 if GameState.road_works > 0 else 0.0, delta * 0.8)


## Draws in window art pixels on `canvas`, a layer behind the buddy without
## its paint shader, so the light can tint everything. floor_y is where the
## taskbar is.
## On water (`afloat`), a grassy riverbank takes the road's place.
func draw(canvas: CanvasItem, buddy: Buddy, region: String, floor_y: float, sign := "sign66", afloat := false,
		on_rails := false) -> void:
	critters = []
	seen_props = {}
	prop_boxes = []
	hitchers = []
	sales = []
	washes = []
	drive_ins = []
	if floor_y - 3.0 >= Buddy.ART_SIZE.y:
		return  # The road is below the window.
	var width := Buddy.ART_SIZE.x
	_canvas = canvas
	_sign = sign
	_time = buddy.anim_time
	var left := buddy.pos.x / Buddy.SCALE.x + _shown_drift  # world x of the window's left edge
	var now := hour()
	_tint = daylight(now)
	_dark = darkness(now)
	_left = left
	_floor_y = floor_y
	if _weather == "rain":
		_tint *= Color(0.8, 0.84, 0.92)  # overcast
	elif _weather == "storm":
		_tint *= Color(0.66, 0.68, 0.8)  # thunderheads
		_tint = _tint.lerp(LIGHTNING, 0.55 * _lightning())  # lit up by the flash
	elif _weather == "snow":
		_tint *= Color(0.9, 0.93, 1.0)
	if _weather == "storm":
		_draw_bolt(floor_y, width)
	if (_holiday == "fourth" or _new_year) and _dark > 0.5 and _weather not in ["rain", "storm"]:
		_draw_fireworks(floor_y, width)
	if region in NORTH and _month in AURORA_MONTHS and _dark > 0.5 and _weather == "clear":
		_draw_aurora(floor_y, width, (_dark - 0.5) * 2.0)
	var phase := NightSky.moon_phase(NightSky.unix_now())
	if NightSky.starry(_dark, _weather) and NightSky.lit(phase) > 0.04:
		# The moon in its real phase, high up on the right (none at new moon,
		# and only the lit part: the rest would be a smudge on the desktop).
		var moon := Vector2(width * 0.8, maxf(5.0, floor_y - 36.0))
		NightSky.draw_moon(_canvas, moon, 3.5, phase, 1.0 / Buddy.ART_RES,
				clampf((_dark - NightSky.DARK_ENOUGH) / 0.2, 0.0, 1.0), Color(0, 0, 0, 0))
	var bridges := region == "keys" and not afloat
	if bridges:
		_draw_sea(floor_y, left, width)
	_draw_props(buddy, region, floor_y, left, width)
	if GameState.settings.get("stands", true):
		if GameState.road_has("yard_sales"):
			_draw_sales(region, floor_y, left, width)
		if GameState.road_has("car_washes"):
			_draw_washes(region, floor_y, left, width)
		if GameState.road_has("drive_ins"):
			_draw_drive_ins(region, floor_y, left, width)
	if GameState.road_has("wildlife"):
		_draw_critters(region, floor_y, left, width)
	if GameState.road_has("hitchhikers"):
		_draw_hitchers(region, floor_y, left, width)
	shells = []
	if not afloat and not on_rails and _dark < Seashells.DARK and _weather != "snow" \
			and GameState.settings.get("beachcombing", true) and GameState.road_has("seashells"):
		_draw_shells(region, floor_y, left, width)
	var road := not afloat and not on_rails
	if road and GameState.settings.get("traffic", true):
		_traffic.draw_roadside(self, region, floor_y - 2.5, left, width)
	if afloat:
		_draw_bank(floor_y, left, width)
	elif on_rails:
		_draw_rails(floor_y, left, width)
	else:
		_draw_road(buddy, floor_y, left, width)
		_traffic.draw_works(self, floor_y - 3.0, left, width, _works)
		if GameState.settings.get("traffic", true):
			_traffic.draw_cars(self, region, floor_y - 3.0, width)
	if bridges:
		_draw_parapet(floor_y, left, width)
	if _weather == "snow" and not afloat:
		_draw_snow_cover(floor_y, width)
	elif _weather == "heat" and _dark < 0.5:
		_draw_shimmer(floor_y, left, width, region)
	fireflies = []
	if _dark > 0.5 and _weather == "clear" and FireflyJar.out(region, _month) and GameState.settings.get("fireflies", true) \
			and GameState.road_has("fireflies"):
		_draw_fireflies(buddy, floor_y, left, width)
	if _dark > 0.6 and region in COYOTE_COUNTRY:
		_draw_eyes(floor_y, left, width)
	if region in FOLIAGE and _month in FOLIAGE_MONTHS and _weather != "snow":
		_draw_leaves(floor_y, left, width, 1.0 if _month == FOLIAGE_PEAK else 0.4)
	elif _month in BLOSSOM_MONTHS and blossoms(region) and _weather in ["clear", "heat"]:
		_draw_leaves(floor_y, left, width, 0.45, PETAL_COLORS)
	if FOGGY.has(region) and (not FOG_MONTHS.has(region) or _month in FOG_MONTHS[region]):
		var fog: float = _along(FOGGY[region], now)
		if fog > 0.0:
			_draw_fog(buddy, floor_y, left, width, fog)


## The prop colour `color` in the current light.
## Writes the road number on a sign at `at` (art pixels), at the screen's own
## resolution rather than in blocky art pixels.
func _draw_sign_number(prop: String, at: Vector2, alpha: float) -> void:
	var sign: Array = SIGN_NUMBERS[prop]
	var font := UiTheme.FONT_BOLD
	var font_size: int = sign[2]
	var center: Vector2 = (at + sign[1] / Buddy.ART_RES) * Buddy.SCALE
	var width := font.get_string_size(sign[0], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	# Digits are about 0.7 of the font size tall: centre them on the sign.
	var baseline := Vector2(roundf(center.x - width / 2.0), roundf(center.y + font_size * 0.35))
	_canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	_canvas.draw_string(font, baseline, sign[0], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, _lit(sign[3], alpha))
	_canvas.draw_set_transform_matrix(Transform2D(0.0, Buddy.SCALE, 0.0, Vector2.ZERO))


func _lit(color: Color, alpha: float) -> Color:
	return Color(color.r * _tint.r, color.g * _tint.g, color.b * _tint.b, alpha)


## Whether a slot's left clear of props for a yard sale or car wash (by
## day) or a drive-in (after dark) set up there or just before it.
func _kept_clear(slot: int, region: String) -> bool:
	if not GameState.settings.get("stands", true):
		return false
	if _dark <= 0.5:
		return GameState.road_has("yard_sales") and (YardSale.has_sale(slot, region) or YardSale.has_sale(slot - 1, region)) \
				or GameState.road_has("car_washes") and (CarWash.has_wash(slot, region) or CarWash.has_wash(slot - 1, region))
	return GameState.road_has("drive_ins") and (DriveIn.has_drive_in(slot, region) or DriveIn.has_drive_in(slot - 1, region)
			or DriveIn.has_drive_in(slot - 2, region))


func _draw_props(buddy: Buddy, region: String, floor_y: float, left: float, width: float) -> void:
	for slot in range(floori((left - 30.0) / SLOT), floori((left + width) / SLOT) + 1):
		var prop := _prop_at(slot, region)
		if prop == "" or _kept_clear(slot, region):
			continue
		var roll := _hash(slot, region)
		var texture := _art(prop + _season_suffix(prop))
		var size := texture.get_size() / Buddy.ART_RES
		var x := slot * SLOT + float((roll / 7) % 6) - left
		var alpha := _fade(x + size.x / 2.0, width)
		if alpha <= 0.0:
			continue
		var at := Vector2(snappedf(x, 0.5), floor_y - 2.5 - size.y)
		if alpha > 0.6:
			seen_props["sign" if prop == _sign else prop] = true
			prop_boxes.append({prop = "sign" if prop == _sign else prop, box = Rect2(at, size)})
		_canvas.draw_texture_rect(texture, Rect2(at, size), false, _lit(Color.WHITE, alpha))
		if _weather == "snow":
			_canvas.draw_texture_rect(_art(prop + _season_suffix(prop) + "_snow"), Rect2(at, size), false,
					_lit(Color.WHITE, alpha))
		if SIGN_NUMBERS.has(prop):
			_draw_sign_number(prop, at, alpha)
		if _holiday == "winter":
			_draw_bulbs(prop, at, alpha, slot)
		if prop == "fair":
			_draw_fair_lights(at, alpha, slot)
		if prop == "pumpkin" and _dark > 0.3:
			var flicker := 0.85 + 0.15 * sin(_time * 9.0 + slot)
			_canvas.draw_circle(at + Vector2(3.5, 3.2), 3.5, Color(LAMP, 0.3 * alpha * _dark * flicker))
			_canvas.draw_rect(Rect2(at + Vector2(2.2, 2.0), Vector2(3.0, 2.6)), Color(1.0, 0.6, 0.2, 0.55 * alpha * _dark * flicker))
		if _dark > 0.3:
			if WINDOWS.has(prop):
				var window: Rect2 = WINDOWS[prop]
				_canvas.draw_rect(Rect2(at + window.position, window.size), Color(LAMP, alpha * _dark))
			if LAMPS.has(prop):
				_draw_beam(buddy, at + LAMPS[prop], alpha * _dark, slot)
			if LANTERNS.has(prop):
				_draw_lantern(at + LANTERNS[prop], alpha, slot)


## The animals by the road (Wildlife), drifting by with the props. One
## that isn't in the field guide yet has a twinkle over it.
func _draw_critters(region: String, floor_y: float, left: float, width: float) -> void:
	var night := _dark > Wildlife.NIGHT
	for critter in Wildlife.in_view(region, left, width, floor_y, night, SLOT):
		var alpha := _fade(critter.at.x + critter.size.x / 2.0, width)
		if alpha <= 0.0:
			continue
		var kind: Dictionary = critter.kind
		var at: Vector2 = critter.at
		if kind.get("hop", false) and sin(_time * 1.3 + critter.n) > 0.75:
			at.y -= snappedf(absf(sin(_time * 9.0 + critter.n)) * 1.5, 0.5)
		critter.alpha = alpha
		critters.append(critter)
		Wildlife.draw(_canvas, kind, at, Wildlife.PX, critter.facing, _lit(Color.WHITE, alpha), Color(0, 0, 0, 0),
				clampf((_dark - 0.3) * 2.0, 0.0, 1.0))
		if GameState.critters.has(kind.id):
			continue
		var twinkle := 0.5 + 0.5 * sin(_time * 7.0 + critter.n)
		var centre: Vector2 = at + Vector2(critter.size.x / 2.0, -2.5)
		var arm := 1.4 + twinkle * 1.2
		_canvas.draw_circle(centre, 1.4 + twinkle, Color(1.0, 0.95, 0.6, alpha * 0.25))
		var gold := Color(1.0, 0.93, 0.5, alpha * (0.7 + 0.3 * twinkle))
		_canvas.draw_line(centre - Vector2(arm, 0), centre + Vector2(arm, 0), gold, 0.5)
		_canvas.draw_line(centre - Vector2(0, arm), centre + Vector2(0, arm), gold, 0.5)
		_canvas.draw_circle(centre, 0.5, Color(1, 1, 0.9, alpha))


## A yard sale by the road (YardSale), by day.
func _draw_sales(region: String, floor_y: float, left: float, width: float) -> void:
	if _dark > 0.5:
		return
	for sale in YardSale.in_view(region, left, width, floor_y, SLOT):
		var alpha := _fade(sale.at.x + sale.size.x / 2.0, width)
		if alpha <= 0.0:
			continue
		sale.alpha = alpha
		sales.append(sale)
		YardSale.draw_stand(_canvas, sale.at, _lit(Color.WHITE, alpha))


## A drive-in by the road (DriveIn), after dark.
func _draw_drive_ins(region: String, floor_y: float, left: float, width: float) -> void:
	if _dark <= 0.5:
		return
	for drive_in in DriveIn.in_view(region, left, width, floor_y, SLOT):
		var alpha := _fade(drive_in.at.x + drive_in.size.x / 2.0, width)
		if alpha <= 0.0:
			continue
		drive_in.alpha = alpha
		drive_ins.append(drive_in)
		DriveIn.draw_stand(_canvas, drive_in.at, alpha, Time.get_ticks_msec() / 1000.0)


## A car wash by the road (CarWash), by day.
func _draw_washes(region: String, floor_y: float, left: float, width: float) -> void:
	if _dark > 0.5:
		return
	for wash in CarWash.in_view(region, left, width, floor_y, SLOT):
		var alpha := _fade(wash.at.x + wash.size.x / 2.0, width)
		if alpha <= 0.0:
			continue
		wash.alpha = alpha
		washes.append(wash)
		CarWash.draw_stand(_canvas, wash.at, _lit(Color.WHITE, alpha), Time.get_ticks_msec() / 1000.0)


## Someone by the road with their thumb out (Hitchhikers), facing the way
## you're coming from, when there's room for them on the back.
func _draw_hitchers(region: String, floor_y: float, left: float, width: float) -> void:
	if not GameState.rider.is_empty():
		return
	for hitcher in Hitchhikers.in_view(region, left, width, floor_y, _dark > Wildlife.NIGHT, SLOT):
		var alpha := _fade(hitcher.at.x + hitcher.size.x / 2.0, width)
		if alpha <= 0.0:
			continue
		hitcher.alpha = alpha
		hitchers.append(hitcher)
		var at: Vector2 = hitcher.at
		# The thumb goes up and down a little, to get your attention.
		Hitchhikers.draw(_canvas, hitcher.person, at, Hitchhikers.PX, false, -1.0, _lit(Color.WHITE, alpha))
		if sin(_time * 3.0 + hitcher.n) > 0.0:
			_canvas.draw_rect(Rect2(at + Vector2(2, 5), Vector2(1, 1)), _lit(Color(hitcher.person.colours.s), alpha))


## The Ferris wheel's bulbs: faint by day, and after dark a ring of lights
## going round, with a glow over the fair.
func _draw_fair_lights(at: Vector2, alpha: float, slot: int) -> void:
	var hub: Vector2 = at + FAIR_WHEEL[0]
	var light := clampf((_dark - 0.2) / 0.5, 0.0, 1.0)
	var turn := _time * 0.25 + slot
	for k in 16:
		var a := turn + k * TAU / 16.0
		var spot := hub + Vector2(cos(a), sin(a)) * FAIR_WHEEL[1]
		var color: Color = BULBS[k % BULBS.size()]
		var on := 0.55 + 0.45 * sin(_time * 4.0 - k * 0.8)
		# By day they're lit like everything else; after dark they shine.
		var shown := _lit(color, 1.0).lerp(color, light)
		shown.a = alpha * lerpf(0.35, 1.0, light) * on
		if light > 0.0:
			_canvas.draw_circle(spot, 1.0, Color(color, 0.3 * light * alpha * on))
		_canvas.draw_rect(Rect2(spot - Vector2(0.375, 0.375), Vector2(0.75, 0.75)), shown)


## A lantern on a short cord, swaying a little, with a warm pool of light
## around it and a dim glow on the ground below.
func _draw_lantern(hook: Vector2, alpha: float, slot: int) -> void:
	var sway := sin(_time * 1.3 + slot) * 0.25
	var lamp := hook + Vector2(sway, 1.0)
	var light := alpha * clampf((_dark - 0.3) / 0.5, 0.0, 1.0)
	var flicker := 0.9 + 0.1 * sin(_time * 7.0 + slot * 3.0)
	_canvas.draw_line(hook, lamp, Color(0.15, 0.1, 0.08, alpha), 0.25)
	_canvas.draw_circle(lamp + Vector2(0.25, 0.5), 5.0, Color(LAMP, 0.12 * light * flicker))
	_canvas.draw_circle(lamp + Vector2(0.25, 0.5), 2.2, Color(LAMP, 0.25 * light * flicker))
	_canvas.draw_rect(Rect2(lamp + Vector2(-0.25, 0.0), Vector2(1.0, 0.5)), Color(0.2, 0.12, 0.08, alpha))
	_canvas.draw_rect(Rect2(lamp + Vector2(-0.25, 0.5), Vector2(1.0, 1.0)), Color(LAMP.lightened(0.3), light))


## The prop in a slot by the road in `region` ("" for none), for today's
## month and holiday.
func _prop_at(slot: int, region: String) -> String:
	var weights: Dictionary = REGIONS.get(region, REGIONS.plains)
	var empty := EMPTY_CHANCE
	if region == "keys" and is_bridge(slot * SLOT + SLOT / 2.0):
		weights = KEYS_WATER
		empty = BRIDGE_EMPTY_CHANCE
	var total := 0
	for name in weights:
		total += weights[name]
	var roll := _hash(slot, region)
	if roll % 1000 < empty * 1000:
		return ""
	var pick := (roll / 1000) % total
	var prop := ""
	for name in weights:
		pick -= weights[name]
		if pick < 0:
			prop = _sign if name == "sign" else name
			break
	if _holiday != "" and name_is_ground(prop) and (roll / 31) % HOLIDAY_CHANCE == 0 \
			and not (_holiday == "winter" and region in NO_SNOWMEN):
		prop = HOLIDAY_PROPS[_holiday]
	elif region in BLOOM_REGIONS and _month in BLOOM_MONTHS and name_is_ground(prop) and (roll / 53) % BLOOM_CHANCE == 0:
		prop = "wildflowers"
	elif region in FOLIAGE and _month == FOLIAGE_PEAK and prop in ["tree", "birch"] and (roll / 59) % PEAK_MAPLE_CHANCE == 0:
		prop = "maple"
	elif _month in SUMMER_MONTHS and _holiday == "" and fair_country(region) and name_is_ground(prop):
		# A fair takes up three slots: none in the two before it, and the
		# two after it are left clear.
		if (roll / 67) % FAIR_CHANCE == 0 and _hash(slot - 1, region) / 67 % FAIR_CHANCE != 0 \
				and _hash(slot - 2, region) / 67 % FAIR_CHANCE != 0:
			prop = "fair"
		elif (roll / 61) % ICE_CREAM_CHANCE == 0:
			prop = "ice_cream"
	if prop in AUTUMN_ONLY and season(_month) != "autumn":
		return ""
	if _month in SUMMER_MONTHS and _holiday == "" and fair_country(region):
		for back in [1, 2]:
			var before := _hash(slot - back, region)
			if before % 1000 >= empty * 1000 and (before / 67) % FAIR_CHANCE == 0 \
					and _prop_at(slot - back, region) == "fair":
				return ""
	return prop


## Whether summer fairs and ice-cream stands turn up by the road in
## `region`: farm and small-town country, where barns, fences or stands are.
static func fair_country(region: String) -> bool:
	if not _fair_regions.has(region):
		var weights: Dictionary = REGIONS.get(region, {})
		_fair_regions[region] = not region in EVERGREEN and weights.keys().any(func(name): return name in FAIR_PROPS)
	return _fair_regions[region]


static var _fair_regions := {}


## Whether a prop stands by the road on its own (not the trip's sign, and
## not a building), so a holiday prop can take its place.
static func name_is_ground(prop: String) -> bool:
	return not prop.begins_with("sign") and prop not in ["barn", "church", "lighthouse", "silo", "cabin", "windmill",
			"covered_bridge", "cider_stand", "fair", "ice_cream"]


## The holidays' string lights, on firs, fences, walls and cabins: bulbs that
## twinkle by day and glow after dark.
func _draw_bulbs(prop: String, at: Vector2, alpha: float, slot: int) -> void:
	var spots := []
	match prop:
		"fir":
			for i in 5:
				var y := (12.0 + 7.5 * i) / 2.0 - 0.5
				var half := (4.0 + 2.0 * i) / 2.0 - 0.5
				for k in range(i + 2):
					spots.append(Vector2(5.5 - half + 2.0 * half * k / float(i + 1), y - 0.3 * sin(k * 2.1)))
		"fence":
			for k in 7:
				spots.append(Vector2(0.75 + k * 1.75, 1.6 + 0.6 * sin(k * PI / 3.0)))
		"stonewall":
			for k in 6:
				spots.append(Vector2(1.5 + k * 1.9, 0.8 + 0.3 * sin(k * 1.7)))
		"palm":  # wound round the trunk, in the warm places with no snowmen
			for k in 9:
				spots.append(Vector2(8.0 + 0.9 * sin(k * 1.9), 6.5 + k * 1.6))
		"cabin":
			for k in 7:
				var t := k / 6.0
				spots.append(Vector2(lerpf(0.5, 13.5, t), lerpf(6.0, 2.0, sin(t * PI / 2.0))))
		_:
			return
	for k in spots.size():
		var color: Color = BULBS[(k + slot) % BULBS.size()]
		var twinkle := 0.6 + 0.4 * sin(_time * 2.5 + k * 1.3 + slot)
		var spot: Vector2 = at + spots[k]
		if _dark > 0.3:
			_canvas.draw_circle(spot + Vector2(0.25, 0.25), 1.2, Color(color, 0.3 * alpha * _dark * twinkle))
		_canvas.draw_rect(Rect2(spot, Vector2(0.5, 0.5)), Color(color.lightened(0.3 * _dark), alpha * lerpf(0.75, 1.0, twinkle)))


## Fireworks over the road on the night of the Fourth, and just after
## midnight on New Year's Day: rockets climb, burst
## into a ring of sparks and fade, a few at a time.
func _draw_fireworks(floor_y: float, width: float) -> void:
	for n in 3:
		var period := 2.6 + n * 0.4
		var cycle := floori((_time + n * 0.9) / period)
		var t := fmod(_time + n * 0.9, period) / period
		var x := float(_hash(cycle * 3 + n, "firework") % int(width - 12.0)) + 6.0
		var top := 6.0 + float(_hash(cycle * 5 + n, "height") % 10)
		var color: Color = FIREWORKS[(cycle + n) % FIREWORKS.size()]
		if t < 0.3:
			var y := lerpf(floor_y - 4.0, top, t / 0.3)
			_canvas.draw_rect(Rect2(x, y, 0.5, 1.5), Color(LAMP, 0.9 * _dark))
		else:
			var burst := (t - 0.3) / 0.7
			var radius := 2.0 + burst * 7.0
			var fade := (1.0 - burst) * _dark
			for k in 12:
				var dir := Vector2.from_angle(TAU * k / 12.0 + cycle)
				var spark := Vector2(x, top) + dir * radius + Vector2(0, burst * burst * 3.0)
				_canvas.draw_rect(Rect2(spark, Vector2(0.5, 0.5)), Color(color, fade))
				_canvas.draw_circle(spark + Vector2(0.25, 0.25), 1.0, Color(color, 0.2 * fade))


## The northern lights: green curtains rippling across the sky, brightest
## at their foot and fading to pink above, slowly drifting and folding.
func _draw_aurora(floor_y: float, width: float, strength: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var t := _time
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width) * strength
		if alpha <= 0.0:
			continue
		var fold := 0.6 * sin(x * 0.11 + t * 0.35) + 0.4 * sin(x * 0.037 - t * 0.21)
		var glow := clampf(0.45 + 0.55 * fold, 0.0, 1.0)
		var foot := floor_y - 22.0 + 4.0 * sin(x * 0.045 + t * 0.12)
		var tall := 8.0 + 9.0 * glow
		# A ray now and then, brighter and taller.
		if (i + int(t * 6.0)) % 23 == 0:
			glow = minf(1.0, glow + 0.35)
			tall += 4.0
		_canvas.draw_rect(Rect2(x, foot - 2.0, px, 2.0), Color(AURORA[1], 0.42 * glow * alpha))
		_canvas.draw_rect(Rect2(x, foot - tall * 0.6, px, tall * 0.6 - 2.0), Color(AURORA[0], 0.26 * glow * alpha))
		_canvas.draw_rect(Rect2(x, foot - tall, px, tall * 0.4), Color(AURORA[2], 0.12 * glow * alpha))


## A lighthouse's lamp and its beam sweeping round: long when it points
## along the road, short when it points at you or away.
func _draw_beam(_buddy: Buddy, lamp: Vector2, alpha: float, slot: int) -> void:
	var angle := _time * 1.3 + slot
	var reach := cos(angle) * 36.0
	var spread := 2.0 + absf(sin(angle)) * 2.0
	if absf(reach) > 3.0:
		_canvas.draw_colored_polygon(PackedVector2Array([lamp + Vector2(0, -0.8), lamp + Vector2(reach, -spread),
				lamp + Vector2(reach, spread), lamp + Vector2(0, 0.8)]), Color(LAMP, 0.28 * alpha))
	_canvas.draw_circle(lamp, 2.2, Color(LAMP, 0.35 * alpha))
	_canvas.draw_rect(Rect2(lamp - Vector2(1.5, 1.0), Vector2(3.0, 2.0)), Color(LAMP, alpha))


## Fireflies blinking over the fields, fixed to the scenery like the props.
func _draw_fireflies(_buddy: Buddy, floor_y: float, left: float, width: float) -> void:
	var t := _time
	for slot in range(floori(left / 7.0), floori((left + width) / 7.0) + 1):
		var roll := _hash(slot, "firefly")
		if roll % 3 or caught_fireflies.has(slot):
			continue
		var x := slot * 7.0 + (roll / 3) % 7 - left + sin(t * 0.7 + slot) * 1.5
		var y := floor_y - 5.0 - (roll / 21) % 12 + sin(t * 1.1 + slot * 2.0) * 1.0
		var glow := clampf(sin(t * 2.0 + slot * 1.7) * 2.0 - 0.6, 0.0, 1.0) * _fade(x, width) * (_dark - 0.5) * 2.0
		if glow > 0.0:
			_canvas.draw_rect(Rect2(snappedf(x, 0.5), snappedf(y, 0.5), 0.5, 0.5), Color(FIREFLY, glow))
			_canvas.draw_circle(Vector2(x + 0.25, y + 0.25), 1.2, Color(FIREFLY, glow * 0.25))
			if glow > FireflyJar.LIT:
				fireflies.append({slot = slot, at = Vector2(x + 0.25, y + 0.25)})


## Shells washed up along the verge on the coasts (Seashells), to pick up.
func _draw_shells(region: String, floor_y: float, left: float, width: float) -> void:
	var step := Seashells.SLOT
	for slot in range(floori(left / step) - 1, floori((left + width) / step) + 2):
		var roll := Seashells.roll(slot, region)
		if roll % Seashells.ONE_IN or picked_shells.has(slot):
			continue
		var id := Seashells.pick(region, roll / Seashells.ONE_IN)
		if id == "":
			continue
		var world := slot * step + (roll / 7) % int(step - 4.0) + 2.0
		if region == "keys" and is_bridge(world):
			continue  # nothing washes up on a bridge
		var x := world - left
		var alpha := _fade(x, width)
		if alpha <= 0.05:
			continue
		var at := Vector2(snappedf(x, 0.5), floor_y - 2.5)
		var w := Seashells.art_size(id).x * Seashells.PX
		_canvas.draw_rect(Rect2(at.x - w * 0.45, at.y - 0.5, w * 0.9, 0.75), Color(0, 0, 0, 0.18 * alpha))
		Seashells.draw(_canvas, id, at, Seashells.PX, _lit(Color.WHITE, alpha))
		shells.append({slot = slot, id = id, at = at})


## Now and then, a pair of eyes in the dark at the roadside: they look out
## for a few seconds, blink, and are gone.
func _draw_eyes(floor_y: float, left: float, width: float) -> void:
	for slot in range(floori(left / 40.0), floori((left + width) / 40.0) + 1):
		var roll := _hash(slot, "eyes")
		if roll % 3:
			continue
		var cycle := 9.0 + (roll / 3) % 7
		var phase := fmod(_time + float((roll / 21) % 97), cycle)
		if phase > 3.0 or absf(phase - 1.6) < 0.12:  # gone, or blinking
			continue
		var x := slot * 40.0 + (roll / 7) % 30 - left
		var y := floor_y - 4.5 - (roll / 11) % 3
		var glow := minf(minf(phase, 3.0 - phase) * 2.0, 1.0) * _fade(x, width) * (_dark - 0.6) / 0.4
		for eye in [0.0, 1.5]:
			_canvas.draw_rect(Rect2(snappedf(x + eye, 0.5), snappedf(y, 0.5), 0.5, 0.5), Color(EYESHINE, glow))
		_canvas.draw_circle(Vector2(x + 1.0, y + 0.25), 1.8, Color(EYESHINE, 0.12 * glow))


## Autumn leaves fluttering down across the road, `amount` of them (1 at the
## peak). Each falls, swaying, from the top of the window to the road and
## starts again, so the same few make a steady fall.
func _draw_leaves(floor_y: float, left: float, width: float, amount: float, colors := LEAF_COLORS) -> void:
	var t := _time
	for slot in range(floori((left - 10.0) / 4.0), floori((left + width + 10.0) / 4.0) + 1):
		var roll := _hash(slot, "leaf")
		if roll % 100 >= int(amount * 70.0):
			continue
		var fall_time := 6.0 + (roll / 100) % 5
		var phase := fposmod(t / fall_time + float((roll / 7) % 97) / 97.0, 1.0)
		var y := phase * (floor_y - 1.0)
		var x := slot * 4.0 + (roll / 13) % 4 - left + sin(t * 1.6 + slot) * 2.5 - phase * 8.0
		var alpha := _fade(x, width) * clampf((1.0 - phase) * 6.0, 0.0, 1.0)
		if alpha <= 0.0:
			continue
		var color: Color = colors[(roll / 17) % colors.size()]
		var flip := sin(t * 3.0 + slot * 1.3) > 0.0  # tumbling: wide, then edge-on
		_canvas.draw_rect(Rect2(snappedf(x, 0.5), snappedf(y, 0.5), 1.5 if flip else 0.5, 1.0),
				_lit(color, alpha))
		if flip:
			_canvas.draw_rect(Rect2(snappedf(x, 0.5) + 0.5, snappedf(y, 0.5) + 1.0, 0.5, 0.5), _lit(color.darkened(0.3), alpha))


## Whether trees blossom by the road in `region` in the spring (so petals
## drift across it): where the trees change with the seasons, or there are
## cherry trees.
static func blossoms(region: String) -> bool:
	if region in EVERGREEN:
		return false
	var weights: Dictionary = REGIONS.get(region, {})
	return weights.keys().any(func(name): return name in SEASONAL or name == "cherry_tree")


## Banks of fog drifting slowly across the road, thicker near the ground.
func _draw_fog(_buddy: Buddy, floor_y: float, left: float, width: float, amount: float) -> void:
	var t := _time
	var color := _lit(FOG, 1.0)
	for i in int(width):
		var x := float(i)
		var world := left + x + t * 1.5
		var bank := 0.5 + 0.5 * sin(world * 0.09) * sin(world * 0.031 + 1.0)
		var alpha := amount * bank * _fade(x, width) * 0.55
		if alpha < 0.03:
			continue
		var height := 6.0 + 5.0 * bank
		_canvas.draw_rect(Rect2(x, floor_y - height, 1.0, height - 1.0), Color(color, alpha * 0.6))
		_canvas.draw_rect(Rect2(x, floor_y - height * 0.5, 1.0, height * 0.5 - 1.0), Color(color, alpha * 0.5))


## The far bank of the river: grass along the top, then earth.
func _draw_bank(floor_y: float, left: float, width: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var top := floor_y - 3.0
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width)
		if alpha <= 0.0:
			continue
		var tuft := _hash(floori((left + x) * Buddy.ART_RES), "bank")
		var grass := SNOWFLAKE if _weather == "snow" else BANK_GRASS
		_canvas.draw_rect(Rect2(x, top - (px if tuft % 4 == 0 else 0.0), px, px * 2), _lit(grass, alpha))
		_canvas.draw_rect(Rect2(x, top + px * 2, px, px * 3), _lit(BANK_EARTH, alpha))
		if tuft % 7 == 0:
			_canvas.draw_rect(Rect2(x, top + px * 3, px, px), _lit(BANK_STONE, alpha))
		_canvas.draw_rect(Rect2(x, top + px * 5, px, px), _lit(BANK_EARTH.darkened(0.35), alpha))


func _draw_road(_buddy: Buddy, floor_y: float, left: float, width: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var top := floor_y - 3.0
	var phase := fposmod(left, 6.0)
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width)
		if alpha <= 0.0:
			continue
		_canvas.draw_rect(Rect2(x, top, px, px), _lit(ROAD_EDGE, alpha))
		_canvas.draw_rect(Rect2(x, top + px, px, px * 4), _lit(ASPHALT, alpha))
		if fposmod(x + phase, 6.0) < 3.0:
			_canvas.draw_rect(Rect2(x, top + px * 2.0, px, px), _lit(LINE, alpha))
		_canvas.draw_rect(Rect2(x, top + px * 5, px, px), _lit(ASPHALT_DARK, alpha))
		# Grit in the asphalt and gravel on the shoulder, fixed to the road.
		var grit := _hash(floori((left + x) * Buddy.ART_RES), "grit")
		if grit % 5 == 0:
			_canvas.draw_rect(Rect2(x, top + px * (3 + grit / 5 % 2), px, px), _lit(ASPHALT_LIGHT, alpha))
		if grit % 3 == 0:
			_canvas.draw_rect(Rect2(x, top - px, px, px), _lit(GRAVEL, alpha * 0.8))


## Railway track for the steam engine: a bed of ballast, wooden ties going
## by, and the two rails (seen from the side, as one) along the top.
func _draw_rails(floor_y: float, left: float, width: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var top := floor_y - 3.0
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width)
		if alpha <= 0.0:
			continue
		var world := floori((left + x) * Buddy.ART_RES)
		var grit := _hash(world, "ballast")
		_canvas.draw_rect(Rect2(x, top + px * 2, px, px * 4), _lit(BALLAST_LIGHT if grit % 3 == 0 else BALLAST, alpha))
		if posmod(world, 8) < 3:
			_canvas.draw_rect(Rect2(x, top + px * 1, px, px * 2), _lit(TIE, alpha))
		_canvas.draw_rect(Rect2(x, top, px, px), _lit(RAIL_SHINE, alpha))
		_canvas.draw_rect(Rect2(x, top + px, px, px), _lit(RAIL, alpha))


## Whether the road at world x (art px) is on a bridge over the sea rather
## than on an island, on the Keys: about three stretches in four.
static func is_bridge(world_x: float) -> bool:
	return _hash(floori(world_x / BRIDGE_SPAN), "bridge") % 4 != 0


## How far world x is from the nearest island, in art px (0 on an island).
static func _to_island(world_x: float) -> float:
	if not is_bridge(world_x):
		return 0.0
	var span := floorf(world_x / BRIDGE_SPAN)
	var into := world_x - span * BRIDGE_SPAN
	var back := INF if is_bridge((span - 1.0) * BRIDGE_SPAN) else into
	var ahead := INF if is_bridge((span + 1.0) * BRIDGE_SPAN) else BRIDGE_SPAN - into
	return minf(back, ahead)


## The sea behind the bridges, with waves and glints drifting by, and each
## island's beach sloping down into it.
func _draw_sea(floor_y: float, left: float, width: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var road_top := floor_y - 3.0
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width)
		if alpha <= 0.0:
			continue
		var world := left + x
		var shore := _to_island(world)
		if shore <= 0.0:
			continue
		var top := road_top - SEA_HEIGHT + snappedf(sin(world * 0.45 + _time * 2.0) * 0.5, px)
		_canvas.draw_rect(Rect2(x, top, px, px), _lit(SEA_FOAM, alpha * 0.9))
		_canvas.draw_rect(Rect2(x, top + px, px, px * 2), _lit(SEA_LIGHT, alpha))
		_canvas.draw_rect(Rect2(x, top + px * 3, px, road_top - top - px * 3), _lit(SEA, alpha))
		var glint := int(world * Buddy.ART_RES + _time * 5.0) % 29
		if glint == 0:
			_canvas.draw_rect(Rect2(x, top + px * 6, px * 2, px), _lit(SEA_LIGHT, alpha))
		elif glint == 13:
			_canvas.draw_rect(Rect2(x, top + px * 9, px * 3, px), _lit(SEA_DARK, alpha))
		# The island's beach, sloping down into the sea.
		if shore < SHORE:
			var sand := snappedf((SEA_HEIGHT + 0.5) * (1.0 - shore / SHORE), px)
			if sand > 0.0:
				_canvas.draw_rect(Rect2(x, road_top - sand, px, sand), _lit(SAND, alpha))
				_canvas.draw_rect(Rect2(x, road_top - sand, px, px), _lit(SAND_DARK, alpha))


## A low concrete wall along the bridges, with the odd gap for the sea to show.
func _draw_parapet(floor_y: float, left: float, width: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var top := floor_y - 3.0 - px * 3
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width)
		var world := left + x
		if alpha <= 0.0 or _to_island(world) < 2.0:
			continue
		var post := fposmod(world, 5.0) < 0.5
		_canvas.draw_rect(Rect2(x, top, px, px), _lit(CONCRETE_DARK if post else CONCRETE, alpha))
		_canvas.draw_rect(Rect2(x, top + px, px, px * 2), _lit(CONCRETE_DARK if post else CONCRETE.darkened(0.12), alpha))


static func _fade(x: float, width: float) -> float:
	return clampf(minf(x, width - x) / FADE, 0.0, 1.0)


## A stable pseudo-random number for a slot of road.
static func _hash(slot: int, region: String) -> int:
	return absi(hash(str(slot) + region))


## Snow lying on the road's edge and the verge, with the odd drift.
func _draw_snow_cover(floor_y: float, width: float) -> void:
	var px := 1.0 / Buddy.ART_RES
	var top := floor_y - 3.0
	for i in int(width * Buddy.ART_RES):
		var x := i * px
		var alpha := _fade(x, width)
		if alpha <= 0.0:
			continue
		var drift := _hash(floori((_left + x) * Buddy.ART_RES / 3.0), "drift") % 4
		var height := px * (1 + (1 if drift == 0 else 0))
		_canvas.draw_rect(Rect2(x, top - height, px, height + px), _lit(SNOWFLAKE, alpha * 0.95))


## Hot air wavering over the road: faint light ripples drifting up.
func _draw_shimmer(floor_y: float, left: float, width: float, region := "desert") -> void:
	var t := _time
	for row in 4:
		var y := floor_y - 4.0 - row * 1.5 - fposmod(t * 1.2, 1.5)
		for i in int(width):
			var x := float(i)
			var wave := sin((left + x) * 0.5 + t * 3.0 + row * 1.7)
			var alpha := clampf(wave - 0.2, 0.0, 1.0) * 0.6 * _fade(x, width) * (1.0 - row / 4.0)
			if alpha > 0.01:
				_canvas.draw_rect(Rect2(x, y + snappedf(wave * 0.5, 0.5), 1.0, 0.5), Color(SHIMMER, alpha))
	# A dust devil wandering across now and then, a thin spinning column of sand.
	if region not in ["desert", "redrock"]:
		return
	var travel := fposmod(t * 4.0 + 20.0, width + 150.0) - 20.0
	if travel < width + 20.0:
		for k in 22:
			var h := k * 0.75
			var spin := t * 7.0 + k * 0.6
			var x := travel + sin(spin) * (0.8 + k * 0.13) + sin(t * 0.8) * 3.0
			var y := floor_y - 3.0 - h
			var alpha := 0.85 * _fade(x, width) * (1.0 - k / 30.0) * (0.65 + 0.35 * cos(spin))
			_canvas.draw_rect(Rect2(snappedf(x, 0.5), snappedf(y, 0.5), 1.0, 0.5), _lit(DUST, alpha))


## Rain or snow falling in front of everything, over the whole window.
## Drawn on the buddy (in window art pixels), after the vehicle.
func draw_front(canvas: CanvasItem, buddy: Buddy) -> void:
	if _weather not in ["rain", "storm", "snow"]:
		return
	var width := Buddy.ART_SIZE.x
	var bottom := minf(buddy.floor_y() - 2.5, Buddy.ART_SIZE.y)
	var t := buddy.anim_time
	var light := daylight(hour())
	var count := int(width * bottom / ({rain = 55.0, storm = 30.0}.get(_weather, 40.0)))
	for k in count:
		var seed := float(_hash(k, _weather) % 10000)
		if _weather != "snow":
			var fall := 85.0 + fmod(seed, 25.0)
			var y := fposmod(seed * 0.37 + t * fall, bottom + 12.0) - 8.0
			var x := fposmod(seed * 1.31 - t * 14.0 - _shown_drift * 0.3 + y * 0.18, width)
			var alpha := 0.45 * _fade(x, width)
			canvas.draw_line(Vector2(x, y), Vector2(x - 0.7, y + 3.5), Color(RAIN * light, alpha), 0.5)
			if y > bottom - 4.0:  # a splash on the road
				canvas.draw_rect(Rect2(snappedf(x, 0.5) - 0.5, bottom - 0.5, 1.5, 0.5), Color(RAIN * light, alpha))
		else:
			var fall := 9.0 + fmod(seed, 7.0)
			var y := fposmod(seed * 0.53 + t * fall, bottom + 4.0) - 2.0
			var x := fposmod(seed * 1.17 + sin(t * 1.3 + seed) * 2.0 - _shown_drift * 0.3, width)
			var size := 1.0 if int(seed) % 3 else 0.5
			canvas.draw_rect(Rect2(snappedf(x, 0.5), snappedf(y, 0.5), size, size),
					Color(SNOWFLAKE * light, _fade(x, width)))


## How bright the lightning is now, 0 to 1: a strike every few seconds, each
## a quick double flash.
func _lightning() -> float:
	var beat := floori(_time / STRIKE_EVERY)
	var into := _time - beat * STRIKE_EVERY - float(_hash(beat, "bolt") % 500) / 100.0
	if into < 0.0 or into > 0.45:
		return 0.0
	return 1.0 if into < 0.08 or (into > 0.18 and into < 0.24) else maxf(0.0, 0.4 - into)


## A fork of lightning far off behind the props, while it flashes. (The
## window is see-through, so rather than flashing the whole window, the flash
## lights up the scenery.)
func _draw_bolt(floor_y: float, width: float) -> void:
	var flash := _lightning()
	if flash <= 0.0:
		return
	var beat := floori(_time / STRIKE_EVERY)
	if beat != _thunder_beat:
		_thunder_beat = beat
		if _hash(beat, "thunder") % THUNDER_EVERY == 0:
			Sfx.play("thunder")
	var x := 10.0 + float(_hash(beat, "where") % maxi(1, int(width - 20.0)))
	var y := maxf(0.0, floor_y - 60.0)
	var points := PackedVector2Array([Vector2(x, y)])
	var k := 0
	while y < floor_y - 6.0:
		k += 1
		y += 3.0 + float(_hash(beat * 17 + k, "zig") % 4)
		x += float(_hash(beat * 31 + k, "zag") % 5) - 2.0
		points.append(Vector2(x, minf(y, floor_y - 6.0)))
	_canvas.draw_polyline(points, Color(LIGHTNING, 0.9 * flash), 0.5)

