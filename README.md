# Desktop Buddy

A little pixel-art pilot built with [Godot 4](https://godotengine.org) (4.4+) that lives on top of your other windows and is on a **road trip down Route 66**, from Chicago to the Santa Monica Pier. **Every key you type moves you along the road**: on foot, a key is one real step of about 2.5 feet. Reaching a town on the way unlocks vehicles, outfits, paint jobs and engine upgrades, and every new vehicle makes each key go farther: 4 ft on a skateboard, 6 ft on a bike, 10 ft in the car, all the way up to 50 ft on a dragon. Engine upgrades multiply that again.

## Quick start (Windows, no installs)

Every push builds a ready-to-run zip on GitHub: open the repository's **Actions** tab, then the latest **Windows build** run, and download **DesktopBuddy-windows** under *Artifacts*. Unzip it anywhere and run `DesktopBuddy.exe`. The zip includes `key_counter.exe`, so you don't need Python.

Pushing a tag such as `v1.0` also publishes the zip as a GitHub release.

> Some antivirus tools are suspicious of small programs that read the keyboard. If `key_counter.exe` gets blocked, delete it and set up Python as below. The game then uses `key_counter.py` instead.

## Setup from source (Windows)

1. Install **Godot 4.4 or newer** (the standard build; you don't need the .NET build).
2. Install **Python 3** from python.org and tick **"Add python.exe to PATH"** in the installer.
3. In this folder, open PowerShell and install the keyboard library:
   ```powershell
   python -m pip install -r tools\requirements.txt
   ```
4. Open Godot, click **Import**, select `project.godot`, and press **F5**.

The game starts the key counter automatically. The Garage shows whether it's connected.

## Controls

| Input | Action |
| --- | --- |
| Type anywhere | Move along the road; the buddy gets excited and speeds up |
| Left-drag | Pick up and throw |
| Rub the mouse over it | Pet it |
| Double-click | Vehicle trick: jump, honk, take off or loop, warp, breathe fire |
| Right-click (or the tray icon) | Menu: Garage, Pause the trip, Mute sounds, Start with Windows, Quit |
| Left-click the tray icon | Open the Garage |

## The road trip

The trip starts on Route 66: about 2,175 miles through 24 real towns, then on up the Pacific coast, down the Mississippi, coast to coast on I-90, down the Blue Ridge and the Natchez Trace, and along the Gulf Coast to Key West (below). The best vehicle you've unlocked sets how far each key takes you (whichever one you're riding), and engine upgrades multiply it (x1.4, x1.9, then x2.5), so the trip speeds up as you go: about 15,000 keys to reach the skateboard in Cicero, about 55,000 to get the car in Joliet, and about 550,000 for the whole of Route 66. At 10,000 keys a day, that's under two months. On later laps, the dragon with the Rocket Engine goes 125 ft per key.

| Vehicle | Feet per key (before engine upgrades) |
| --- | --- |
| On Foot | 2.5 |
| Skateboard | 4 |
| Bicycle | 6 |
| Little Car | 10 |
| Sailboat | 12 |
| Surfboard | 15 |
| Paddle Steamer | 18 |
| Prop Plane | 20 |
| Hot Air Balloon | 22 |
| Magic Carpet | 25 |
| Airboat | 28 |
| Snowmobile | 30 |
| Flying Saucer | 35 |
| Dragon | 50 |
 The Garage's **Trip** tab has a road map of the route, drawn from real geography (state outlines, coast, lakes, rivers, parks, interstates, towns and summits from [Natural Earth](https://www.naturalearthdata.com)'s public-domain data). On a trip too wide to read at that size (I-90, coast to coast), the small map shows the stretch around your buddy instead, and follows them along. Click it, or **Open big map**, for a large window you can resize or maximise: the map is redrawn sharp at any size, with room for more names. On the big map, scroll (or pinch, or double-click, or use the **+** and **−** buttons) to zoom in up to 6×, drag to move around, and **Reset** to see the whole trip again; zoomed in, more detail fades in: national parks and monuments, interstates with their number signs, every Route 66 stop's name, every river's name, named mountains with their heights, and more and smaller towns the further in you go. Click a stop or a starred sight for a card about it (a stop's card says how far away it is and what it unlocks), and press **Follow me** to keep your buddy in the middle of the map as you travel. **Save** keeps the map as you see it, zoomed or not, as a PNG in your Pictures folder (under *Desktop Buddy*). It shows the states and their borders, the Pacific coast and Lake Michigan, the Mississippi, Missouri, Rio Grande and Colorado rivers, Great Salt Lake and Lake Mead, the Rockies and other mountains, the deserts and plains, starred sights like the Grand Canyon, Arches, Hoover Dam and Meramec Caverns, and towns and cities around the road. Zoomed out, only the sights, regions and cities near the trip you're on are named, so the other trips' don't crowd it; zoom in to see them all. Names never overlap: each finds the nearest free spot, and the less important ones are left off where there's no room (a region's name stays close to the place it names, or is left off). The road you've driven is red, with your buddy (in your look and outfit) where you are now. Below the map is a list of every stop with what it unlocks. On the desktop, a strip of road runs along the taskbar under the buddy, with roadside scenery for the part of the trip you're on: farms in Illinois and Missouri, prairie windmills in Oklahoma and Texas, cacti and mesas in the desert, and palm trees in California. It drifts past as you type. On the water (the Sailboat, Paddle Steamer and Surfboard) the scenery is the far bank of the river instead of the road.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Cicero, IL | 7 | Skateboard |
| Willowbrook, IL | 22 | Bicycle |
| Joliet, IL | 45 | Little Car |
| Pontiac, IL | 100 | Red Cap |
| Springfield, IL | 200 | Top Hat, Ocean Blue paint |
| St. Louis, MO | 300 | Sailboat |
| Rolla, MO | 405 | Racing Suit |
| Springfield, MO | 515 | Tuned Engine, Lime Green paint |
| Joplin, MO | 585 | Beanie |
| Tulsa, OK | 695 | Sunglasses, Racing Stripe |
| Oklahoma City, OK | 800 | Prop Plane |
| Amarillo, TX | 1,060 | Taxi Yellow paint, Aviator Jacket |
| Tucumcari, NM | 1,170 | Bubblegum paint, Aviator Goggles |
| Albuquerque, NM | 1,345 | Magic Carpet |
| Gallup, NM | 1,485 | Pirate Hat, Turbo Engine |
| Holbrook, AZ | 1,580 | Wizard Hat |
| Winslow, AZ | 1,610 | Flying Saucer (Meteor Crater!) |
| Flagstaff, AZ | 1,670 | Tuxedo, Space Suit |
| Williams, AZ | 1,700 | Lucky Number 7, Silver paint |
| Kingman, AZ | 1,820 | Knight Armour, Scarf |
| Needles, CA | 1,880 | Midnight paint, Racing Helmet |
| Barstow, CA | 2,025 | Rocket Engine |
| San Bernardino, CA | 2,100 | Crown |
| Santa Monica, CA | 2,175 | Dragon, and the end of the trail |

**Trip log:** the Garage's **Stats** tab keeps a log of the last 14 days of the trip: how many miles you went each day, from where to where, and the stops you passed.

**Where I've been:** the **Stats** tab draws every trip on one map of the lower 48: the roads you've driven in red, the ones still to drive dotted, a stamp at each postcard stop you've collected and a dot where you are now, with your miles, trips, states and postcards counted up. **Save image** saves it as a picture next to your postcards.

**Year in review:** the **Stats** tab also has a card for the year: keys typed, miles on the road, towns passed, trips finished, postcards collected, your longest streak, your best day and your favourite ride (the vehicle that went furthest), a bar for each month (the busiest in gold) and your buddy in their outfit. Pick an earlier year from the menu (months are kept for two years), and **Save image** to keep it as a PNG next to your postcards. **Save as postcard** makes a version for sharing: the year written on the back of a postcard of the last big stop you reached that year, with "Greetings from the road!" and your buddy on the stamp.

**Postcards:** each of the big stops gives you a pixel-art postcard, 32 in all: on Route 66, the skyline on the lake in Chicago, the Gateway Arch, a windmill and an oil pump in the wheat, Cadillac Ranch, balloons over the Sandias, snowy peaks over the pines, and the pier at sunset; up the coast, Bixby Creek Bridge, the Golden Gate in the fog, the redwoods, Haystack Rock and Seattle under Mount Rainier; down the river, stepping stones at the Mississippi's source, the Stone Arch Bridge in Minneapolis, Tom Sawyer's fence in Hannibal, Beale Street at night and the balconies of the French Quarter; on I-90, a tall ship in Boston Harbor, Niagara Falls, the Corn Palace, Mount Rushmore and a fly fisher under Montana's big sky; on the Blue Ridge and the Trace, Skyline Drive, Mabry Mill, Asheville, Nashville and Natchez; on the Gulf Coast, New Orleans, Pensacola, the Everglades, Miami and Key West. They're kept in the Garage's **Postcards** tab, with the day you got each one. Click one to see it twice as big, with a note from your buddy on the back, and **Save image** to keep it as a PNG in your Pictures folder (under *Desktop Buddy*).

**The Pacific Coast Highway:** after Santa Monica, the trip carries on north up the coast for about 1,400 miles to Seattle, along Highway 1 and US 101 through Big Sur, San Francisco, the redwoods and the Oregon coast. It has its own map (the Garage switches to it, drawn with the road following the coast), its own roadside scenery (lighthouses, then fir forest and ferns) and roadside adventures (sea otters, banana slugs, whales), and its own rewards: 4 hats, 2 outfits, 3 extras, 3 car decals and 10 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Malibu, CA | 20 | Sunset Orange paint |
| Santa Barbara, CA | 95 | Sun Visor |
| San Luis Obispo, CA | 190 | Big Wave decal |
| San Simeon, CA | 235 | Seafoam paint |
| Big Sur, CA | 300 | Flower Lei |
| Monterey, CA | 330 | Sailor Cap |
| Santa Cruz, CA | 375 | Surfboard, Boardwalk Blue paint |
| San Francisco, CA | 450 | Golden Gate paint |
| Bodega Bay, CA | 515 | Raincoat |
| Mendocino, CA | 610 | Harbor Fog paint |
| Leggett, CA | 665 | Ranger Hat |
| Eureka, CA | 760 | Redwood paint, Snowy Peaks decal |
| Crescent City, CA | 845 | Tide Pool paint |
| Brookings, OR | 870 | Camera |
| Coos Bay, OR | 975 | Sand Dune paint |
| Florence, OR | 1,025 | Rain Hat |
| Newport, OR | 1,075 | Deep Sea paint |
| Cannon Beach, OR | 1,190 | Binoculars |
| Astoria, OR | 1,220 | Evergreen paint |
| Olympia, WA | 1,340 | Starfish decal |
| Seattle, WA | 1,400 | Flannel Shirt |

**The Great River Road:** after Seattle comes the third trip, about 1,960 miles down the Mississippi from Lake Itasca in Minnesota, where you can walk across it on stepping stones, to Venice, Louisiana, the last town before the Gulf of Mexico. It has its own map, with the road following the river's own bends, scenery (birches and pines in the north woods, then bald cypress with Spanish moss and cotton fields in the delta, with fog on delta mornings), roadside adventures (loons, moose, barges, paddle steamers, crawfish boils), a green pilot's-wheel road sign, and its own rewards: a Paddle Steamer, 4 hats, 2 outfits, 2 extras, 3 car decals and 10 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Lake Itasca, MN | 0 | (a postcard) |
| Bemidji, MN | 30 | Trapper Hat |
| Grand Rapids, MN | 120 | Lake Blue paint |
| Brainerd, MN | 200 | Fishing Rod |
| Minneapolis, MN | 330 | Parka |
| Red Wing, MN | 390 | Bluff Ochre paint |
| La Crosse, WI | 500 | Brick Red paint |
| Dubuque, IA | 620 | Paddle Wheel decal |
| Davenport, IA | 700 | Straw Boater |
| Burlington, IA | 780 | Muddy River paint |
| Hannibal, MO | 880 | Paddle Steamer, Riverboat Captain hat |
| St. Louis, MO | 990 | Steamboat White paint |
| Cape Girardeau, MO | 1,110 | Mural Teal paint |
| Cairo, IL | 1,160 | Ohio Green paint |
| Memphis, TN | 1,330 | Blue Notes decal |
| Clarksdale, MS | 1,410 | Fedora |
| Greenville, MS | 1,530 | Delta Gold paint |
| Vicksburg, MS | 1,620 | Magnolia Pink paint |
| Natchez, MS | 1,700 | Bayou Green paint |
| Baton Rouge, LA | 1,800 | Mardi Gras Beads |
| New Orleans, LA | 1,890 | Bandleader Jacket |
| Venice, LA | 1,960 | Fleur-de-lis decal |

**Interstate 90:** after the Gulf comes the fourth and longest trip, about 3,100 miles coast to coast from Boston Harbor to Seattle, on the road that runs the whole way. It goes through the Berkshires and upstate New York, past Niagara Falls and along Lake Erie, back through Chicago, across Wisconsin and the prairie, through the Badlands and the Black Hills, over the Rockies and the Cascades. Its map shows the whole width of the country, with Canada to the north. It has its own scenery (autumn maples, stone walls and white churches in New England, striped buttes in the Badlands, pines and rocks in the Rockies), roadside adventures (lobster rolls, cider and donuts, prairie dogs, fossils, mountain goats, hot springs), a blue Interstate sign, and its own rewards: a Snowmobile, 4 hats, 2 outfits, 2 extras, 4 car decals and 17 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Boston, MA | 0 | (a postcard) |
| Worcester, MA | 47 | Tricorn Hat, Lobster decal |
| Lee, MA | 125 | Autumn Leaf decal |
| Albany, NY | 170 | Maple Red paint |
| Syracuse, NY | 315 | Earmuffs |
| Rochester, NY | 400 | Lake Effect paint |
| Buffalo, NY | 460 | Falls Mist paint |
| Erie, PA | 555 | Peacoat |
| Cleveland, OH | 650 | Rust Belt paint |
| Toledo, OH | 765 | Sea Glass paint |
| South Bend, IN | 905 | Golden Dome paint |
| Chicago, IL | 1,010 | Windy City paint |
| Madison, WI | 1,160 | Cheddar paint |
| Wisconsin Dells, WI | 1,210 | Propeller Beanie |
| Fairmont, MN | 1,480 | Prairie Sky paint |
| Sioux Falls, SD | 1,630 | Bison decal |
| Mitchell, SD | 1,700 | Corn Husk paint |
| Wall, SD | 1,945 | Badlands Pink paint |
| Rapid City, SD | 1,975 | Granite paint |
| Sheridan, WY | 2,165 | Denim Jacket |
| Billings, MT | 2,295 | Canteen |
| Bozeman, MT | 2,435 | Snowmobile, Big Sky paint |
| Butte, MT | 2,520 | Miner's Helmet, Copper paint |
| Missoula, MT | 2,640 | Lantern |
| Coeur d'Alene, ID | 2,805 | Huckleberry paint |
| Spokane, WA | 2,835 | Palouse Wheat paint |
| Snoqualmie Pass, WA | 3,065 | Cascade Snow paint |
| Seattle, WA | 3,115 | Compass Rose decal |

**Blue Ridge and Natchez Trace:** the fifth trip, about 1,330 miles from Front Royal, Virginia, to Natchez on the Mississippi. It follows Skyline Drive through Shenandoah and the Blue Ridge Parkway along the mountain tops to the Great Smoky Mountains, crosses Tennessee to Nashville, then takes the Natchez Trace Parkway, an old trail through the woods, all the way down to the river. Its map covers the South from the Atlantic to the Gulf. It has its own scenery (maples, log cabins and stone walls on the ridges, with foggy mornings; quiet woods, fields and cypress on the Trace), roadside adventures (overlooks, bluegrass jams, black bears, apple butter, wild turkeys, hot chicken), a brown wooden Parkway sign, five postcards (an overlook on Skyline Drive, the water wheel at Mabry Mill, a chateau in Asheville at sunset, neon honky-tonks in Nashville and a columned mansion under mossy oaks in Natchez), and its own rewards: a Hot Air Balloon, 3 hats, 2 outfits, 2 extras, 3 car decals and 10 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Front Royal, VA | 0 | (a postcard) |
| Luray, VA | 32 | Cavern Stone paint |
| Big Meadows, VA | 52 | Hiking Fleece, Big Meadow paint |
| Waynesboro, VA | 105 | Blue Ridge paint |
| Peaks of Otter, VA | 190 | Straw Hat |
| Roanoke, VA | 225 | Newsboy Cap |
| Mabry Mill, VA | 280 | Mill Red paint |
| Blowing Rock, NC | 400 | Banjo |
| Grandfather Mountain, NC | 410 | Mountain Laurel paint |
| Linville Falls, NC | 430 | — |
| Mount Mitchell, NC | 465 | — |
| Asheville, NC | 490 | Hot Air Balloon, Smoky Blue paint |
| Mount Pisgah, NC | 515 | Moonshine paint |
| Cherokee, NC | 575 | Spanish Moss paint |
| Gatlinburg, TN | 610 | Fireflies decal |
| Knoxville, TN | 650 | Walking Stick |
| Nashville, TN | 830 | Rhinestone Suit, Guitar decal |
| Franklin, TN | 850 | Honky-Tonk Pink paint |
| Meriwether Lewis, TN | 905 | Coonskin Cap |
| Tupelo, MS | 1,060 | Old Natchez paint |
| French Camp, MS | 1,160 | — |
| Jackson, MS | 1,240 | — |
| Port Gibson, MS | 1,290 | — |
| Natchez, MS | 1,330 | Dogwood decal |

**Gulf Coast and the Keys:** the sixth trip, about 1,145 miles from New Orleans to Key West. It runs along the beaches of Mississippi, Alabama and the Florida Panhandle, round the Big Bend and down Florida's Gulf coast past Tampa and Naples, across the Everglades to Miami, and then out over the sea on the Overseas Highway, Key to Key, to the southernmost point. Its map reaches down to Cuba. It has its own scenery, green all year (palms, live oaks and beach umbrellas on the coast; sawgrass, cypress, mangroves and flamingos in the Everglades; palms and mangroves on the Keys, with heat shimmer in summer; out on the Keys the road runs mostly on low bridges, with the sea behind a concrete wall, pelicans on old pilings and channel markers, and sandy beaches where it reaches an island), roadside adventures (pelicans, dolphins, fried shrimp, alligators, spoonbills, key lime pie, the Seven Mile Bridge), green Keys mile markers by the road, five postcards (a streetcar under the oaks in New Orleans, a lifeguard stand on Pensacola's white sand, an airboat in the Everglades, art deco hotels on Ocean Drive and the southernmost buoy at sunset), and its own rewards: an **Airboat** that skims its own little swamp with its big fan turning (double-click to spin round), 2 hats (including a Parrot that perches on your head), 2 outfits, 2 extras, 3 car decals and 10 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| New Orleans, LA | 0 | (a postcard) |
| Bay St. Louis, MS | 55 | Gulf Green paint |
| Biloxi, MS | 85 | Flamingo decal |
| Mobile, AL | 145 | Panama Hat |
| Gulf Shores, AL | 195 | White Sand paint |
| Pensacola, FL | 235 | Lifeguard Top |
| Destin, FL | 285 | Emerald Coast paint |
| Panama City Beach, FL | 335 | Gulf Sunset decal |
| Apalachicola, FL | 400 | Duck Float |
| Cedar Key, FL | 560 | Mangrove paint |
| Tampa, FL | 680 | Guayabera |
| Sarasota, FL | 740 | Coral paint |
| Fort Myers, FL | 815 | Parrot |
| Naples, FL | 850 | Mango paint |
| Everglades City, FL | 885 | Airboat |
| Miami, FL | 970 | Art Deco Pink paint, Palm Tree decal |
| Homestead, FL | 1,005 | Key Lime paint |
| Key Largo, FL | 1,035 | Snorkel |
| Islamorada, FL | 1,055 | — |
| Marathon, FL | 1,090 | Seven Mile Blue paint |
| Bahia Honda, FL | 1,105 | — |
| Key West, FL | 1,145 | Gator paint |

**Choosing your next trip:** at the end of a trip the next one starts by itself, from its own beginning, and you keep everything. Usually that's the next one in the list (after Key West, Route 66 again from Chicago), but the **Trip** tab's **Next trip** cards let you pick any trip to do next, including the one you're on: each shows the trip's road on a little map of the country, how long it is, how many of its rewards you've collected and how many times you've driven it. Each finished trip is counted in **Stats**. Miles are approximate. To change the trips or add another, edit `scripts/route.gd` (`TRIPS`).

**Vehicles:** each one moves differently. On Foot walks along the taskbar; the Skateboard rolls along it and ollies; the Bicycle pedals along and rings its bell; the Little Car drives along it; the Sailboat sails its own little sea; the Surfboard rides its own wave, throwing spray; the Paddle Steamer churns along its own little river with its wheel turning and smoke puffing from its stacks; the Prop Plane takes off, flies laps, does loops and lands; the Magic Carpet glides and swoops trailing sparkles; the Airboat skims its own little swamp, its caged fan whirring; the Hot Air Balloon drifts slowly on the breeze, swaying gently, floats over to visit your mouse and fires its burner now and then, lighting the envelope from inside (double-click to fire it yourself); the Snowmobile zips along the taskbar throwing up snow; the Flying Saucer hovers anywhere and visits your mouse cursor; the Dragon flaps around and breathes fire.

**Your character:** the Garage's **Style** tab is a dressing room: your buddy stays in view on the left while you pick their face, hair and outfit on the right. Hover over any hat, outfit or extra to try it on (even ones you haven't unlocked yet) and click to wear it. Hats, outfits and extras, and the paints and car decals in the **Vehicles** tab, are grouped by the trip they come from, each group with how many of it you've found (it turns green when you have them all). A search box and a **Show** picker at the top of both tabs narrow the list: type part of a name, a description or a trip, or show only what you've unlocked, what's still locked, or one trip's things. Face and hair options are all free: 9 skin tones, 14 hair colours, 12 hairstyles (short, buzz cut, spiky, mohawk, side part, curly, afro, bob, long, ponytail, space buns, bald), 6 kinds of eyes, 5 brows, 5 mouths, beards and mustaches, glasses and shades, and rosy cheeks. **Random face** rolls a new one. The tray icon and the map marker show your character too. Hats work with every hairstyle: most squash the hair down (an afro puffs out under the brim), while crowns and bows sit on top of it.

**Outfits:** 24 hats, 19 sets of clothes and 13 extras. Free to start with: the Safari Hat, Hair Bow, Bow Tie, Backpack, and a Hoodie, Striped Sweater, Overalls, Dress and Varsity Jacket that come in any of 14 colours (picked in the **Style** tab). The Cowboy Hat, Cowboy Vest and Hawaiian Shirt are picked up along the way. **Paint:** 46 colours for every vehicle, picked from swatches in the **Vehicles** tab (hover to see one on the car). **Car decals:** 13. **Engine:** 3 upgrades that speed up every vehicle and multiply your feet per key, up to x2.5.

Some items are **achievement rewards** instead (Golden Helmet, Flower Crown, Cape, Royal Robe, Solid Gold and Rainbow paint, Hot Flames decal).

## Ways to move faster

- **Typing:** 1 step per key. Holding a key down counts once.
- **Daily bonus:** +1,000 ft after your first 1,000 keys each day.
- **Daily goal:** pick how many keys you'd like to type each day (1,000 to 20,000) in the Garage's **Stats** tab. The buddy cheers when you're halfway, and reaching it gives bonus feet worth a tenth of the goal's keys, plus 10% more for every day in a row you've met it (up to double). Met days turn green in the 14-day chart.
- **Roadside adventures:** every few thousand keys something happens by the road: pie at a diner, a free fill-up, a hitchhiker who knows a shortcut, bison on the prairie, a roadrunner in the desert, oranges on the coast. Some give bonus feet; others (a tailwind, a long downhill) make your next few hundred keys go twice as far. They're listed in `scripts/roadside.gd`.
- **Achievements:** 22 of them, for total keys, your best day, day streaks (500+ keys a day), daily-goal streaks, typing speed, petting and throwing your buddy, roadside adventures, collecting, finishing each trip, and **See the USA** for finishing every one (it gives the Star-Spangled Hat). Some give bonus feet. See the Garage's **Awards** tab.
- **Typing speed:** keep up 3+ keys a second for a few seconds to start **cruising**, or 6+ for **full throttle**. The buddy speeds up and its vehicle shoots boost flames (these don't add distance).

The **Stats** tab shows keys today, best day, streak, miles driven and a 14-day chart.

Saves from before the road trip start you as far along the road as you've typed in total, with everything you'd bought.

## Little touches

- The buddy **falls asleep** after 5 minutes without typing or clicks (flying vehicles land first) and drops to 10 FPS to save CPU. Typing or clicking wakes it up.
- It says hello, chats about the road ahead, and cheers when you reach a town or unlock something. Pet it and it gets hearts.
- It remembers where it was on screen and comes back there next time.
- It breathes, blinks, squashes when it lands and stretches when it jumps, and casts a soft shadow on the taskbar. Fire, sparkles and lights glow.
- Retro sound effects are generated in code (no audio files). While you type, the vehicle you're riding hums quietly: a car's putter, a boat's put-put, a plane's buzz, a saucer's warble, a bike's ticking freewheel, a skateboard's rumble, a surfboard's rush of water, a steamer's chuff, a snowmobile's buzz; it goes up a little at full throttle and fades when you stop. Opening the big map rustles like paper, and zooming blips. Mute everything from the menu, or just the engines with **Engine sounds**.
- The road follows your **clock**: pink at dawn, golden in the evening and blue at night, when barn lofts light up, lighthouses sweep their beams and fireflies blink over the fields. Mornings on the coast, in the redwoods and on the Blue Ridge are foggy. The trees follow the **seasons** too: blossom in April and May, red, orange and gold leaves from September to November (New England's maples blaze), and bare branches from December to March (preview with `DESKTOP_BUDDY_MONTH`, for example `10`). On **holidays** the roadside joins in: snowmen, and twinkling string lights on the firs, fences, walls and cabins from December 15 to New Year's Day; jack-o'-lanterns that glow after dark in the last two weeks of October; and flags by day and fireworks at night around the Fourth of July. Your buddy says hello for the day ("Merry Christmas!", "Happy Halloween! Boo!") and chats about it, and the Garage shows a holiday banner (preview a day with `DESKTOP_BUDDY_DAY` along with the month). After dark the Little Car, Bicycle and Snowmobile light up the road ahead with their headlights, the Paddle Steamer's windows glow, and the Prop Plane flies with a green wing light and a blinking red beacon. (To preview another time, set `DESKTOP_BUDDY_HOUR`, for example to `21.5`.)
- The road has **weather**, picked every few hours from where you are and the time of year: rain on the Pacific Northwest coast, in the redwoods, New England and the delta (and now and then on the plains), snow from November to March up north and in the mountains, with snow lying on the verge, and heat shimmering over the desert road on summer afternoons, with the odd dust devil. Snow settles on the tops of trees, fences, barns and signs, and there are no fireflies in the rain or snow. Turn it off under **Settings**. (To preview it, set `DESKTOP_BUDDY_WEATHER` to `rain`, `snow`, `heat` or `clear`.)
- On Windows it hides from the **taskbar and Alt-Tab** and has a **tray icon** instead.
- On a **high-DPI screen** (Windows at 150% or 200%, a Retina Mac, a 4K monitor) the Garage and the big map scale up to match, in steps of 0.5, so text stays readable. If it picks the wrong size, choose one under **Size** in the Garage's **Settings** tab (or set the `DESKTOP_BUDDY_UI_SCALE` environment variable, for example to `1.5`, before starting it).
- The Garage's **Settings** tab has everything in one place: mute, engine sounds, pausing the trip, roadside adventures and weather on or off, whether the buddy chats now and then, Start with Windows, the size of the Garage and big map, and a button that opens the save folder.

## How typing is counted

Godot only sees keys typed while its own window is focused, so `tools/key_counter.py` listens system-wide with [pynput](https://pypi.org/project/pynput/) and sends the game **only the number** of key presses, over a localhost-only connection. Which keys you pressed is never recorded.

You can also run the counter yourself (`python tools\key_counter.py`). It keeps counting while the game is closed and hands the total over the next time the game starts.

**Windows notes:**
- Keys typed into windows running as administrator (Task Manager, an admin terminal) aren't counted. Windows doesn't let normal apps see them.
- The key counter is also what hides the buddy from the taskbar, so if it isn't running, the buddy shows in the taskbar.
- **Start with Windows** adds a `DesktopBuddy` entry under *HKCU\…\CurrentVersion\Run*. If you move the game, toggle it off and on again so the entry points to the new location.

**Other OSes:** on macOS, allow the app running Python under *System Settings → Privacy & Security → Input Monitoring*. On Linux, it works on X11 but not Wayland. The tray icon is Windows and macOS only.

## Project layout

| Path | What it is |
| --- | --- |
| `scripts/buddy.gd` | The buddy window: dragging, sleep, speech bubbles, particles, menu, tray |
| `scripts/vehicles/` | One script per vehicle. `vehicle.gd` is the base class with ground movement |
| `scripts/catalog.gd` | **All unlockables and achievements.** Add new items here |
| `scripts/route.gd` | **The road trip:** every stop, its miles, map position and rewards |
| `scripts/roadside.gd` | The roadside adventures that pop up while you type |
| `scripts/scenery.gd` | The road and roadside props behind the buddy |
| `scripts/trip_map.gd` | The route map in the Garage's Trip tab |
| `scripts/map_geo.gd` | What goes on the map besides its shapes: names, mountains, sights, cities |
| `scripts/map_shapes.gd` | Loads the map's state outlines, coast, lakes and rivers from `data/map_shapes.json` (made by `tools/make_map_geo.py`, with each outline packed as base64 floats, which loads much faster than a script full of numbers) |
| `scripts/game_state.gd` | Trip progress, stats, combos, achievements, save/load (autoload) |
| `scripts/garage.gd` | The Garage window. It's loaded the first time you open it, not at start-up, and freed again a few minutes after you close it, so the buddy stays small in memory while you work |
| `scripts/fmt.gd` | Number formatting (feet with commas, miles) shared by the buddy and the Garage |
| `scripts/look.gd` | Character options (skin, hair, face) and drawing the buddy in layers |
| `scripts/ui_theme.gd` | The Garage's look: colours, buttons, tabs and font |
| `scripts/paint.gdshader` | Recolours vehicle paint while keeping its shading |
| `scripts/sfx.gd` | Synthesized sound effects (autoload) |
| `scripts/key_counter.gd` | Talks to the keystroke counter (autoload) |
| `scripts/autostart.gd` | "Start with Windows" |
| `tools/key_counter.py` | System-wide keystroke counter; also hides the window from the taskbar on Windows |
| `tools/make_sprites.py` | Draws all the pixel art in `art/` |
| `tools/spritekit.py` | The shape-shading toolkit `make_sprites.py` uses |
| `tools/make_postcards.py` | Draws the postcards in `art/postcards/` (`python3 tools/make_postcards.py`) |
| `tools/make_map_geo.py` | Builds `data/map_shapes.json` from Natural Earth map data (`python3 tools/make_map_geo.py`), plus hand-drawn Florida Keys, which are too small for the data |
| `tools/road_routes/` | Routes every trip along the real roads (historic Route 66, the Great River Road, I-90, Skyline Drive, the Blue Ridge and Natchez Trace parkways, the coast highways, the Overseas Highway) using Overture Maps road data, and writes the road's points into `scripts/route.gd` (steps in `fetch.py`) |
| `tests/run_tests.gd` | Tests for the trip maths, saves, backups and rewards |
| `fonts/` | [Pixelify Sans](https://github.com/eifetx/Pixelify-Sans), under the SIL Open Font License (`fonts/OFL.txt`) |

Progress is saved to Godot's user data folder as `save.json` (on Windows: `%APPDATA%\Godot\app_userdata\Desktop Buddy`). Each save is written to `save.json.tmp` and read back first, and the previous good save is kept as `save.json.bak`, so a crash or power cut mid-save can't lose your trip. If `save.json` is ever damaged, it's set aside as `save.json.damaged-<time>` and the backup is loaded instead (the buddy tells you). When run from the editor, the Garage has a **+10 miles (debug)** button.

## Art

All of the art is drawn by `tools/make_sprites.py` out of shapes (ellipses, rounded boxes, polygons). Each part is shaded as if lit from the top left and outlined in a darker shade of its own colour, using a cosy palette in `tools/spritekit.py`. To change the art, edit the script and run it (it needs `pip install numpy pillow`):

```bash
python3 tools/make_sprites.py
```

Images are drawn at **2x detail**: one pixel in `art/` is 2 screen pixels, and the game draws them at half size (`Buddy.ART_RES`). The buddy is 32×44 pixels.

**Paint:** vehicle parts that take the paint job are in separate `_paint.png` images, drawn in five greys (`spritekit.PAINT_GREYS`). `scripts/paint.gdshader` turns those greys into a shaded ramp of the paint colour, with cool shadows and warm highlights.

**Characters:** the buddy's body (`art/pilot_*.png`) has a bald head with its skin in paint greys, tinted with the chosen skin tone. Hairstyles (`art/look/hair_*.png`, plus `_back` for hair behind the body and `_hat` for what shows under a hat) and beards are in greys too, tinted with the hair colour. Eyes, brows, mouths, glasses and blush are separate overlays in `art/look/`. Clothes marked `tint` in `Catalog.SUITS` are drawn in greys and tinted with the clothes colour; the hands (`art/look/hands.png`) are drawn over clothes in the skin tone. Hats marked `perch` (crowns) sit on the full hairstyle, raised by `Look.HAT_LIFT` for big hair; other hats use each style's `_hat` image. To add a hairstyle or face part, draw it in `make_sprites.py` and list it in `Look.PARTS`.

**Hand-drawn art:** you can draw over any PNG in `art/` (e.g. in Aseprite), keeping its canvas size and position, and stop running the generator, or delete just that item's function from it. Keep paint layers to the five paint greys.

## Adding content

- **Hat, suit or extra:** add a function that draws it to `HATS`, `SUITS` or `EXTRAS` in `tools/make_sprites.py` (or draw a 32×44 PNG lined up with `art/pilot_idle.png`, with only the new pixels), and add an entry to `HATS`, `SUITS` or `EXTRAS` in `scripts/catalog.gd`.
- **Make it unlockable:** add its id to a stop's `rewards` in `scripts/route.gd`, or make it an achievement's `item`. Items with `free = true` are owned from the start.
- **Paint:** add a colour to `PAINTS`.
- **Vehicle:** add art as `art/vehicles/<id>_front0_paint.png` / `_lines.png` (more frames: `front1`, ...; a `back` layer is drawn behind the pilot). Write `scripts/vehicles/<id>.gd` extending `Vehicle` (copy `car.gd` for something that drives, or `dragon.gd` for something that flies), and add it to `VEHICLES`. Vehicles are laid out on a 48×48 grid of art pixels (96×96 image pixels).
- **Achievement:** add an entry to `ACHIEVEMENTS` with a stat, a goal and a reward.

## Tests

`tests/run_tests.gd` checks the trip maths (passing stops, crossing from one trip into the next, choosing the next trip, very long jumps), moving old saves to the new trip format, saving and loading, recovering from a damaged save, rewards, daily goals, roadside adventures, the weather's rules and the year in review, and that every trip's stops are in order and their rewards exist. They run without opening a window and never touch your own save:

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```

It prints each failure and `N checks, N failed`, and exits with 1 if anything failed. (One test damages a save on purpose, so a `Save file is damaged` error in the output is expected.) The Windows build runs them first and stops if any fail.

## Building it yourself

The **Windows build** workflow (`.github/workflows/windows-build.yml`) does this automatically. To do it by hand:

1. **Project → Export**, choose the included **Windows Desktop** preset, and export (Godot offers to download the export templates).
2. Put `key_counter.exe` (built with `pyinstaller --onefile --noconsole tools/key_counter.py`) or `tools\key_counter.py` next to the exported `.exe`.
3. Run the `.exe` and switch on **Start with Windows** from the right-click menu.
