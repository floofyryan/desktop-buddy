class_name Catalog
## Everything that can be unlocked.
##
## A vehicle's `feet` is how far one key moves you along the road trip. The
## best vehicle you've unlocked sets your stride, whichever one you ride.
##
## To add an item, add an entry here (and its art in art/), then make it a
## reward: at a stop on the road trip (scripts/route.gd) or for an achievement
## below. Items with `free = true` are owned from the start. Item ids must be
## unique across all slots.

const VEHICLES := [
	{id = "feet", name = "On Foot", free = true, feet = 2.5, script = "res://scripts/vehicles/on_foot.gd",
		desc = "Walks along the taskbar."},
	{id = "skateboard", name = "Skateboard", feet = 4.0, script = "res://scripts/vehicles/skateboard.gd",
		desc = "Rolls along the taskbar. Double-click for an ollie."},
	{id = "bike", name = "Bicycle", feet = 6.0, script = "res://scripts/vehicles/bike.gd",
		desc = "Pedals along the taskbar. Double-click to ring the bell."},
	{id = "car", name = "Little Car", feet = 10.0, script = "res://scripts/vehicles/car.gd",
		desc = "Drives along the taskbar. Honk with a double-click."},
	{id = "boat", name = "Sailboat", feet = 12.0, script = "res://scripts/vehicles/boat.gd",
		desc = "Sails its own little sea."},
	{id = "surfboard", name = "Surfboard", feet = 15.0, script = "res://scripts/vehicles/surfboard.gd",
		desc = "Rides its own wave along the taskbar. Double-click to hop."},
	{id = "steamer", name = "Paddle Steamer", feet = 18.0, script = "res://scripts/vehicles/steamer.gd",
		desc = "Churns down its own little river, smoke puffing. Double-click for the whistle."},
	{id = "plane", name = "Prop Plane", feet = 20.0, script = "res://scripts/vehicles/plane.gd",
		desc = "Takes off, flies laps of your screen and does loops."},
	{id = "carpet", name = "Magic Carpet", feet = 25.0, script = "res://scripts/vehicles/carpet.gd",
		desc = "Glides and swoops on a trail of sparkles."},
	{id = "snowmobile", name = "Snowmobile", feet = 30.0, script = "res://scripts/vehicles/snowmobile.gd",
		desc = "Zips along the taskbar throwing up snow. Double-click to rev."},
	{id = "spaceship", name = "Flying Saucer", feet = 35.0, script = "res://scripts/vehicles/spaceship.gd",
		desc = "Hovers anywhere and visits your mouse. Double-click to warp."},
	{id = "airboat", name = "Airboat", feet = 28.0, script = "res://scripts/vehicles/airboat.gd",
		desc = "Skims across its own little swamp, its big fan roaring. Double-click to spin round."},
	{id = "offroad", name = "Off-Roader", feet = 32.0, script = "res://scripts/vehicles/offroad.gd",
		desc = "Bounces along the taskbar kicking up red dust. Double-click to hop a rock."},
	{id = "lobsterboat", name = "Lobster Boat", feet = 36.0, script = "res://scripts/vehicles/lobsterboat.gd",
		desc = "Chugs across its own little harbour with traps stacked on deck. Double-click to toss out a buoy."},
	{id = "train", name = "Steam Engine", feet = 40.0, script = "res://scripts/vehicles/train.gd",
		desc = "A little narrow-gauge engine that lays its own track along the taskbar. Double-click for the whistle."},
	{id = "ferry", name = "Car Ferry", feet = 44.0, script = "res://scripts/vehicles/ferry.gd",
		desc = "A green-and-white car ferry, cars parked on deck, crossing its own little sound. Double-click for the horn."},
	{id = "tube", name = "River Tube", feet = 46.0, script = "res://scripts/vehicles/tube.gd",
		desc = "Floats lazily down its own little river in a big black inner tube, a cooler bobbing along behind. Double-click to splash."},
	{id = "freighter", name = "Lake Freighter", feet = 48.0, script = "res://scripts/vehicles/freighter.gd",
		desc = "A long Great Lakes ore boat, pilothouse up front and engines at the back, on its own little lake. Double-click for the whistle."},
	{id = "horse", name = "Horse", feet = 47.0, script = "res://scripts/vehicles/horse.gd",
		desc = "A trusty bay horse in a western saddle, trotting the trail through Big Sky Country. Double-click to rear up and whinny."},
	{id = "wagon", name = "Covered Wagon", feet = 49.0, script = "res://scripts/vehicles/wagon.gd",
		desc = "A prairie schooner with a white canvas top, pulled by a patient ox along the old trail. Double-click to crack on."},
	{id = "balloon", name = "Hot Air Balloon", feet = 22.0, script = "res://scripts/vehicles/balloon.gd",
		desc = "Drifts on the breeze and floats over to visit your mouse. Double-click to fire the burner."},
	{id = "dragon", name = "Dragon", feet = 50.0, script = "res://scripts/vehicles/dragon.gd",
		desc = "Flaps around and breathes fire when you type fast."},
]

const HATS := [
	{id = "hat_none", name = "No Hat", free = true, texture = ""},
	{id = "hat_bucket", name = "Safari Hat", free = true, texture = "res://art/hat_bucket.png"},
	{id = "hat_bow", name = "Hair Bow", free = true, texture = "res://art/hat_bow.png", perch = true},
	{id = "hat_cap", name = "Red Cap", texture = "res://art/hat_cap.png"},
	{id = "hat_beanie", name = "Beanie", texture = "res://art/hat_beanie.png"},
	{id = "hat_helmet", name = "Racing Helmet", texture = "res://art/hat_helmet.png"},
	{id = "hat_pirate", name = "Pirate Hat", texture = "res://art/hat_pirate.png"},
	{id = "hat_tophat", name = "Top Hat", texture = "res://art/hat_tophat.png"},
	{id = "hat_cowboy", name = "Cowboy Hat", texture = "res://art/hat_cowboy.png"},
	{id = "hat_wizard", name = "Wizard Hat", texture = "res://art/hat_wizard.png"},
	{id = "hat_crown", name = "Crown", texture = "res://art/hat_crown.png", perch = true},
	{id = "hat_gold", name = "Golden Helmet", texture = "res://art/hat_gold.png"},
	{id = "hat_flowers", name = "Flower Crown", texture = "res://art/hat_flowers.png", perch = true},
	{id = "hat_visor", name = "Sun Visor", texture = "res://art/hat_visor.png", perch = true},
	{id = "hat_sailor", name = "Sailor Cap", texture = "res://art/hat_sailor.png"},
	{id = "hat_ranger", name = "Ranger Hat", texture = "res://art/hat_ranger.png"},
	{id = "hat_fisher", name = "Rain Hat", texture = "res://art/hat_fisher.png"},
	{id = "hat_trapper", name = "Trapper Hat", texture = "res://art/hat_trapper.png"},
	{id = "hat_boater", name = "Straw Boater", texture = "res://art/hat_boater.png"},
	{id = "hat_captain", name = "Riverboat Captain", texture = "res://art/hat_captain.png"},
	{id = "hat_fedora", name = "Fedora", texture = "res://art/hat_fedora.png"},
	{id = "hat_tricorn", name = "Tricorn Hat", texture = "res://art/hat_tricorn.png"},
	{id = "hat_earmuffs", name = "Earmuffs", texture = "res://art/hat_earmuffs.png"},
	{id = "hat_propeller", name = "Propeller Beanie", texture = "res://art/hat_propeller.png"},
	{id = "hat_miner", name = "Miner's Helmet", texture = "res://art/hat_miner.png"},
	{id = "hat_stars", name = "Star-Spangled Hat", texture = "res://art/hat_stars.png"},
	{id = "hat_parrot", name = "Parrot", texture = "res://art/hat_parrot.png", perch = true},
	{id = "hat_panama", name = "Panama Hat", texture = "res://art/hat_panama.png"},
	{id = "hat_sunhat", name = "Desert Sun Hat", texture = "res://art/hat_sunhat.png"},
	{id = "hat_bandana", name = "Bandana", texture = "res://art/hat_bandana.png"},
	{id = "hat_lobster", name = "Lobster", texture = "res://art/hat_lobster.png", perch = true},
	{id = "hat_puffin", name = "Puffin", texture = "res://art/hat_puffin.png", perch = true},
	{id = "hat_coonskin", name = "Coonskin Cap", texture = "res://art/hat_coonskin.png"},
	{id = "hat_strawhat", name = "Straw Hat", texture = "res://art/hat_strawhat.png"},
	{id = "hat_newsboy", name = "Newsboy Cap", texture = "res://art/hat_newsboy.png"},
	{id = "hat_ski", name = "Ski Hat", texture = "res://art/hat_ski.png"},
	{id = "hat_marmot", name = "Marmot", texture = "res://art/hat_marmot.png", perch = true},
	{id = "hat_bigfoot", name = "Bigfoot", texture = "res://art/hat_bigfoot.png", perch = true},
	{id = "hat_armadillo", name = "Armadillo", texture = "res://art/hat_armadillo.png", perch = true},
	{id = "hat_moose", name = "Moose Antlers", texture = "res://art/hat_moose.png", perch = true},
	{id = "hat_bonnet", name = "Sunbonnet", texture = "res://art/hat_bonnet.png"},
	{id = "hat_bison", name = "Bison Cap", texture = "res://art/hat_bison.png"},
]

## The default jumpsuit is part of the pilot sprite; the others are drawn over it.
## "tint" ones are drawn in greys and come in the clothes colour picked in the
## Garage (Look.CLOTHES_COLORS).
const SUITS := [
	{id = "suit_jumpsuit", name = "Blue Jumpsuit", free = true, texture = ""},
	{id = "suit_hoodie", name = "Hoodie", free = true, tint = true, texture = "res://art/suit_hoodie.png"},
	{id = "suit_sweater", name = "Striped Sweater", free = true, tint = true, texture = "res://art/suit_sweater.png"},
	{id = "suit_overalls", name = "Overalls", free = true, tint = true, texture = "res://art/suit_overalls.png"},
	{id = "suit_dress", name = "Dress", free = true, tint = true, texture = "res://art/suit_dress.png"},
	{id = "suit_varsity", name = "Varsity Jacket", free = true, tint = true, texture = "res://art/suit_varsity.png"},
	{id = "suit_cowboy", name = "Cowboy Vest", texture = "res://art/suit_cowboy.png"},
	{id = "suit_hawaii", name = "Hawaiian Shirt", texture = "res://art/suit_hawaii.png"},
	{id = "suit_racer", name = "Racing Suit", texture = "res://art/suit_racer.png"},
	{id = "suit_aviator", name = "Aviator Jacket", texture = "res://art/suit_aviator.png"},
	{id = "suit_tux", name = "Tuxedo", texture = "res://art/suit_tux.png"},
	{id = "suit_knight", name = "Knight Armour", texture = "res://art/suit_knight.png"},
	{id = "suit_astro", name = "Space Suit", texture = "res://art/suit_astro.png"},
	{id = "suit_royal", name = "Royal Robe", texture = "res://art/suit_royal.png"},
	{id = "suit_raincoat", name = "Raincoat", texture = "res://art/suit_raincoat.png"},
	{id = "suit_flannel", name = "Flannel Shirt", texture = "res://art/suit_flannel.png"},
	{id = "suit_parka", name = "Parka", texture = "res://art/suit_parka.png"},
	{id = "suit_bandleader", name = "Bandleader Jacket", texture = "res://art/suit_bandleader.png"},
	{id = "suit_peacoat", name = "Peacoat", texture = "res://art/suit_peacoat.png"},
	{id = "suit_denim", name = "Denim Jacket", texture = "res://art/suit_denim.png"},
	{id = "suit_lifeguard", name = "Lifeguard Top", texture = "res://art/suit_lifeguard.png"},
	{id = "suit_guayabera", name = "Guayabera", texture = "res://art/suit_guayabera.png"},
	{id = "suit_ranger", name = "Park Ranger Shirt", texture = "res://art/suit_ranger.png"},
	{id = "suit_poncho", name = "Desert Poncho", texture = "res://art/suit_poncho.png"},
	{id = "suit_cableknit", name = "Cable-Knit Sweater", texture = "res://art/suit_cableknit.png"},
	{id = "suit_bibs", name = "Fisherman's Bibs", texture = "res://art/suit_bibs.png"},
	{id = "suit_fleece", name = "Hiking Fleece", texture = "res://art/suit_fleece.png"},
	{id = "suit_rhinestone", name = "Rhinestone Suit", texture = "res://art/suit_rhinestone.png"},
	{id = "suit_puffer", name = "Puffer Jacket", texture = "res://art/suit_puffer.png"},
]

## Accessories. "behind" ones are drawn behind the pilot.
const EXTRAS := [
	{id = "extra_none", name = "Nothing", free = true, texture = ""},
	{id = "extra_bowtie", name = "Bow Tie", free = true, texture = "res://art/extra_bowtie.png"},
	{id = "extra_backpack", name = "Backpack", free = true, texture = "res://art/extra_backpack.png", behind = true},
	{id = "extra_shades", name = "Sunglasses", texture = "res://art/extra_shades.png"},
	{id = "extra_scarf", name = "Scarf", texture = "res://art/extra_scarf.png"},
	{id = "extra_goggles", name = "Aviator Goggles", texture = "res://art/extra_goggles.png"},
	{id = "extra_cape", name = "Cape", texture = "res://art/extra_cape.png", behind = true},
	{id = "extra_lei", name = "Flower Lei", texture = "res://art/extra_lei.png"},
	{id = "extra_camera", name = "Camera", texture = "res://art/extra_camera.png"},
	{id = "extra_binoculars", name = "Binoculars", texture = "res://art/extra_binoculars.png"},
	{id = "extra_rod", name = "Fishing Rod", texture = "res://art/extra_rod.png", behind = true},
	{id = "extra_beads", name = "Mardi Gras Beads", texture = "res://art/extra_beads.png"},
	{id = "extra_canteen", name = "Canteen", texture = "res://art/extra_canteen.png"},
	{id = "extra_lantern", name = "Lantern", texture = "res://art/extra_lantern.png"},
	{id = "extra_snorkel", name = "Snorkel", texture = "res://art/extra_snorkel.png"},
	{id = "extra_floatie", name = "Duck Float", texture = "res://art/extra_floatie.png"},
	{id = "extra_map", name = "Trail Map", texture = "res://art/extra_map.png"},
	{id = "extra_bolo", name = "Bolo Tie", texture = "res://art/extra_bolo.png"},
	{id = "extra_buoy", name = "Lobster Buoy", texture = "res://art/extra_buoy.png"},
	{id = "extra_blueberries", name = "Blueberry Pail", texture = "res://art/extra_blueberries.png"},
	{id = "extra_stick", name = "Walking Stick", texture = "res://art/extra_stick.png"},
	{id = "extra_banjo", name = "Banjo", texture = "res://art/extra_banjo.png", behind = true},
	{id = "extra_skis", name = "Skis", texture = "res://art/extra_skis.png", behind = true},
	{id = "extra_sandboard", name = "Sandboard", texture = "res://art/extra_sandboard.png", behind = true},
	{id = "extra_coffee", name = "Coffee Cup", texture = "res://art/extra_coffee.png"},
	{id = "extra_iceaxe", name = "Ice Axe", texture = "res://art/extra_iceaxe.png", behind = true},
	{id = "extra_peaches", name = "Peach Basket", texture = "res://art/extra_peaches.png"},
	{id = "extra_paddle", name = "Kayak Paddle", texture = "res://art/extra_paddle.png", behind = true},
	{id = "extra_fiddle", name = "Fiddle", texture = "res://art/extra_fiddle.png"},
	{id = "extra_lasso", name = "Lasso", texture = "res://art/extra_lasso.png"},
]

## Paint applies to whichever vehicle you're using. "rainbow" cycles colours.
const PAINTS := [
	{id = "paint_red", name = "Cherry Red", free = true, color = "d8343b"},
	{id = "paint_blue", name = "Ocean Blue", color = "3b6fd8"},
	{id = "paint_green", name = "Lime Green", color = "5cc45a"},
	{id = "paint_yellow", name = "Taxi Yellow", color = "f5c542"},
	{id = "paint_pink", name = "Bubblegum", color = "f27ab8"},
	{id = "paint_silver", name = "Silver", color = "b8bcc8"},
	{id = "paint_black", name = "Midnight", color = "3a3a4a"},
	{id = "paint_gold", name = "Solid Gold", color = "e8b923"},
	{id = "paint_atlas", name = "Road Atlas", color = "d9b26b"},
	{id = "paint_interstate", name = "Interstate Blue", color = "3a5f9e"},
	{id = "paint_mainstreet", name = "Main Street", color = "c96f4a"},
	{id = "paint_sunset", name = "Sunset Orange", color = "f28a3c"},
	{id = "paint_seafoam", name = "Seafoam", color = "8fd9bf"},
	{id = "paint_boardwalk", name = "Boardwalk Blue", color = "4fb3d9"},
	{id = "paint_golden_gate", name = "Golden Gate", color = "e8492a"},
	{id = "paint_fog", name = "Harbor Fog", color = "8f9fb0"},
	{id = "paint_redwood", name = "Redwood", color = "93412b"},
	{id = "paint_tidepool", name = "Tide Pool", color = "2a9d8f"},
	{id = "paint_dune", name = "Sand Dune", color = "dcbf86"},
	{id = "paint_deep", name = "Deep Sea", color = "24508a"},
	{id = "paint_evergreen", name = "Evergreen", color = "2f6b3a"},
	{id = "paint_lake", name = "Lake Blue", color = "3d7cc9"},
	{id = "paint_bluff", name = "Bluff Ochre", color = "c9893d"},
	{id = "paint_brick", name = "Brick Red", color = "a8452e"},
	{id = "paint_river", name = "Muddy River", color = "8a7a52"},
	{id = "paint_steamboat", name = "Steamboat White", color = "e6e0cf"},
	{id = "paint_mural", name = "Mural Teal", color = "2e9c97"},
	{id = "paint_ohio", name = "Ohio Green", color = "5f8f3e"},
	{id = "paint_delta", name = "Delta Gold", color = "d9a830"},
	{id = "paint_magnolia", name = "Magnolia Pink", color = "e8a3b5"},
	{id = "paint_bayou", name = "Bayou Green", color = "4a6b3a"},
	{id = "paint_maple", name = "Maple Red", color = "c8432b"},
	{id = "paint_lakeeffect", name = "Lake Effect", color = "a9b8cc"},
	{id = "paint_mist", name = "Falls Mist", color = "9fd3e6"},
	{id = "paint_rustbelt", name = "Rust Belt", color = "9c5a3c"},
	{id = "paint_glass", name = "Sea Glass", color = "7fc4a8"},
	{id = "paint_golddome", name = "Golden Dome", color = "d4a52a"},
	{id = "paint_windycity", name = "Windy City", color = "5d7fa8"},
	{id = "paint_cheddar", name = "Cheddar", color = "e89a2e"},
	{id = "paint_prairie", name = "Prairie Sky", color = "86b9e3"},
	{id = "paint_corn", name = "Corn Husk", color = "d9c67e"},
	{id = "paint_badlands", name = "Badlands Pink", color = "d49a8a"},
	{id = "paint_granite", name = "Granite", color = "a39d94"},
	{id = "paint_bigsky", name = "Big Sky", color = "2f7fd1"},
	{id = "paint_copper", name = "Copper", color = "b8733a"},
	{id = "paint_huckleberry", name = "Huckleberry", color = "5b3a8c"},
	{id = "paint_wheat", name = "Palouse Wheat", color = "caa560"},
	{id = "paint_cascade", name = "Cascade Snow", color = "dfe9f2"},
	{id = "paint_blueridge", name = "Blue Ridge", color = "4f6fa8"},
	{id = "paint_cavern", name = "Cavern Stone", color = "8c8378"},
	{id = "paint_meadow", name = "Big Meadow", color = "7fae5a"},
	{id = "paint_mill", name = "Mill Red", color = "9e3b2e"},
	{id = "paint_laurel", name = "Mountain Laurel", color = "e7a9c4"},
	{id = "paint_smoky", name = "Smoky Blue", color = "7f93b0"},
	{id = "paint_moonshine", name = "Moonshine", color = "e9e2c0"},
	{id = "paint_honkytonk", name = "Honky-Tonk Pink", color = "ff5fa2"},
	{id = "paint_moss", name = "Spanish Moss", color = "6f8a4a"},
	{id = "paint_antebellum", name = "Old Natchez", color = "f2ebe0"},
	{id = "paint_gulf", name = "Gulf Green", color = "4fb3a5"},
	{id = "paint_whitesand", name = "White Sand", color = "efe6d2"},
	{id = "paint_emerald", name = "Emerald Coast", color = "1fa37a"},
	{id = "paint_mangrove", name = "Mangrove", color = "4d6b3c"},
	{id = "paint_coral", name = "Coral", color = "ff7f6a"},
	{id = "paint_mango", name = "Mango", color = "ffb347"},
	{id = "paint_artdeco", name = "Art Deco Pink", color = "f4a6c0"},
	{id = "paint_keylime", name = "Key Lime", color = "c8e07a"},
	{id = "paint_sevenmile", name = "Seven Mile Blue", color = "2fa4d8"},
	{id = "paint_gator", name = "Gator", color = "5b7a3a"},
	{id = "paint_slickrock", name = "Slickrock", color = "e8b58a"},
	{id = "paint_zion", name = "Zion Red", color = "c4553a"},
	{id = "paint_hoodoo", name = "Hoodoo Orange", color = "e07b39"},
	{id = "paint_sage", name = "Sagebrush", color = "9aa58a"},
	{id = "paint_orchard", name = "Fruita Orchard", color = "7fa34a"},
	{id = "paint_juniper", name = "Juniper", color = "5d7a5a"},
	{id = "paint_turquoise", name = "Turquoise", color = "3fbfb0"},
	{id = "paint_monument", name = "Monument Red", color = "a8462e"},
	{id = "paint_dusk", name = "Canyon Dusk", color = "8a6fa8"},
	{id = "paint_rimrock", name = "Rim Rock", color = "c9a77c"},
	{id = "paint_ponderosa", name = "Ponderosa", color = "4a6b45"},
	{id = "paint_mother_road", name = "Mother Road", color = "7d8fa8"},
	{id = "paint_diner", name = "Diner Mint", color = "9fe0c8"},
	{id = "paint_lakemead", name = "Lake Mead Blue", color = "3d7fb5"},
	{id = "paint_libertybell", name = "Liberty Bell", color = "8a5a3c"},
	{id = "paint_clam", name = "Clam Shack", color = "e8dcc0"},
	{id = "paint_nantucket", name = "Nantucket Red", color = "d27a6e"},
	{id = "paint_seasmoke", name = "Sea Smoke", color = "b9c6cf"},
	{id = "paint_shingle", name = "Weathered Shingle", color = "8f8c84"},
	{id = "paint_cranberry", name = "Cranberry", color = "9e1b3c"},
	{id = "paint_buoy", name = "Buoy Yellow", color = "f2c12e"},
	{id = "paint_pinetree", name = "Pine Tree State", color = "2f5d3a"},
	{id = "paint_lobster", name = "Lobster Red", color = "c8392b"},
	{id = "paint_blueberry", name = "Wild Blueberry", color = "4a4e9c"},
	{id = "paint_cadillac", name = "Cadillac Sunrise", color = "f4a07a"},
	{id = "paint_flatiron", name = "Flatirons", color = "b5674a"},
	{id = "paint_tundra", name = "Alpine Tundra", color = "8c9a6a"},
	{id = "paint_lakeblue", name = "Grand Lake", color = "2f6f9e"},
	{id = "paint_boiler", name = "Boiler Black", color = "2b2b2e"},
	{id = "paint_powder", name = "Fresh Powder", color = "eef3f7"},
	{id = "paint_cloudcity", name = "Cloud City", color = "9aa9b8"},
	{id = "paint_aspen", name = "Aspen Gold", color = "e8b82e"},
	{id = "paint_duneshadow", name = "Dune Shadow", color = "b98a5e"},
	{id = "paint_sangre", name = "Sangre de Cristo", color = "a8423a"},
	{id = "paint_chile", name = "Green Chile", color = "5f8a2f"},
	{id = "paint_gardengods", name = "Garden of the Gods", color = "c9553a"},
	{id = "paint_alpenglow", name = "Alpenglow", color = "e88aa0"},
	{id = "paint_sound", name = "Puget Sound", color = "5f7f8f"},
	{id = "paint_rainier", name = "Glacier", color = "cfe3ee"},
	{id = "paint_lupine", name = "Lupine", color = "7a68c8"},
	{id = "paint_ash", name = "Volcanic Ash", color = "8e8a86"},
	{id = "paint_rose", name = "Rose City", color = "e05a7a"},
	{id = "paint_gorge", name = "Gorge Moss", color = "4f7a3a"},
	{id = "paint_pear", name = "Hood River Pear", color = "c8c24a"},
	{id = "paint_hood", name = "Timberline", color = "7a5638"},
	{id = "paint_smithrock", name = "Smith Rock", color = "c5733e"},
	{id = "paint_highdesert", name = "High Desert Sage", color = "9aa384"},
	{id = "paint_obsidian", name = "Obsidian", color = "1e1c26"},
	{id = "paint_craterlake", name = "Crater Lake Blue", color = "1f4fa8"},
	{id = "paint_comal", name = "Comal River", color = "3fb0a8"},
	{id = "paint_jacobswell", name = "Jacob's Well", color = "1d6f96"},
	{id = "paint_capitol", name = "Capitol Granite", color = "c27868"},
	{id = "paint_pedernales", name = "Pedernales Limestone", color = "cdbf9c"},
	{id = "paint_peach", name = "Hill Country Peach", color = "f2a27a"},
	{id = "paint_enchanted", name = "Enchanted Pink", color = "d99a8c"},
	{id = "paint_starparty", name = "Star Party", color = "1c2450"},
	{id = "paint_marfa", name = "Marfa Lights", color = "eed26a"},
	{id = "paint_desertsky", name = "Desert Sky", color = "7fb6e2"},
	{id = "paint_chisos", name = "Chisos Rhyolite", color = "9c5a48"},
	{id = "paint_riogrande", name = "Rio Grande", color = "6f8c5c"},
	{id = "paint_cherry", name = "Montmorency Cherry", color = "b3122e"},
	{id = "paint_mushroom", name = "Mushroom House Stone", color = "a89478"},
	{id = "paint_petoskey", name = "Petoskey Stone", color = "8f9aa0"},
	{id = "paint_straits", name = "Straits Blue", color = "2b6fb0"},
	{id = "paint_locks", name = "Soo Locks Grey", color = "5d6670"},
	{id = "paint_gale", name = "November Gale", color = "3c4a5e"},
	{id = "paint_rootbeer", name = "Root Beer Falls", color = "7a4a22"},
	{id = "paint_agate", name = "Lake Superior Agate", color = "c2603a"},
	{id = "paint_picturedrocks", name = "Pictured Rocks", color = "c98a3c"},
	{id = "paint_ironore", name = "Iron Ore", color = "7c3b2c"},
	{id = "paint_keweenaw", name = "Keweenaw Copper", color = "c46b3d"},
	{id = "paint_clouds", name = "Lake of the Clouds", color = "6f9bb8"},
	{id = "paint_seacave", name = "Sea Cave Sandstone", color = "b9583e"},
	{id = "paint_superior", name = "Superior Blue", color = "1a3f6e"},
	{id = "paint_sunflower", name = "Sunflower", color = "e8b321"},
	{id = "paint_ponyexpress", name = "Pony Express", color = "8c5a2b"},
	{id = "paint_ruts", name = "Wagon Ruts", color = "9b7a55"},
	{id = "paint_crane", name = "Sandhill Crane", color = "8e959a"},
	{id = "paint_southplatte", name = "South Platte", color = "b8a678"},
	{id = "paint_windlass", name = "Windlass Hill", color = "a9905e"},
	{id = "paint_mitchellpass", name = "Mitchell Pass", color = "c7a97a"},
	{id = "paint_adobe", name = "Fort Adobe", color = "c49a6c"},
	{id = "paint_register", name = "Register Cliff", color = "d1bc8f"},
	{id = "paint_northplatte", name = "North Platte", color = "5b7f8c"},
	{id = "paint_sweetwater", name = "Sweetwater", color = "6a9a8a"},
	{id = "paint_divide", name = "Continental Divide", color = "4e6b8a"},
	{id = "paint_trading", name = "Trading Post Red", color = "963a2c"},
	{id = "paint_bearlake", name = "Bear Lake Turquoise", color = "38b2b5"},
	{id = "paint_sodaspring", name = "Soda Spring", color = "c46a3a"},
	{id = "paint_forthall", name = "Fort Hall Timber", color = "7b5b3d"},
	{id = "paint_snakeriver", name = "Snake River", color = "2f7f7a"},
	{id = "paint_ford", name = "River Ford", color = "4b8aa8"},
	{id = "paint_cityoftrees", name = "City of Trees", color = "3e7d3a"},
	{id = "paint_sagebrush", name = "Farewell Bend Sage", color = "8fa085"},
	{id = "paint_goldrush", name = "Gold Rush", color = "d4a02a"},
	{id = "paint_granderonde", name = "Grande Ronde", color = "6c8f4a"},
	{id = "paint_wool", name = "Wool Blanket", color = "a8413a"},
	{id = "paint_columbia", name = "Columbia Blue", color = "2c5d8f"},
	{id = "paint_mthood", name = "Mount Hood Snow", color = "e6eef2"},
	{id = "paint_willamette", name = "Willamette Green", color = "3f6b4f"},
	{id = "paint_grandteton", name = "Grand Teton Granite", color = "7d8896"},
	{id = "paint_oxbow", name = "Oxbow Bend", color = "3d7f8f"},
	{id = "paint_westthumb", name = "West Thumb Blue", color = "2b8fb8"},
	{id = "paint_prismatic", name = "Prismatic Orange", color = "e07a2c"},
	{id = "paint_norris", name = "Norris Milk", color = "b9d7d2"},
	{id = "paint_lowerfalls", name = "Canyon Yellow", color = "d9b43c"},
	{id = "paint_lamar", name = "Lamar Valley", color = "8a9a4f"},
	{id = "paint_travertine", name = "Travertine", color = "efe7d6"},
	{id = "paint_northgate", name = "North Gate Stone", color = "8b7766"},
	{id = "paint_paradise", name = "Paradise Valley", color = "6e9a5e"},
	{id = "paint_bridger", name = "Bridger Blue", color = "4f6fa0"},
	{id = "paint_headwaters", name = "Headwaters", color = "3f7c6e"},
	{id = "paint_lastchance", name = "Last Chance Gold", color = "c9962e"},
	{id = "paint_clarkfork", name = "Clark Fork", color = "4d7f99"},
	{id = "paint_flathead", name = "Flathead Cherry", color = "9e2434"},
	{id = "paint_mcdonald", name = "Lake McDonald Pebble", color = "a8553f"},
	{id = "paint_sunroad", name = "Going-to-the-Sun", color = "e9a23b"},
	{id = "paint_stmary", name = "St. Mary Blue", color = "2a5f8c"},
	{id = "paint_rainbow", name = "Rainbow", color = "rainbow"},
]

## Drawn on the car only.
const DECALS := [
	{id = "decal_none", name = "No Decal", free = true, texture = ""},
	{id = "decal_stripes", name = "Racing Stripe", texture = "res://art/vehicles/decal_stripes.png"},
	{id = "decal_number", name = "Lucky Number 7", texture = "res://art/vehicles/decal_number.png"},
	{id = "decal_flames", name = "Hot Flames", texture = "res://art/vehicles/decal_flames.png"},
	{id = "decal_wave", name = "Big Wave", texture = "res://art/vehicles/decal_wave.png"},
	{id = "decal_star", name = "Starfish", texture = "res://art/vehicles/decal_star.png"},
	{id = "decal_mountain", name = "Snowy Peaks", texture = "res://art/vehicles/decal_mountain.png"},
	{id = "decal_paddle", name = "Paddle Wheel", texture = "res://art/vehicles/decal_paddle.png"},
	{id = "decal_notes", name = "Blue Notes", texture = "res://art/vehicles/decal_notes.png"},
	{id = "decal_fleur", name = "Fleur-de-lis", texture = "res://art/vehicles/decal_fleur.png"},
	{id = "decal_lobster", name = "Lobster", texture = "res://art/vehicles/decal_lobster.png"},
	{id = "decal_leaf", name = "Autumn Leaf", texture = "res://art/vehicles/decal_leaf.png"},
	{id = "decal_bison", name = "Bison", texture = "res://art/vehicles/decal_bison.png"},
	{id = "decal_compass", name = "Compass Rose", texture = "res://art/vehicles/decal_compass.png"},
	{id = "decal_stickers", name = "State Stickers", texture = "res://art/vehicles/decal_stickers.png"},
	{id = "decal_flamingo", name = "Flamingo", texture = "res://art/vehicles/decal_flamingo.png"},
	{id = "decal_palm", name = "Palm Tree", texture = "res://art/vehicles/decal_palm.png"},
	{id = "decal_sunset", name = "Gulf Sunset", texture = "res://art/vehicles/decal_sunset.png"},
	{id = "decal_arch", name = "Delicate Arch", texture = "res://art/vehicles/decal_arch.png"},
	{id = "decal_lizard", name = "Lizard", texture = "res://art/vehicles/decal_lizard.png"},
	{id = "decal_milkyway", name = "Dark Sky", texture = "res://art/vehicles/decal_milkyway.png"},
	{id = "decal_anchor", name = "Anchor", texture = "res://art/vehicles/decal_anchor.png"},
	{id = "decal_lighthouse", name = "Lighthouse", texture = "res://art/vehicles/decal_lighthouse.png"},
	{id = "decal_whale", name = "Humpback", texture = "res://art/vehicles/decal_whale.png"},
	{id = "decal_dogwood", name = "Dogwood", texture = "res://art/vehicles/decal_dogwood.png"},
	{id = "decal_guitar", name = "Guitar", texture = "res://art/vehicles/decal_guitar.png"},
	{id = "decal_firefly", name = "Fireflies", texture = "res://art/vehicles/decal_firefly.png"},
	{id = "decal_columbine", name = "Columbine", texture = "res://art/vehicles/decal_columbine.png"},
	{id = "decal_elk", name = "Bull Elk", texture = "res://art/vehicles/decal_elk.png"},
	{id = "decal_aspen", name = "Aspen Leaves", texture = "res://art/vehicles/decal_aspen.png"},
	{id = "decal_orca", name = "Orca", texture = "res://art/vehicles/decal_orca.png"},
	{id = "decal_volcano", name = "Volcano", texture = "res://art/vehicles/decal_volcano.png"},
	{id = "decal_salmon", name = "Salmon", texture = "res://art/vehicles/decal_salmon.png"},
	{id = "decal_bat", name = "Bats at Dusk", texture = "res://art/vehicles/decal_bat.png"},
	{id = "decal_longhorn", name = "Longhorn", texture = "res://art/vehicles/decal_longhorn.png"},
	{id = "decal_roadrunner", name = "Roadrunner", texture = "res://art/vehicles/decal_roadrunner.png"},
	{id = "decal_cherry", name = "Cherries", texture = "res://art/vehicles/decal_cherry.png"},
	{id = "decal_bridge", name = "Suspension Bridge", texture = "res://art/vehicles/decal_bridge.png"},
	{id = "decal_moose", name = "Moose", texture = "res://art/vehicles/decal_moose.png"},
	{id = "decal_pony", name = "Pony Express Rider", texture = "res://art/vehicles/decal_pony.png"},
	{id = "decal_chimney", name = "Chimney Rock", texture = "res://art/vehicles/decal_chimney.png"},
	{id = "decal_wagonwheel", name = "Wagon Wheel", texture = "res://art/vehicles/decal_wagonwheel.png"},
	{id = "decal_teton", name = "Teton Peaks", texture = "res://art/vehicles/decal_teton.png"},
	{id = "decal_geyser", name = "Geyser", texture = "res://art/vehicles/decal_geyser.png"},
	{id = "decal_goat", name = "Mountain Goat", texture = "res://art/vehicles/decal_goat.png"},
]

## Speeds up every vehicle and multiplies your feet per key, installed as soon
## as it's unlocked on the trip.
## Level 0 is what you start with.
const ENGINE_LEVELS := [
	{id = "engine_0", name = "Stock Engine", free = true, multiplier = 1.0},
	{id = "engine_1", name = "Tuned Engine", multiplier = 1.4},
	{id = "engine_2", name = "Turbo Engine", multiplier = 1.9},
	{id = "engine_3", name = "Rocket Engine", multiplier = 2.5},
]

## stat is one of: total_keys, best_day, streak, max_combo, throws, pets, items_owned, vehicles_owned,
## trips (all trips finished), or drove_<trip id> (times that trip was finished).
## A goal of -1 means "all of them" (only for vehicles_owned).
## Rewards are either bonus feet on the trip or an item.
const ACHIEVEMENTS := [
	{id = "keys_100", name = "Warming Up", desc = "Type 100 keys", stat = "total_keys", goal = 100, feet = 250},
	{id = "keys_1k", name = "Keyboard Warrior", desc = "Type 1,000 keys", stat = "total_keys", goal = 1000, feet = 1000},
	{id = "keys_10k", name = "Typist", desc = "Type 10,000 keys", stat = "total_keys", goal = 10000, feet = 2500},
	{id = "keys_100k", name = "Wordsmith", desc = "Type 100,000 keys", stat = "total_keys", goal = 100000, item = "hat_gold"},
	{id = "keys_1m", name = "Legend", desc = "Type 1,000,000 keys", stat = "total_keys", goal = 1000000, item = "paint_gold"},
	{id = "day_10k", name = "Marathon", desc = "Type 10,000 keys in one day", stat = "best_day", goal = 10000, item = "extra_cape"},
	{id = "streak_3", name = "Habit", desc = "Type 500+ keys a day, 3 days in a row", stat = "streak", goal = 3, feet = 5000},
	{id = "streak_7", name = "Dedicated", desc = "Type 500+ keys a day, 7 days in a row", stat = "streak", goal = 7, item = "paint_rainbow"},
	{id = "combo_2", name = "On Fire", desc = "Hit full throttle: type 6+ keys a second for a while", stat = "max_combo", goal = 2, item = "decal_flames"},
	{id = "pets_50", name = "Best Friends", desc = "Pet your buddy 50 times", stat = "pets", goal = 50, item = "hat_flowers"},
	{id = "throws_25", name = "Frequent Flyer", desc = "Throw your buddy 25 times", stat = "throws", goal = 25, feet = 1500},
	{id = "goal_7", name = "Goal Getter", desc = "Meet your daily goal 7 days in a row", stat = "goal_streak", goal = 7, feet = 10000},
	{id = "roadside_25", name = "Roadside Regular", desc = "Have 25 roadside adventures", stat = "roadside", goal = 25, feet = 5000},
	{id = "items_15", name = "Collector", desc = "Unlock 15 items", stat = "items_owned", goal = 15, feet = 10000},
	{id = "trip_1", name = "End of the Trail", desc = "Drive all of Route 66, Chicago to Santa Monica", stat = "drove_route66", goal = 1, feet = 25000},
	{id = "trip_2", name = "Coast to the Sound", desc = "Drive the Pacific Coast Highway, Santa Monica to Seattle", stat = "drove_pacific", goal = 1, feet = 50000},
	{id = "trip_3", name = "Old Man River", desc = "Drive the Great River Road, Lake Itasca to the Gulf", stat = "drove_river", goal = 1, feet = 50000},
	{id = "trip_4", name = "Coast to Coast", desc = "Drive all of I-90, Boston to Seattle", stat = "drove_i90", goal = 1, feet = 75000},
	{id = "trip_5", name = "Down the Trace", desc = "Drive the Blue Ridge Parkway and the Natchez Trace, Front Royal to Natchez", stat = "drove_blueridge", goal = 1, feet = 50000},
	{id = "trip_6", name = "Southernmost", desc = "Drive the Gulf Coast and the Overseas Highway, New Orleans to Key West", stat = "drove_gulf", goal = 1, feet = 50000},
	{id = "trip_7", name = "Rim of the Canyon", desc = "Drive the canyon country loop, Las Vegas round by the Grand Canyon to Hoover Dam", stat = "drove_southwest", goal = 1, feet = 50000},
	{id = "trip_8", name = "Downeast", desc = "Drive the New England coast, Philadelphia to Acadia", stat = "drove_newengland", goal = 1, feet = 50000},
	{id = "trip_9", name = "Above the Clouds", desc = "Drive the Colorado Rockies, Denver to the top of Pikes Peak", stat = "drove_colorado", goal = 1, feet = 50000},
	{id = "trip_10", name = "Ring of Fire", desc = "Drive past the Cascade volcanoes, Seattle to Crater Lake", stat = "drove_cascades", goal = 1, feet = 50000},
	{id = "trip_11", name = "Lone Star", desc = "Drive through the Hill Country to Big Bend, San Antonio to Santa Elena Canyon", stat = "drove_hillcountry", goal = 1, feet = 50000},
	{id = "trip_12", name = "Inland Seas", desc = "Drive the Great Lakes, the Sleeping Bear Dunes to Duluth", stat = "drove_greatlakes", goal = 1, feet = 50000},
	{id = "trip_13", name = "Go West", desc = "Drive the Pioneer Trail, Independence to Oregon City", stat = "drove_pioneer", goal = 1, feet = 50000},
	{id = "trip_14", name = "Big Sky", desc = "Drive Big Sky Country, Jackson to St. Mary", stat = "drove_bigsky", goal = 1, feet = 50000},
	{id = "all_trips", name = "See the USA", desc = "Finish every trip at least once", stat = "trips_seen", goal = -1, item = "hat_stars"},
	{id = "states_5", name = "State Line", desc = "Pass a stop in 5 different states", stat = "states", goal = 5, feet = 5000},
	{id = "states_10", name = "State Hopper", desc = "Pass a stop in 10 different states", stat = "states", goal = 10, item = "decal_stickers"},
	{id = "states_20", name = "Across America", desc = "Pass a stop in 20 different states", stat = "states", goal = 20, item = "paint_atlas"},
	{id = "states_all", name = "Every State on the Map", desc = "Pass a stop in every state the trips go through", stat = "states", goal = -1, feet = 100000},
	{id = "roads_10", name = "Road Collector", desc = "Drive on 10 different numbered roads", stat = "roads", goal = 10, feet = 10000},
	{id = "roads_25", name = "Shield Spotter", desc = "Drive on 25 different numbered roads", stat = "roads", goal = 25, item = "paint_interstate"},
	{id = "souvenirs_10", name = "Gift Shop Regular", desc = "Pick up 10 souvenirs along the road", stat = "souvenirs", goal = 10, feet = 10000},
	{id = "souvenirs_all", name = "Knick-Knack Shelf", desc = "Pick up every souvenir on the trips", stat = "souvenirs", goal = -1, feet = 100000},
	{id = "roads_all", name = "Every Road on the Map", desc = "Drive on every numbered road the trips take", stat = "roads", goal = -1, feet = 100000},
	{id = "towns_100", name = "Small-Town America", desc = "Pass 100 towns along the road", stat = "towns", goal = 100, feet = 10000},
	{id = "towns_1000", name = "Main Street", desc = "Pass 1,000 towns along the road", stat = "towns", goal = 1000, item = "paint_mainstreet"},
	{id = "towns_5000", name = "Every Town Has a Story", desc = "Pass 5,000 towns along the road", stat = "towns", goal = 5000, feet = 100000},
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
	return find_engine(id)


static func slot_of(id: String) -> String:
	for slot in SLOTS:
		if not find(slot, id).is_empty():
			return slot
	return ""


## Engine levels count as items too, so they can be trip rewards.
static func find_engine(id: String) -> Dictionary:
	for level in ENGINE_LEVELS:
		if level.id == id:
			return level
	return {}


static func goal_of(achievement: Dictionary) -> int:
	if achievement.goal >= 0:
		return achievement.goal
	match achievement.stat:
		"trips_seen":
			return Route.TRIPS.size()
		"states":
			return Route.all_states().size()
		"souvenirs":
			return Souvenirs.reachable().size()
		"roads":
			var marks := {}
			for trip in Route.TRIPS:
				marks[trip.id] = Route.road_marks(trip)
			return Route.distinct_marks(marks)
	return VEHICLES.size()


## The achievement that unlocks an item, or {}.
static func achievement_for(item_id: String) -> Dictionary:
	for ach in ACHIEVEMENTS:
		if ach.get("item", "") == item_id:
			return ach
	return {}
