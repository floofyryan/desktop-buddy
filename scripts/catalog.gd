class_name Catalog
## Everything that can be unlocked. Prices are in coins: 1 keystroke = 1 coin.
##
## To add an item, add an entry here (and its art in art/). Item ids must be
## unique across all slots. Items with price 0 are owned from the start.

const VEHICLES := [
	{id = "feet", name = "On Foot", price = 0},
	{id = "car", name = "Little Car", price = 3000},
]

const HATS := [
	{id = "hat_none", name = "No Hat", price = 0, texture = ""},
	{id = "hat_cap", name = "Red Cap", price = 500, texture = "res://art/hat_cap.png"},
	{id = "hat_helmet", name = "Racing Helmet", price = 1500, texture = "res://art/hat_helmet.png"},
	{id = "hat_wizard", name = "Wizard Hat", price = 4000, texture = "res://art/hat_wizard.png"},
	{id = "hat_crown", name = "Crown", price = 10000, texture = "res://art/hat_crown.png"},
]

## The default jumpsuit is part of the pilot sprite; the others are drawn over it.
const SUITS := [
	{id = "suit_jumpsuit", name = "Blue Jumpsuit", price = 0, texture = ""},
	{id = "suit_racer", name = "Racing Suit", price = 1000, texture = "res://art/suit_racer.png"},
	{id = "suit_tux", name = "Tuxedo", price = 2500, texture = "res://art/suit_tux.png"},
	{id = "suit_astro", name = "Space Suit", price = 5000, texture = "res://art/suit_astro.png"},
]

const PAINTS := [
	{id = "paint_red", name = "Cherry Red", price = 0, color = "d8343b"},
	{id = "paint_blue", name = "Ocean Blue", price = 300, color = "3b6fd8"},
	{id = "paint_green", name = "Lime Green", price = 300, color = "5cc45a"},
	{id = "paint_pink", name = "Bubblegum", price = 800, color = "f27ab8"},
	{id = "paint_yellow", name = "Taxi Yellow", price = 600, color = "f5c542"},
	{id = "paint_black", name = "Midnight", price = 1200, color = "3a3a4a"},
]

## Level 0 comes with the car. Speeds are in screen pixels per second.
const ENGINE_LEVELS := [
	{name = "Stock Engine", price = 0, speed = 80.0},
	{name = "Tuned Engine", price = 2000, speed = 120.0},
	{name = "Turbo Engine", price = 6000, speed = 170.0},
]

const SLOTS := {
	"vehicle": VEHICLES,
	"hat": HATS,
	"suit": SUITS,
	"paint": PAINTS,
}

const DEFAULT_LOADOUT := {
	"vehicle": "feet",
	"hat": "hat_none",
	"suit": "suit_jumpsuit",
	"paint": "paint_red",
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
