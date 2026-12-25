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
	{id = "glider", name = "Glider", feet = 48.0, script = "res://scripts/vehicles/glider.gd",
		desc = "A biplane glider of spruce and cloth, like the first ones off the dunes at Kitty Hawk. No engine: it rides the sea breeze."},
	{id = "touring", name = "Touring Car", feet = 50.0, script = "res://scripts/vehicles/touring.gd",
		desc = "An open touring car from the early days of motoring, with brass lamps, wooden spokes and a top folded back. Double-click for the bulb horn."},
	{id = "wagon", name = "Covered Wagon", feet = 49.0, script = "res://scripts/vehicles/wagon.gd",
		desc = "A prairie schooner with a white canvas top, pulled by a patient ox along the old trail. Double-click to crack on."},
	{id = "dogsled", name = "Dog Sled", feet = 50.0, script = "res://scripts/vehicles/dogsled.gd",
		desc = "A birch sled on long runners, two huskies out front on the gangline and the buddy riding the back. Double-click to call \"Hike!\""},
	{id = "outrigger", name = "Outrigger Canoe", feet = 50.0, script = "res://scripts/vehicles/outrigger.gd",
		desc = "A long slim canoe with a float lashed on beside it and a lei on the bow, paddled along the Maui coast. Double-click to catch a wave."},
	{id = "snowcoach", name = "Glacier Snowcoach", feet = 50.0, script = "res://scripts/vehicles/snowcoach.gd",
		desc = "A tall coach on giant balloon tyres, built to drive up onto the Athabasca Glacier. Double-click to sound the horn."},
	{id = "buggy", name = "Dune Buggy", feet = 50.0, script = "res://scripts/vehicles/buggy.gd",
		desc = "A little fibreglass buggy on fat sand tyres, for skipping over the Mesquite Flat dunes. Double-click to jump a dune."},
	{id = "balloon", name = "Hot Air Balloon", feet = 22.0, script = "res://scripts/vehicles/balloon.gd",
		desc = "Drifts on the breeze and floats over to visit your mouse. Double-click to fire the burner."},
	{id = "dragon", name = "Dragon", feet = 50.0, script = "res://scripts/vehicles/dragon.gd",
		desc = "Flaps around and breathes fire when you type fast."},
]

const HATS := [
	{id = "hat_none", name = "No Hat", free = true, texture = ""},
	{id = "hat_bucket", name = "Safari Hat", free = true, texture = "res://art/hat_bucket.png"},
	{id = "hat_bow", name = "Hair Bow", free = true, texture = "res://art/hat_bow.png", perch = true},
	{id = "hat_headband", name = "Headband", free = true, texture = "res://art/hat_headband.png", perch = true},
	{id = "hat_clip", name = "Star Clips", free = true, texture = "res://art/hat_clip.png", perch = true},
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
	{id = "hat_shrimp", name = "Shrimp Cap", texture = "res://art/hat_shrimp.png"},
	{id = "hat_motoring", name = "Motoring Cap and Goggles", texture = "res://art/hat_motoring.png"},
	{id = "hat_raven", name = "Raven", texture = "res://art/hat_raven.png", perch = true},
	{id = "hat_hibiscus", name = "Hibiscus Flower", texture = "res://art/hat_hibiscus.png", perch = true},
	{id = "hat_toque", name = "Toque", texture = "res://art/hat_toque.png"},
	{id = "hat_desertcap", name = "Desert Cap", texture = "res://art/hat_desertcap.png"},
	{id = "hat_alpine", name = "Alpine Hat", texture = "res://art/hat_alpine.png"},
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
	{id = "suit_sundress", name = "Sundress", free = true, tint = true, texture = "res://art/suit_sundress.png"},
	{id = "suit_blouse", name = "Blouse and Skirt", free = true, tint = true, texture = "res://art/suit_blouse.png"},
	{id = "suit_cardigan", name = "Cardigan", free = true, tint = true, texture = "res://art/suit_cardigan.png"},
	{id = "suit_ruffle", name = "Ruffle Top", free = true, tint = true, texture = "res://art/suit_ruffle.png"},
	{id = "suit_puff", name = "Puff-Sleeve Dress", free = true, tint = true, texture = "res://art/suit_puff.png"},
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

## Accessories. "behind" ones are drawn behind the pilot. `hold` is for things
## in the front hand, seated in a ride that would hide them: "up" ones are
## held up over its side, "stow" ones (that hang from the hand) are put away.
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
	{id = "extra_canteen", name = "Canteen", texture = "res://art/extra_canteen.png", hold = "stow"},
	{id = "extra_lantern", name = "Lantern", texture = "res://art/extra_lantern.png", hold = "stow"},
	{id = "extra_snorkel", name = "Snorkel", texture = "res://art/extra_snorkel.png"},
	{id = "extra_floatie", name = "Duck Float", texture = "res://art/extra_floatie.png"},
	{id = "extra_map", name = "Trail Map", texture = "res://art/extra_map.png", hold = "up"},
	{id = "extra_bolo", name = "Bolo Tie", texture = "res://art/extra_bolo.png"},
	{id = "extra_buoy", name = "Lobster Buoy", texture = "res://art/extra_buoy.png", hold = "up"},
	{id = "extra_blueberries", name = "Blueberry Pail", texture = "res://art/extra_blueberries.png", hold = "up"},
	{id = "extra_stick", name = "Walking Stick", texture = "res://art/extra_stick.png", hold = "up"},
	{id = "extra_banjo", name = "Banjo", texture = "res://art/extra_banjo.png", behind = true},
	{id = "extra_skis", name = "Skis", texture = "res://art/extra_skis.png", behind = true},
	{id = "extra_sandboard", name = "Sandboard", texture = "res://art/extra_sandboard.png", behind = true},
	{id = "extra_coffee", name = "Coffee Cup", texture = "res://art/extra_coffee.png", hold = "up"},
	{id = "extra_iceaxe", name = "Ice Axe", texture = "res://art/extra_iceaxe.png", behind = true},
	{id = "extra_peaches", name = "Peach Basket", texture = "res://art/extra_peaches.png", hold = "up"},
	{id = "extra_paddle", name = "Kayak Paddle", texture = "res://art/extra_paddle.png", behind = true},
	{id = "extra_fiddle", name = "Fiddle", texture = "res://art/extra_fiddle.png", hold = "up"},
	{id = "extra_lasso", name = "Lasso", texture = "res://art/extra_lasso.png", hold = "up"},
	{id = "extra_basket", name = "Sweetgrass Basket", texture = "res://art/extra_basket.png", hold = "up"},
	{id = "extra_roadmap", name = "Road Map", texture = "res://art/extra_roadmap.png", hold = "up"},
	{id = "extra_goldpan", name = "Gold Pan", texture = "res://art/extra_goldpan.png", hold = "up"},
	{id = "extra_ukulele", name = "Ukulele", texture = "res://art/extra_ukulele.png", hold = "up"},
	{id = "extra_bearbell", name = "Bear Bell", texture = "res://art/extra_bearbell.png", hold = "up"},
	{id = "extra_fan", name = "Paper Fan", texture = "res://art/extra_fan.png", hold = "up"},
	{id = "extra_lebkuchen", name = "Gingerbread Heart", texture = "res://art/extra_lebkuchen.png"},
	{id = "extra_passport", name = "Passport", texture = "res://art/extra_passport.png", hold = "up"},
]

## Paint applies to whichever vehicle you're using. "rainbow" cycles colours;
## the gift shops' paints have finishes (see paint_now).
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
	{id = "paint_weekender", name = "Weekender", color = "4f9a8c"},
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
	{id = "paint_bassboat", name = "Bass Boat Green", color = "2f8a5a"},
	{id = "paint_plateyellow", name = "Plate Yellow", color = "f2c72e"},
	{id = "paint_ranger", name = "Ranger Green", color = "4f6b3a"},
	{id = "paint_dauber", name = "Dauber Purple", color = "8a4fb0"},
	{id = "paint_thumbsup", name = "Thumbs Up Teal", color = "2f9aa8"},
	{id = "paint_airmail", name = "Air Mail Red", color = "c8382a"},
	{id = "paint_eagleeye", name = "Eagle Eye Gold", color = "d8a82a"},
	{id = "paint_chalkboard", name = "Chalkboard Green", color = "2f4a3a"},
	{id = "paint_fleamarket", name = "Flea Market Mauve", color = "9a6a8a"},
	{id = "paint_showroom", name = "Showroom Shine", color = "flake:c8d8e8"},
	{id = "paint_marquee", name = "Marquee Pink", color = "ff5a9a"},
	{id = "paint_cumulus", name = "Cumulus", color = "e4ecf6"},
	{id = "paint_leprechaun", name = "Pot o' Gold", color = "flake:e8b830"},
	{id = "paint_toasted", name = "Toasted Marshmallow", color = "e8b860"},
	{id = "paint_mason", name = "Mason Jar", color = "glow:9ad8c8"},
	{id = "paint_skyhigh", name = "Kite String Sky", color = "6ab8f0"},
	{id = "paint_seashell", name = "Seashell Pink", color = "flake:f0c0b0"},
	{id = "paint_towtruck", name = "Tow Truck Orange", color = "e8761e"},
	# The gift shops' paints, with their special finishes (GiftShop.SHOPS).
	{id = "paint_neonmotel", name = "Neon Motel", color = "shift:ff4a8a:3ad8e0"},
	{id = "paint_abalone", name = "Abalone", color = "pearl:8fc8c0"},
	{id = "paint_brass", name = "Riverboat Brass", color = "flake:c8a040"},
	{id = "paint_chrome", name = "Chrome Bumper", color = "flake:c4c9d2"},
	{id = "paint_firefly", name = "Firefly", color = "glow:c8e85a"},
	{id = "paint_nacre", name = "Mother of Pearl", color = "pearl:f0e2dc"},
	{id = "paint_desertheat", name = "Desert Heat", color = "shift:e0582e:f0b040"},
	{id = "paint_foliage", name = "Fall Foliage", color = "shift:d43c28:e8a030"},
	{id = "paint_panning", name = "Pay Dirt", color = "flake:dcae2c"},
	{id = "paint_lavaflow", name = "Lava Flow", color = "glow:e4502a"},
	{id = "paint_bluebonnet", name = "Bluebonnet Pearl", color = "pearl:5a78d8"},
	{id = "paint_lighthouse", name = "Lighthouse Lamp", color = "glow:f0dc48"},
	{id = "paint_twilight", name = "Prairie Twilight", color = "shift:e8a070:6a5aa8"},
	{id = "paint_geyserbasin", name = "Geyser Basin", color = "shift:2fb4c8:e8b440"},
	{id = "paint_biolume", name = "Bioluminescence", color = "glow:42dccb"},
	{id = "paint_timessquare", name = "Times Square", color = "shift:ff3a6a:ffcc33"},
	{id = "paint_dancinglights", name = "Dancing Lights", color = "shift:36dc86:a04ae0"},
	{id = "paint_hibiscus", name = "Hibiscus Pearl", color = "pearl:e4567a"},
	{id = "paint_icepearl", name = "Ice Pearl", color = "pearl:bde6f2"},
	{id = "paint_graniteflake", name = "Granite Flake", color = "flake:a6a69c"},
	{id = "paint_fairytale", name = "Fairy Tale", color = "shift:f2c4cf:6a8ad8"},
	{id = "paint_stardust", name = "Stardust", color = "c9b8f0"},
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
	{id = "paint_peaisland", name = "Pea Island Marsh", color = "8fa06a"},
	{id = "paint_bodie", name = "Bodie Stripe", color = "2f2f36"},
	{id = "paint_kittyhawk", name = "Kitty Hawk Sand", color = "e3cfa0"},
	{id = "paint_roanoke", name = "Roanoke Sound", color = "4a8fa3"},
	{id = "paint_neuse", name = "Neuse River", color = "3f6b7a"},
	{id = "paint_shackleford", name = "Shackleford Bay", color = "9a6a44"},
	{id = "paint_capefear", name = "Cape Fear", color = "34506b"},
	{id = "paint_grandstrand", name = "Grand Strand", color = "f2b880"},
	{id = "paint_ricefield", name = "Rice Field Gold", color = "c9a44a"},
	{id = "paint_rainbowrow", name = "Rainbow Row Pink", color = "f0a7b0"},
	{id = "paint_marsh", name = "Salt Marsh", color = "9aa58a"},
	{id = "paint_savannah", name = "Savannah Square", color = "3f7a4a"},
	{id = "paint_shrimpboat", name = "Shrimp Boat White", color = "eef0ec"},
	{id = "paint_driftwood", name = "Driftwood", color = "b9aa98"},
	{id = "paint_amelia", name = "Amelia Teal", color = "3a9a9a"},
	{id = "paint_coquina", name = "Coquina", color = "d8c3a0"},
	{id = "paint_nassau", name = "Old Nassau Orange", color = "e07a2e"},
	{id = "paint_phillybrick", name = "Market Street Brick", color = "9c4a3a"},
	{id = "paint_buggy", name = "Buggy Black", color = "2b2b30"},
	{id = "paint_union", name = "Union Blue", color = "2f3f6b"},
	{id = "paint_allegheny", name = "Allegheny Mist", color = "9aa7a8"},
	{id = "paint_steelcity", name = "Steel City Gold", color = "e0b030"},
	{id = "paint_buckeye", name = "Buckeye Red", color = "b03a32"},
	{id = "paint_threerivers", name = "Three Rivers Green", color = "4f7d5c"},
	{id = "paint_cornsilk", name = "Corn Silk", color = "eadb9a"},
	{id = "paint_riverbluff", name = "River Bluff", color = "7a8a6a"},
	{id = "paint_cedar", name = "Cedar River", color = "8a4a32"},
	{id = "paint_tama", name = "Tama Concrete", color = "c9c3b5"},
	{id = "paint_campanile", name = "Campanile Brick", color = "a04436"},
	{id = "paint_loess", name = "Loess Hills", color = "b59a6a"},
	{id = "paint_prairiedusk", name = "Prairie Dusk", color = "9a7f9e"},
	{id = "paint_platte", name = "Platte Sandbar", color = "d6c39a"},
	{id = "paint_frontier", name = "Frontier Tan", color = "c49a6a"},
	{id = "paint_summit", name = "Summit Granite", color = "b08a7a"},
	{id = "paint_reddesert", name = "Red Desert", color = "a8563a"},
	{id = "paint_greenriver", name = "Green River", color = "3f7a6a"},
	{id = "paint_saltlake", name = "Salt Lake White", color = "f2efe6"},
	{id = "paint_loneliest", name = "Loneliest Road", color = "6f6a66"},
	{id = "paint_toiyabe", name = "Toiyabe Silver", color = "b9bec4"},
	{id = "paint_tahoe", name = "Tahoe Blue", color = "1f6fa8"},
	{id = "paint_landsend", name = "Land's End Fog", color = "c7cdd0"},
	{id = "paint_mile0", name = "Mile Zero White", color = "eeeae0"},
	{id = "paint_muskwa", name = "Muskwa River", color = "5f7f8c"},
	{id = "paint_stonesheep", name = "Stone Sheep", color = "6e6660"},
	{id = "paint_jade", name = "Muncho Jade", color = "2f9a86"},
	{id = "paint_hotspring", name = "Hot Spring Steam", color = "cfe0dc"},
	{id = "paint_signpost", name = "Sign Post Green", color = "3d6b45"},
	{id = "paint_nisutlin", name = "Nisutlin Bay", color = "3e6fa0"},
	{id = "paint_klondike", name = "Klondike Gold", color = "d9a933"},
	{id = "paint_kluane", name = "Kluane Ice", color = "9cc8dc"},
	{id = "paint_icefield", name = "Icefield Blue", color = "c9e4ef"},
	{id = "paint_beringia", name = "Beringia Tundra", color = "8a8f5e"},
	{id = "paint_tanana", name = "Tanana Silt", color = "a8a090"},
	{id = "paint_endofhwy", name = "End of the Highway", color = "7c3b2f"},
	{id = "paint_candycane", name = "Candy Cane", color = "d8333f"},
	{id = "paint_aurora", name = "Aurora Green", color = "54e0a0"},
	{id = "paint_paia", name = "Pa'ia Storefront", color = "e0a95a"},
	{id = "paint_hookipa", name = "Ho'okipa Surf", color = "2fb5c8"},
	{id = "paint_twinfalls", name = "Twin Falls Mist", color = "b9e2d6"},
	{id = "paint_eucalyptus", name = "Rainbow Eucalyptus", color = "8f6fb0"},
	{id = "paint_taro", name = "Taro Leaf", color = "4c8a3a"},
	{id = "paint_wailua", name = "Wailua Coral", color = "e9846a"},
	{id = "paint_threebears", name = "Three Bears Moss", color = "6c9a4a"},
	{id = "paint_nahiku", name = "Nahiku Coconut", color = "8a5a36"},
	{id = "paint_blacksand", name = "Black Sand", color = "2e2c30"},
	{id = "paint_hanabay", name = "Hana Bay Blue", color = "1e7fb0"},
	{id = "paint_hamoa", name = "Hamoa Sand", color = "e8d3a6"},
	{id = "paint_plumeria", name = "Plumeria Pink", color = "f3a6c0"},
	{id = "paint_oheo", name = "'Ohe'o Pools", color = "3aa08f"},
	{id = "paint_johnston", name = "Johnston Canyon Mist", color = "b8d4d0"},
	{id = "paint_louise", name = "Lake Louise", color = "3fb5b5"},
	{id = "paint_hector", name = "Hector Green", color = "4f9a7a"},
	{id = "paint_bowlake", name = "Num-Ti-Jah Red", color = "b8473a"},
	{id = "paint_peyto", name = "Peyto Blue", color = "2aa7d8"},
	{id = "paint_mistaya", name = "Mistaya Slate", color = "6a7682"},
	{id = "paint_crossing", name = "Saskatchewan Crossing", color = "b07a4a"},
	{id = "paint_weeping", name = "Weeping Wall Ice", color = "cfe6ee"},
	{id = "paint_athabasca", name = "Athabasca Glacier", color = "a9cfe0"},
	{id = "paint_sunwapta", name = "Sunwapta Spruce", color = "2f5a42"},
	{id = "paint_quartzite", name = "Quartzite", color = "c9b8a8"},
	{id = "paint_pyramid", name = "Pyramid Mountain", color = "c0643f"},
	{id = "paint_artists", name = "Artists Palette", color = "c48ab0"},
	{id = "paint_dunes", name = "Mesquite Dunes", color = "e3c58e"},
	{id = "paint_panamint", name = "Panamint Dusk", color = "8a6a9a"},
	{id = "paint_whitney", name = "Mount Whitney", color = "8f9aa8"},
	{id = "paint_alabama", name = "Alabama Hills", color = "c9925a"},
	{id = "paint_inyo", name = "Inyo Sky", color = "4f8fd0"},
	{id = "paint_bristlecone", name = "Bristlecone", color = "a8834f"},
	{id = "paint_bishop", name = "Bishop Creek Aspen", color = "e8b830"},
	{id = "paint_mammoth", name = "Mammoth Powder", color = "e4eef4"},
	{id = "paint_junelake", name = "June Lake", color = "2f7f9a"},
	{id = "paint_mono", name = "Mono Tufa", color = "d8ceb8"},
	{id = "paint_tioga", name = "Tioga Pass", color = "5a6f80"},
	{id = "paint_tuolumne", name = "Tuolumne Meadows", color = "8aa85a"},
	{id = "paint_olmsted", name = "Olmsted Granite", color = "b8b2a6"},
	{id = "paint_halfdome", name = "Half Dome Alpenglow", color = "e8946a"},
	{id = "paint_silvaner", name = "Silvaner Gold", color = "e3cf7a"},
	{id = "paint_spapark", name = "Spa Park Green", color = "6fa86a"},
	{id = "paint_orangery", name = "Orangery", color = "f0a040"},
	{id = "paint_limewood", name = "Limewood", color = "e3cfa0"},
	{id = "paint_rothenburg", name = "Rothenburg Red", color = "b8402e"},
	{id = "paint_falcon", name = "Falcon Grey", color = "8a8478"},
	{id = "paint_cloister", name = "Cloister Stone", color = "c9bfa8"},
	{id = "paint_gable", name = "Gable Pink", color = "e9a3a8"},
	{id = "paint_suevite", name = "Suevite", color = "9a9690"},
	{id = "paint_harburg", name = "Castle Ochre", color = "d0a24c"},
	{id = "paint_danube", name = "Danube Blue", color = "3f7fb5"},
	{id = "paint_fugger", name = "Fugger Gold", color = "c9a23a"},
	{id = "paint_friedberg", name = "Friedberg Plum", color = "7a4a6e"},
	{id = "paint_lech", name = "Lech Turquoise", color = "4fb3b0"},
	{id = "paint_pfaffenwinkel", name = "Pfaffenwinkel Meadow", color = "7cbf5a"},
	{id = "paint_rococo", name = "Rococo Pink", color = "f2c4cf"},
	{id = "paint_ludwig", name = "Ludwig Blue", color = "2f4f9e"},
	{id = "paint_lute", name = "Lute Maple", color = "c98a4a"},
	{id = "paint_petal", name = "Cherry Petal", color = "f4b8c8"},
	{id = "paint_fairground", name = "Fairground Red", color = "e04a3a"},
	{id = "paint_leafpile", name = "Leaf Pile", color = "d2782e"},
	{id = "paint_snowday", name = "Snow Day", color = "cfe0f0"},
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
	{id = "decal_kite", name = "Dune Kite", texture = "res://art/vehicles/decal_kite.png"},
	{id = "decal_liveoak", name = "Live Oak", texture = "res://art/vehicles/decal_liveoak.png"},
	{id = "decal_turtle", name = "Sea Turtle", texture = "res://art/vehicles/decal_turtle.png"},
	{id = "decal_lh", name = "Highway Marker", texture = "res://art/vehicles/decal_lh.png"},
	{id = "decal_corn", name = "Corn Cob", texture = "res://art/vehicles/decal_corn.png"},
	{id = "decal_beehive", name = "Beehive", texture = "res://art/vehicles/decal_beehive.png"},
	{id = "decal_milepost", name = "Milepost", texture = "res://art/vehicles/decal_milepost.png"},
	{id = "decal_aurora", name = "Northern Lights", texture = "res://art/vehicles/decal_aurora.png"},
	{id = "decal_northpole", name = "North Pole", texture = "res://art/vehicles/decal_northpole.png"},
	{id = "decal_plumeria", name = "Plumeria", texture = "res://art/vehicles/decal_plumeria.png"},
	{id = "decal_gecko", name = "Gecko", texture = "res://art/vehicles/decal_gecko.png"},
	{id = "decal_rainbow", name = "Maui Rainbow", texture = "res://art/vehicles/decal_rainbow.png"},
	{id = "decal_mapleleaf", name = "Maple Leaf", texture = "res://art/vehicles/decal_mapleleaf.png"},
	{id = "decal_glacier", name = "Glacier", texture = "res://art/vehicles/decal_glacier.png"},
	{id = "decal_thermometer", name = "Big Thermometer", texture = "res://art/vehicles/decal_thermometer.png"},
	{id = "decal_halfdome", name = "Half Dome", texture = "res://art/vehicles/decal_halfdome.png"},
	{id = "decal_pretzel", name = "Pretzel", texture = "res://art/vehicles/decal_pretzel.png"},
	{id = "decal_castle", name = "Fairy-Tale Castle", texture = "res://art/vehicles/decal_castle.png"},
	{id = "decal_edelweiss", name = "Edelweiss", texture = "res://art/vehicles/decal_edelweiss.png"},
	{id = "decal_visa", name = "Entry Stamp", texture = "res://art/vehicles/decal_visa.png"},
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
	{id = "challenges_10", name = "Beat the Clock", desc = "Win 10 typing challenges on the road", stat = "challenges", goal = 10, feet = 7500},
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
	{id = "trip_15", name = "Atlantic Coast", desc = "Drive the Atlantic Coast, Cape Hatteras to St. Augustine", stat = "drove_atlantic", goal = 1, feet = 50000},
	{id = "trip_16", name = "The Main Street of America", desc = "Drive the Lincoln Highway, Times Square to San Francisco", stat = "drove_lincoln", goal = 1, feet = 50000},
	{id = "trip_17", name = "North to Alaska", desc = "Drive the Alaska Highway, Dawson Creek to Fairbanks", stat = "drove_alaska", goal = 1, feet = 50000},
	{id = "trip_18", name = "Hana Hou!", desc = "Drive the Road to Hana, Kahului to Kipahulu", stat = "drove_hana", goal = 1, feet = 50000},
	{id = "trip_19", name = "Ice and Sky", desc = "Drive the Icefields Parkway, Banff to Jasper", stat = "drove_icefields", goal = 1, feet = 50000},
	{id = "trip_20", name = "Fire and Granite", desc = "Drive Death Valley to Yosemite, Badwater to Yosemite Valley", stat = "drove_sierra", goal = 1, feet = 50000},
	{id = "trip_21", name = "Wanderlust", desc = "Drive the Romantic Road, Würzburg to Füssen", stat = "drove_romantic", goal = 1, feet = 50000},
	{id = "all_trips", name = "See the USA", desc = "Finish every trip at least once", stat = "trips_seen", goal = -1, item = "hat_stars"},
	{id = "weeks_1", name = "Challenge Accepted", desc = "Do a weekly challenge", stat = "weeks", goal = 1, feet = 10000},
	{id = "weeks_10", name = "Week After Week", desc = "Do 10 weekly challenges", stat = "weeks", goal = 10, item = "paint_weekender"},
	{id = "weeks_spring", name = "Petal Sprint", desc = "Do a weekly challenge in the spring (April or May)", stat = "weeks_spring", goal = 1, item = "paint_petal"},
	{id = "weeks_summer", name = "Fair Tickets", desc = "Do a weekly challenge in the summer (June to August)", stat = "weeks_summer", goal = 1, item = "paint_fairground"},
	{id = "weeks_autumn", name = "Leaf Pile", desc = "Do a weekly challenge in the autumn (September to November)", stat = "weeks_autumn", goal = 1, item = "paint_leafpile"},
	{id = "weeks_winter", name = "Snow Day", desc = "Do a weekly challenge in the winter (December to March)", stat = "weeks_winter", goal = 1, item = "paint_snowday"},
	{id = "states_5", name = "State Line", desc = "Pass a stop in 5 different states", stat = "states", goal = 5, feet = 5000},
	{id = "states_10", name = "State Hopper", desc = "Pass a stop in 10 different states", stat = "states", goal = 10, item = "decal_stickers"},
	{id = "states_20", name = "Across America", desc = "Pass a stop in 20 different states", stat = "states", goal = 20, item = "paint_atlas"},
	{id = "states_all", name = "Every State on the Map", desc = "Pass a stop in every state the trips go through", stat = "states", goal = -1, feet = 100000},
	{id = "passport_page", name = "Full Page", desc = "Fill a whole page of your passport with stamps", stat = "passport_pages", goal = 1, item = "decal_visa"},
	{id = "passport_book", name = "Well Travelled", desc = "Fill every page of your passport", stat = "passport_pages", goal = -1, item = "extra_passport"},
	{id = "roads_10", name = "Road Collector", desc = "Drive on 10 different numbered roads", stat = "roads", goal = 10, feet = 10000},
	{id = "roads_25", name = "Shield Spotter", desc = "Drive on 25 different numbered roads", stat = "roads", goal = 25, item = "paint_interstate"},
	{id = "souvenirs_10", name = "Gift Shop Regular", desc = "Pick up 10 souvenirs along the road", stat = "souvenirs", goal = 10, feet = 10000},
	{id = "souvenirs_all", name = "Knick-Knack Shelf", desc = "Pick up every souvenir on the trips", stat = "souvenirs", goal = -1, feet = 100000},
	{id = "roads_all", name = "Every Road on the Map", desc = "Drive on every numbered road the trips take", stat = "roads", goal = -1, feet = 100000},
	{id = "towns_100", name = "Small-Town America", desc = "Pass 100 towns along the road", stat = "towns", goal = 100, feet = 10000},
	{id = "towns_1000", name = "Main Street", desc = "Pass 1,000 towns along the road", stat = "towns", goal = 1000, item = "paint_mainstreet"},
	{id = "towns_5000", name = "Every Town Has a Story", desc = "Pass 5,000 towns along the road", stat = "towns", goal = 5000, feet = 100000},
	{id = "fish_1", name = "Gone Fishin'", desc = "Catch a fish (right-click your buddy and pick Go fishing)", stat = "fish", goal = 1, feet = 1000},
	{id = "fish_10", name = "Tackle Box", desc = "Catch 10 different kinds of fish", stat = "fish", goal = 10, item = "paint_bassboat"},
	{id = "plates_1", name = "I Spy", desc = "Spot a licence plate: click a car with a glinting plate as it goes by", stat = "plates", goal = 1, feet = 1000},
	{id = "plates_25", name = "Plate Spotter", desc = "Spot plates from 25 different places", stat = "plates", goal = 25, item = "paint_plateyellow"},
	{id = "critters_1", name = "Spotted!", desc = "Log an animal in the field guide: click a glinting one by the road", stat = "critters", goal = 1, feet = 1000},
	{id = "critters_15", name = "Park Ranger", desc = "Log 15 different animals in the field guide", stat = "critters", goal = 15, item = "paint_ranger"},
	{id = "critters_all", name = "Field Guide Complete", desc = "Log every animal in the field guide, legends and all", stat = "critters", goal = -1, feet = 100000},
	{id = "legends", name = "Believer", desc = "See both of the road's legends with your own eyes", stat = "legends", goal = -1, feet = 25000},
	{id = "shells_1", name = "Beachcomber", desc = "Pick up a shell washed up by the road", stat = "shells", goal = 1, feet = 500},
	{id = "shells_8", name = "She Sells Seashells", desc = "Find 8 different kinds of shell", stat = "shell_kinds", goal = 8, item = "paint_seashell"},
	{id = "shells_all", name = "Shell Collector", desc = "Find every kind of shell, on every coast", stat = "shell_kinds", goal = -1, feet = 30000},
	{id = "junonia", name = "In the Paper", desc = "Find a junonia, the rarest shell on the Gulf", stat = "junonia", goal = 1, feet = 5000},
	{id = "strays_1", name = "Finders Keepers", desc = "Catch a stray kite blowing by on a breezy day", stat = "strays", goal = 1, feet = 1000},
	{id = "kites_6", name = "High Flyer", desc = "Have 6 different kites", stat = "kites", goal = 6, item = "paint_skyhigh"},
	{id = "kites_all", name = "Kite Festival", desc = "Have every kite there is", stat = "kites", goal = -1, feet = 20000},
	{id = "tricks_1", name = "Loop the Loop", desc = "Loop the loop with your kite", stat = "kite_tricks", goal = 1, feet = 300},
	{id = "tricks_50", name = "Stunt Pilot", desc = "Do 50 kite tricks", stat = "kite_tricks", goal = 50, feet = 5000},
	{id = "fireflies_1", name = "Lightning Bug", desc = "Catch a firefly on a summer night", stat = "fireflies", goal = 1, feet = 500},
	{id = "jars_1", name = "Jar of Stars", desc = "Fill a jar with fireflies and let them go", stat = "jars", goal = 1, feet = 2000},
	{id = "jars_10", name = "Summer Nights", desc = "Fill and let go 10 jars of fireflies", stat = "jars", goal = 10, item = "paint_mason"},
	{id = "smores_1", name = "Happy Camper", desc = "Roast a marshmallow golden at camp and make a s'more", stat = "smores", goal = 1, feet = 1000},
	{id = "smores_25", name = "S'more Please", desc = "Make 25 s'mores by the campfire", stat = "smores", goal = 25, item = "paint_toasted"},
	{id = "roast_5", name = "Master Roaster", desc = "Roast 5 golden marshmallows in a row", stat = "roast_best", goal = 5, feet = 5000},
	{id = "burnt_1", name = "Flambé", desc = "Let a marshmallow catch fire", stat = "burnt", goal = 1, feet = 200},
	{id = "rainbows_1", name = "Somewhere Over", desc = "Find the pot of gold at the end of a rainbow", stat = "rainbows", goal = 1, feet = 1000},
	{id = "rainbows_10", name = "Rainbow Chaser", desc = "Find 10 pots of gold at the ends of rainbows", stat = "rainbows", goal = 10, item = "paint_leprechaun"},
	{id = "doubles_1", name = "Double Rainbow", desc = "See a double rainbow, all the way across the sky", stat = "doubles", goal = 1, feet = 3000},
	{id = "moonbows_1", name = "Moonbow", desc = "Find the pot of gold at the end of a moonbow, after rain on a moonlit night", stat = "moonbows", goal = 1, feet = 5000},
	{id = "clouds_1", name = "Head in the Clouds", desc = "Spot a shape in the clouds", stat = "clouds", goal = 1, feet = 500},
	{id = "clouds_10", name = "Cloud Nine", desc = "Spot 10 different shapes in the clouds", stat = "clouds", goal = 10, item = "paint_cumulus"},
	{id = "clouds_all", name = "Cloud Atlas", desc = "Spot every shape in the clouds", stat = "clouds", goal = -1, feet = 20000},
	{id = "stubs_1", name = "Date Night", desc = "Watch a film at a drive-in after dark", stat = "stubs", goal = 1, feet = 1000},
	{id = "stubs_6", name = "Double Feature", desc = "See 6 different films at drive-ins", stat = "stubs", goal = 6, item = "paint_marquee"},
	{id = "stubs_all", name = "Film Critic", desc = "See every film showing at the drive-ins", stat = "stubs", goal = -1, feet = 20000},
	{id = "washes_1", name = "Squeaky Clean", desc = "Get your ride washed at a car wash by the road", stat = "washes", goal = 1, feet = 1000},
	{id = "washes_20", name = "Showroom Shine", desc = "Go through 20 car washes", stat = "washes", goal = 20, item = "paint_showroom"},
	{id = "filthy_1", name = "Dust Bowl", desc = "Let your ride get completely filthy", stat = "filthy", goal = 1, feet = 500},
	{id = "trinkets_1", name = "Bargain Hunter", desc = "Buy a knick-knack at a yard sale by the road", stat = "trinkets", goal = 1, feet = 1000},
	{id = "trinkets_10", name = "Collector", desc = "Fill your cabinet with 10 knick-knacks from yard sales", stat = "trinkets", goal = 10, item = "paint_fleamarket"},
	{id = "trinkets_all", name = "One of Everything", desc = "Find every knick-knack at the yard sales", stat = "trinkets", goal = -1, feet = 50000},
	{id = "quiz_1", name = "Pop Quiz", desc = "Answer a state line quiz right (crossing into a new state)", stat = "quiz_right", goal = 1, feet = 1000},
	{id = "quiz_25", name = "Honor Roll", desc = "Answer 25 state line quizzes right", stat = "quiz_right", goal = 25, item = "paint_chalkboard"},
	{id = "quiz_streak", name = "Know-It-All", desc = "Answer 10 state line quizzes right in a row", stat = "quiz_best", goal = 10, feet = 20000},
	{id = "ispy_1", name = "Little Eye", desc = "Win a game of I Spy: click something by the road that fits your buddy's clue", stat = "ispy", goal = 1, feet = 1000},
	{id = "ispy_20", name = "Eagle Eye", desc = "Win 20 games of I Spy", stat = "ispy", goal = 20, item = "paint_eagleeye"},
	{id = "packages_1", name = "Special Delivery", desc = "Catch a care package dropped by a banner plane before it lands", stat = "packages", goal = 1, feet = 1000},
	{id = "packages_15", name = "Air Mail", desc = "Catch 15 care packages from banner planes", stat = "packages", goal = 15, item = "paint_airmail"},
	{id = "guests_1", name = "Thumbs Up", desc = "Give a hitchhiker a lift: click someone with their thumb out by the road", stat = "guests", goal = 1, feet = 1000},
	{id = "guests_8", name = "Good Samaritan", desc = "Give 8 different hitchhikers a lift", stat = "guests", goal = 8, item = "paint_thumbsup"},
	{id = "guests_all", name = "Full Guestbook", desc = "Give everyone who hitches a lift, even the one from very far away", stat = "guests", goal = -1, feet = 50000},
	{id = "bingo_1", name = "BINGO!", desc = "Get a line on the road bingo card (right-click your buddy, Road bingo)", stat = "bingos", goal = 1, feet = 1000},
	{id = "bingo_25", name = "Bingo Hall", desc = "Get 25 lines on road bingo cards", stat = "bingos", goal = 25, item = "paint_dauber"},
	{id = "blackout", name = "Blackout", desc = "Mark every square on a day's bingo card", stat = "blackouts", goal = 1, feet = 50000},
	{id = "plates_all", name = "The Whole Board", desc = "Spot a plate from every state, DC, and the Canadian ones on the way", stat = "plates", goal = -1, feet = 100000},
	{id = "fixes_1", name = "Roadside Assistance", desc = "Fix a mishap on the road (just keep typing, or click your buddy to help)", stat = "fixes", goal = 1, feet = 1000},
	{id = "fixes_10", name = "Grease Monkey", desc = "Fix 10 mishaps on the road", stat = "fixes", goal = 10, item = "paint_towtruck"},
	{id = "fix_kinds", name = "Seen It All", desc = "Fix every kind of mishap (some only happen to some rides)", stat = "fix_kinds", goal = -1, feet = 50000},
	{id = "fish_all", name = "Master Angler", desc = "Catch every kind of fish in the Fish log", stat = "fish", goal = -1, feet = 100000},
	{id = "wishes_1", name = "Wish Upon a Star", desc = "Click a shooting star in the night sky to make a wish", stat = "wishes", goal = 1, feet = 1000},
	{id = "wishes_25", name = "Starry-Eyed", desc = "Make 25 wishes on shooting stars", stat = "wishes", goal = 25, item = "paint_stardust"},
	{id = "sky_5", name = "Stargazer", desc = "See 5 things for the Night sky log: meteor showers, full moons, the northern lights", stat = "sky", goal = 5, feet = 10000},
	{id = "sky_all", name = "Every Night Sky", desc = "Fill the whole Night sky log", stat = "sky", goal = -1, feet = 100000},
	{id = "gifts_1", name = "Souvenir Shopper", desc = "Buy something from a gift shop (in the Collection, or Gift shop under the garage)", stat = "gifts", goal = 1, feet = 1000},
	{id = "gifts_all", name = "Bought the Whole Store", desc = "Buy everything from every trip's gift shop", stat = "gifts", goal = -1, feet = 100000},
	{id = "all_vehicles", name = "Full Garage", desc = "Own every vehicle", stat = "vehicles_owned", goal = -1, item = "suit_royal"},
]

## Companions that trot along behind your ride (art/pets/<kind>_<pose>.png).
const PETS := [
	{id = "pet_none", name = "No Companion", free = true, kind = ""},
	{id = "pet_dog", name = "Road Dog", kind = "dog", desc = "A friendly mutt with a red collar, found waiting by a filling station on Route 66."},
	{id = "pet_cat", name = "Riverboat Cat", kind = "cat", desc = "A ginger cat who hopped off a riverboat at Hannibal and decided to come along."},
	{id = "pet_raccoon", name = "Raccoon", kind = "raccoon", desc = "A masked bandit from the north woods, very interested in your snacks."},
	{id = "pet_puffin", name = "Atlantic Puffin", kind = "puffin", desc = "A little puffin with a bright striped beak, who waddled up the dock at Bar Harbor."},
	{id = "pet_marmot", name = "Whistling Marmot", kind = "marmot", desc = "A plump yellow-bellied marmot who whistled hello from the rocks on Trail Ridge Road."},
	{id = "pet_jackrabbit", name = "Jackrabbit", kind = "jackrabbit", desc = "A long-eared jackrabbit from the desert grass outside Marfa, quick as anything."},
	{id = "pet_goose", name = "Farm Goose", kind = "goose", desc = "A Canada goose off a farm pond in Iowa, loud but loyal."},
	{id = "pet_otter", name = "Sea Otter", kind = "otter", desc = "A whiskery sea otter from the kelp beds of Monterey Bay, who'd rather ride than swim."},
	{id = "pet_gator", name = "Baby Gator", kind = "gator", desc = "A little alligator from the Everglades, all grin. Keep your fingers clear."},
	{id = "pet_bison", name = "Bison Calf", kind = "bison", desc = "A gingery bison calf that wandered over from the herd in the Lamar Valley."},
	{id = "pet_pelican", name = "Brown Pelican", kind = "pelican", desc = "A pelican from the Outer Banks with a bill big enough for your lunch."},
	{id = "pet_prairiedog", name = "Prairie Dog", kind = "prairiedog", desc = "A prairie dog from the plains below Chimney Rock, always up on the lookout."},
	{id = "pet_husky", name = "Sled Husky", kind = "husky", desc = "A blue-eyed husky from a sled team at Muncho Lake, who'd run all day if you let it."},
	{id = "pet_nene", name = "Nene", kind = "nene", desc = "Hawaii's own goose, rare and gentle, who walked out of the ferns at Hana and stayed."},
	{id = "pet_goat", name = "Mountain Goat", kind = "goat", desc = "A shaggy white goat with little black horns, who hopped down off the rocks by the Athabasca Glacier."},
	{id = "pet_roadrunner", name = "Roadrunner", kind = "roadrunner", desc = "A streaky roadrunner from Furnace Creek, who can outrun the buggy and knows it."},
]

const SLOTS := {
	"vehicle": VEHICLES,
	"hat": HATS,
	"suit": SUITS,
	"extra": EXTRAS,
	"paint": PAINTS,
	"decal": DECALS,
	"pet": PETS,
}

const DEFAULT_LOADOUT := {
	"vehicle": "feet",
	"hat": "hat_none",
	"suit": "suit_jumpsuit",
	"extra": "extra_none",
	"paint": "paint_red",
	"decal": "decal_none",
	"pet": "pet_none",
}


## A paint's colour at `time` (seconds) with `darkness` outside (0 day, 1
## night). Besides a plain hex colour: "rainbow" cycles through the colours,
## "shift:a:b" slowly turns from one colour to the other and back,
## "pearl:c" shimmers, "flake:c" glints now and then like metal flake, and
## "glow:c" grows brighter after dark.
static func paint_now(color: String, time: float, darkness := 0.0) -> Color:
	if color == "rainbow":
		return Color.from_hsv(fmod(time * 0.15, 1.0), 0.65, 0.95)
	var parts := color.split(":")
	if parts.size() < 2:
		return Color(color)
	var base := Color(parts[1])
	match parts[0]:
		"shift":
			return base.lerp(Color(parts[2]) if parts.size() > 2 else base, 0.5 + 0.5 * sin(time * 0.6))
		"pearl":
			var shimmer := 0.5 + 0.5 * sin(time * 1.3)
			return Color.from_hsv(fposmod(base.h + 0.04 * (shimmer - 0.5), 1.0), base.s * (0.85 + 0.15 * shimmer),
					minf(1.0, base.v * 1.04 + 0.04 * shimmer))
		"flake":
			return base.lightened(0.3 * pow(maxf(0.0, sin(time * 2.7)), 14.0))
		"glow":
			return base.darkened(0.15 * (1.0 - darkness)).lightened(0.35 * darkness * (0.9 + 0.1 * sin(time * 3.0)))
	return base


## A paint's colour standing still, for its swatch.
static func paint_swatch(color: String) -> Color:
	return paint_now(color, PI / 2.0 / 0.6, 0.0) if color.begins_with("shift:") else paint_now(color, 0.0, 0.0)


## Whether a paint changes as you look at it.
static func paint_moves(color: String) -> bool:
	return color == "rainbow" or ":" in color


static func find(slot: String, id: String) -> Dictionary:
	for item in SLOTS[slot]:
		if item.id == id:
			return item
	return {}


static func find_any(id: String) -> Dictionary:
	if _by_id.is_empty():
		for level in ENGINE_LEVELS:
			_by_id[level.id] = level
		# Backwards, so the first slot to list an id wins, as before.
		var slots := SLOTS.keys()
		slots.reverse()
		for slot in slots:
			var items: Array = SLOTS[slot].duplicate()
			items.reverse()
			for item in items:
				_by_id[item.id] = item
	return _by_id.get(id, {})


## Every item and engine level by id, built on first use; and the
## achievement that gives each item.
static var _by_id := {}
static var _achievement_items := {}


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
		"passport_pages":
			return Route.passport_pages().size()
		"souvenirs":
			return Souvenirs.reachable().size()
		"fish":
			return Fishing.FISH.size()
		"gifts":
			return GiftShop.items().size()
		"plates":
			return Plates.PLATES.size()
		"critters":
			return Wildlife.KINDS.size()
		"guests":
			return Hitchhikers.PEOPLE.size()
		"trinkets":
			return YardSale.TRINKETS.size()
		"stubs":
			return DriveIn.FILMS.size()
		"clouds":
			return Clouds.SHAPES.size()
		"kites":
			return Kites.KITES.size()
		"shell_kinds":
			return Seashells.SHELLS.size()
		"legends":
			return Wildlife.legends().size()
		"fix_kinds":
			return Mishaps.KINDS.size()
		"sky":
			return NightSky.sky_entries().size()
		"roads":
			var marks := {}
			for trip in Route.TRIPS:
				marks[trip.id] = Route.road_marks(trip)
			return Route.distinct_marks(marks)
	return VEHICLES.size()


## The achievement that unlocks an item, or {}.
static func achievement_for(item_id: String) -> Dictionary:
	if _achievement_items.is_empty():
		var achs := ACHIEVEMENTS.duplicate()
		achs.reverse()
		for ach in achs:
			_achievement_items[ach.get("item", "")] = ach
	return _achievement_items.get(item_id, {})
