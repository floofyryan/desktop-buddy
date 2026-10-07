class_name Catalog
## Everything that can be unlocked. Prices are in coins: 1 keystroke = 1 coin.
##
## To add an item, add an entry here (and its art in art/). Item ids must be
## unique across all slots.
##   price 0   owned from the start
##   price -1  can't be bought; it's the reward for an achievement below

const VEHICLES := [
	{id = "feet", name = "On Foot", price = 0, script = "res://scripts/vehicles/on_foot.gd",
		desc = "Walks along the taskbar."},
	{id = "car", name = "Little Car", price = 3000, script = "res://scripts/vehicles/car.gd",
		desc = "Drives along the taskbar. Honk with a double-click."},
	{id = "boat", name = "Sailboat", price = 8000, script = "res://scripts/vehicles/boat.gd",
		desc = "Sails its own little sea."},
	{id = "plane", name = "Prop Plane", price = 20000, script = "res://scripts/vehicles/plane.gd",
		desc = "Takes off, flies laps of your screen and does loops."},
	{id = "carpet", name = "Magic Carpet", price = 35000, script = "res://scripts/vehicles/carpet.gd",
		desc = "Glides and swoops on a trail of sparkles."},
	{id = "spaceship", name = "Flying Saucer", price = 50000, script = "res://scripts/vehicles/spaceship.gd",
		desc = "Hovers anywhere and visits your mouse. Double-click to warp."},
	{id = "dragon", name = "Dragon", price = 100000, script = "res://scripts/vehicles/dragon.gd",
		desc = "Flaps around and breathes fire when you type fast."},
]

const HATS := [
	{id = "hat_none", name = "No Hat", price = 0, texture = ""},
	{id = "hat_cap", name = "Red Cap", price = 500, texture = "res://art/hat_cap.png"},
	{id = "hat_beanie", name = "Beanie", price = 800, texture = "res://art/hat_beanie.png"},
	{id = "hat_helmet", name = "Racing Helmet", price = 1500, texture = "res://art/hat_helmet.png"},
	{id = "hat_pirate", name = "Pirate Hat", price = 2500, texture = "res://art/hat_pirate.png"},
	{id = "hat_tophat", name = "Top Hat", price = 3000, texture = "res://art/hat_tophat.png"},
	{id = "hat_wizard", name = "Wizard Hat", price = 4000, texture = "res://art/hat_wizard.png"},
	{id = "hat_crown", name = "Crown", price = 10000, texture = "res://art/hat_crown.png"},
	{id = "hat_gold", name = "Golden Helmet", price = -1, texture = "res://art/hat_gold.png"},
	{id = "hat_flowers", name = "Flower Crown", price = -1, texture = "res://art/hat_flowers.png"},
]

## The default jumpsuit is part of the pilot sprite; the others are drawn over it.
const SUITS := [
	{id = "suit_jumpsuit", name = "Blue Jumpsuit", price = 0, texture = ""},
	{id = "suit_racer", name = "Racing Suit", price = 1000, texture = "res://art/suit_racer.png"},
	{id = "suit_aviator", name = "Aviator Jacket", price = 2000, texture = "res://art/suit_aviator.png"},
	{id = "suit_tux", name = "Tuxedo", price = 2500, texture = "res://art/suit_tux.png"},
	{id = "suit_knight", name = "Knight Armour", price = 4000, texture = "res://art/suit_knight.png"},
	{id = "suit_astro", name = "Space Suit", price = 5000, texture = "res://art/suit_astro.png"},
	{id = "suit_royal", name = "Royal Robe", price = -1, texture = "res://art/suit_royal.png"},
]

## Accessories. "behind" ones are drawn behind the pilot.
const EXTRAS := [
	{id = "extra_none", name = "Nothing", price = 0, texture = ""},
	{id = "extra_shades", name = "Sunglasses", price = 800, texture = "res://art/extra_shades.png"},
	{id = "extra_scarf", name = "Scarf", price = 1200, texture = "res://art/extra_scarf.png"},
	{id = "extra_goggles", name = "Aviator Goggles", price = 1500, texture = "res://art/extra_goggles.png"},
	{id = "extra_cape", name = "Cape", price = -1, texture = "res://art/extra_cape.png", behind = true},
]

## Paint applies to whichever vehicle you're using. "rainbow" cycles colours.
const PAINTS := [
	{id = "paint_red", name = "Cherry Red", price = 0, color = "d8343b"},
	{id = "paint_blue", name = "Ocean Blue", price = 300, color = "3b6fd8"},
	{id = "paint_green", name = "Lime Green", price = 300, color = "5cc45a"},
	{id = "paint_yellow", name = "Taxi Yellow", price = 600, color = "f5c542"},
	{id = "paint_pink", name = "Bubblegum", price = 800, color = "f27ab8"},
	{id = "paint_silver", name = "Silver", price = 1000, color = "b8bcc8"},
	{id = "paint_black", name = "Midnight", price = 1200, color = "3a3a4a"},
	{id = "paint_gold", name = "Solid Gold", price = -1, color = "e8b923"},
	{id = "paint_rainbow", name = "Rainbow", price = -1, color = "rainbow"},
]

## Drawn on the car only.
const DECALS := [
	{id = "decal_none", name = "No Decal", price = 0, texture = ""},
	{id = "decal_stripes", name = "Racing Stripe", price = 400, texture = "res://art/vehicles/decal_stripes.png"},
	{id = "decal_number", name = "Lucky Number 7", price = 600, texture = "res://art/vehicles/decal_number.png"},
	{id = "decal_flames", name = "Hot Flames", price = -1, texture = "res://art/vehicles/decal_flames.png"},
]

## Speeds up every vehicle. Level 0 is what you start with.
const ENGINE_LEVELS := [
	{name = "Stock Engine", price = 0, multiplier = 1.0},
	{name = "Tuned Engine", price = 2000, multiplier = 1.4},
	{name = "Turbo Engine", price = 6000, multiplier = 1.9},
	{name = "Rocket Engine", price = 20000, multiplier = 2.5},
]

## stat is one of: total_keys, best_day, streak, max_combo, throws, pets, items_owned, vehicles_owned.
## A goal of -1 means "all of them" (only for vehicles_owned).
## Rewards are either coins or an item (one of the price -1 items above).
const ACHIEVEMENTS := [
	{id = "keys_100", name = "Warming Up", desc = "Type 100 keys", stat = "total_keys", goal = 100, coins = 100},
	{id = "keys_1k", name = "Keyboard Warrior", desc = "Type 1,000 keys", stat = "total_keys", goal = 1000, coins = 250},
	{id = "keys_10k", name = "Typist", desc = "Type 10,000 keys", stat = "total_keys", goal = 10000, coins = 1000},
	{id = "keys_100k", name = "Wordsmith", desc = "Type 100,000 keys", stat = "total_keys", goal = 100000, item = "hat_gold"},
	{id = "keys_1m", name = "Legend", desc = "Type 1,000,000 keys", stat = "total_keys", goal = 1000000, item = "paint_gold"},
	{id = "day_10k", name = "Marathon", desc = "Type 10,000 keys in one day", stat = "best_day", goal = 10000, item = "extra_cape"},
	{id = "streak_3", name = "Habit", desc = "Type 500+ keys a day, 3 days in a row", stat = "streak", goal = 3, coins = 1500},
	{id = "streak_7", name = "Dedicated", desc = "Type 500+ keys a day, 7 days in a row", stat = "streak", goal = 7, item = "paint_rainbow"},
	{id = "combo_2", name = "On Fire", desc = "Reach a x2 typing combo", stat = "max_combo", goal = 2, item = "decal_flames"},
	{id = "pets_50", name = "Best Friends", desc = "Pet your buddy 50 times", stat = "pets", goal = 50, item = "hat_flowers"},
	{id = "throws_25", name = "Frequent Flyer", desc = "Throw your buddy 25 times", stat = "throws", goal = 25, coins = 500},
	{id = "items_15", name = "Collector", desc = "Unlock 15 items", stat = "items_owned", goal = 15, coins = 5000},
	{id = "all_vehicles", name = "Full Garage", desc = "Own every vehicle", stat = "vehicles_owned", goal = -1, item = "suit_royal"},
]

const SLOTS := {
	"vehicle": VEHICLES,
	"hat": HATS,
	"suit": SUITS,
	"extra": EXTRAS,
	"paint": PAINTS,
	"decal": DECALS,
}

const DEFAULT_LOADOUT := {
	"vehicle": "feet",
	"hat": "hat_none",
	"suit": "suit_jumpsuit",
	"extra": "extra_none",
	"paint": "paint_red",
	"decal": "decal_none",
}


static func find(slot: String, id: String) -> Dictionary:
	for item in SLOTS[slot]:
		if item.id == id:
			return item
	return {}


static func find_any(id: String) -> Dictionary:
	for slot in SLOTS:
		var item := find(slot, id)
		if not item.is_empty():
			return item
	return {}


static func slot_of(id: String) -> String:
	for slot in SLOTS:
		if not find(slot, id).is_empty():
			return slot
	return ""


static func goal_of(achievement: Dictionary) -> int:
	return VEHICLES.size() if achievement.goal < 0 else achievement.goal


## The achievement that unlocks a reward-only item.
static func achievement_for(item_id: String) -> Dictionary:
	for ach in ACHIEVEMENTS:
		if ach.get("item", "") == item_id:
			return ach
	return {}
