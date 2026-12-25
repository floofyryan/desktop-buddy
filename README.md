# Desktop Buddy

A little pixel-art pilot built with [Godot 4](https://godotengine.org) (4.4+) that lives on top of your other windows and is on a **road trip down Route 66**, from Chicago to the Santa Monica Pier. **Every key you type moves you along the road**: on foot, a key is one real step of about 2.5 feet. Reaching a town on the way unlocks vehicles, outfits, paint jobs and engine upgrades, and every new vehicle makes each key go farther: 3.5 ft on a skateboard, 4.5 ft on a bike, 6.5 ft in the car, all the way up to 26.5 ft on a dragon. Engine upgrades multiply that again. Using the mouse counts a little too, so days of drawing or gaming still move you along (see below).

## Quick start (Windows, no installs)

Every push builds ready-to-run zips on GitHub: open the repository's **Actions** tab, then the latest **Build** run, and download **DesktopBuddy-windows** under *Artifacts* (the run's summary page also has direct links, and shows how the tests went). Unzip it anywhere and run `DesktopBuddy.exe`. The zip includes `key_counter.exe`, so you don't need Python.

Pushing a tag such as `v1.0` also publishes the zips as a GitHub release.

**macOS and Linux:** the same run has **DesktopBuddy-macos** and **DesktopBuddy-linux**. Each has the game, `key_counter.py` and a `README.txt`. Counting keys there needs Python 3 and pynput (`python3 -m pip install --user pynput`). On a Mac the app isn't from an identified developer, so open it the first time with right-click → **Open**, and allow Python under *System Settings → Privacy & Security → Input Monitoring*. On Linux, keys are counted on X11 but not Wayland. These two builds are made and checked by CI but haven't been tried on a real Mac or Linux desktop yet.

> Some antivirus tools are suspicious of small programs that read the keyboard. If `key_counter.exe` gets blocked, delete it and set up Python as below. The game then uses `key_counter.py` instead.

## Setup from source (Windows)

1. Install **Godot 4.4 or newer** (the standard build; you don't need the .NET build).
2. Install **Python 3** from python.org and tick **"Add python.exe to PATH"** in the installer.
3. In this folder, open PowerShell and install the keyboard library:
   ```powershell
   python -m pip install -r tools\requirements.txt
   ```
4. Open Godot, click **Import**, select `project.godot`, and press **F5**.
   Godot 4.4 and newer show a running game inside the editor's **Game** tab, where your buddy can't get out onto the desktop and some buttons don't respond. Turn that off once: in the Game tab, click the menu next to **Embed** (three dots) and untick **Embed Game on Next Play**, or set *Editor > Editor Settings > Run > Window Placement > Game Embed Mode* to *Disabled*. The game tells you if it finds itself in the Game tab.

The game starts the key counter automatically. The Garage shows whether it's connected.

## Controls

| Input | Action |
| --- | --- |
| Type anywhere | Move along the road; the buddy gets excited and speeds up. They only go while you type, always forward, staying where you put them while the road scrolls past |
| Left-drag | Pick up and throw |
| Rub the mouse over it | Pet it |
| Move the mouse pointer near it | Its eyes follow the pointer. Rest the pointer still right by its head and it boops it; wiggle it by your companion and it pounces; whizz it past and it ducks. It never moves the pointer for you (turn this off in Settings, under Your buddy) |
| Double-click | Vehicle trick: jump, honk, take off or loop, warp, breathe fire |
| Right-click (or the tray icon) | Menu: Garage, Take a photo, Practice a typing challenge, Go fishing, Start a focus session, Drive to the next screen (with more than one screen), Pause the trip, Mute sounds, Engine sounds, Stream mode, Start with Windows (Start when I log in on a Mac or Linux), Quit |
| Left-click the tray icon | Open the Garage |

## Stream mode

To show your buddy in a stream or a recording, turn on **Stream mode** (right-click the buddy, or Settings → Sizes and colours). The window gets a plain background instead of being see-through: green, blue, magenta or black. In OBS, add a **Window Capture** of Desktop Buddy, right-click it, pick **Filters** and add a **Chroma Key** for that colour (a **Color Key** for black). On Windows, while it's on, the buddy shows in the taskbar (OBS's Window Capture can't find tool windows) and goes behind a full-screen game instead of hiding, so it stays in the stream. Photos are still taken without the background.

## The road trip

The trip starts on Route 66: about 2,255 miles through 24 real towns, then on up the Pacific coast, down the Mississippi, coast to coast on I-90, down the Blue Ridge and the Natchez Trace, along the Gulf Coast to Key West, round canyon country from Las Vegas by the Grand Canyon to Hoover Dam, up the coast from Philadelphia and New York City to Acadia, through the Colorado Rockies from Denver to the top of Pikes Peak, past the Cascade volcanoes from Seattle to Crater Lake, through the Texas Hill Country from San Antonio out west to Big Bend, along the Great Lakes from the Sleeping Bear Dunes to Duluth, west on the old wagon road of the Pioneer Trail from Independence to Oregon City, through Big Sky Country from the Tetons and Yellowstone to Glacier, down the Atlantic Coast from Cape Hatteras to St. Augustine, coast to coast on the Lincoln Highway from Times Square to San Francisco, north to Alaska on the Alaska Highway from Dawson Creek to Fairbanks, round the rainforest coast of Maui on the Road to Hana from Kahului to Kipahulu, through the Canadian Rockies on the Icefields Parkway from Banff to Jasper, from the bottom of Death Valley up the east side of the Sierra Nevada and over Tioga Pass to Yosemite Valley, and over in Germany on the Romantic Road from Würzburg to Füssen (below). The best vehicle you've unlocked sets how far each key takes you (whichever one you're riding), and engine upgrades multiply it (x1.2, x1.4, then x1.6), so the trip speeds up as you go: about 15,000 keys to reach the skateboard in Cicero, about 50,000 to get the car in Joliet, and about a million for the whole of Route 66. At 10,000 keys a day, that's over three months, and every trip once is about 3.8 million keys, more than a year. On later laps, the dragon with the Rocket Engine goes about 42 ft per key.

| Vehicle | Feet per key (before engine upgrades) |
| --- | --- |
| On Foot | 2.5 |
| Skateboard | 3.5 |
| Bicycle | 4.5 |
| Little Car | 6.5 |
| Sailboat | 7.5 |
| Surfboard | 9 |
| Paddle Steamer | 10.5 |
| Prop Plane | 11.5 |
| Hot Air Balloon | 12.5 |
| Magic Carpet | 14 |
| Airboat | 15.5 |
| Snowmobile | 16.5 |
| Off-Roader | 17.5 |
| Flying Saucer | 19 |
| Steam Engine | 21.5 |
| Car Ferry | 23.5 |
| River Tube | 24.5 |
| Dragon | 26.5 |

**The garage:** the whole Garage window is part of the garage. At the top hangs a chalkboard sign: an odometer, whose wheels roll over as you type, then three gauges, for the trip (how far along it you are), the next stop and today (with your daily goal); anything wrong (the trip paused, no key counter) is a yellow sticky note on it. Holidays get a stitched canvas banner. Pages are boards in a wooden frame screwed to the corrugated tin wall; buttons are planks nailed up, which sink in when pressed and keep a gold rim when they're on (like the look you've chosen); page buttons are little wooden tags; things to pick (outfits, rides) sit in cubbies, with a gold rim round the one you have on; text boxes are sunk in; settings switch on and off with toggles on a steel plate, and the volume is a fader; scroll bars are brass sliders; headings have a painted line under them; progress is a tape measure; and tooltips are paper tags. Planks make a soft wooden thunk when pressed, switches click, the odometer ticks softly as it turns, and things to pick lift a little under the mouse. The windows that open from the Garage (a souvenir, a postcard, the trip log, the big map) and the card by your buddy at each stop are framed boards too. Everything you read sits on a calm surface; the garage look is in the frames and edges. High contrast keeps plain, flat panels. The Garage opens with the game (turn that off in Settings, under Buddy), in your garage. Your buddy is down at the bottom of the screen, just above the taskbar: **Where's my buddy?** under the room makes it flash, honk and wave. On the back wall is a map of the country with every trip on it: the roads you've driven solid, the ones still to drive dotted, the trip you're on in red with a pin where your buddy is, and the next one in gold. Hover over a road for a little card about its trip (its first postcard, where it goes, how long it is, how many of its rewards you have and how often you've driven it), and click it to make it your next trip (a gold banner across the map says so) (or the clipboard on the bench to plan where to start and end). The ride you're on is parked in its spot on the floor; click the spot to pick another ride from the ones you've unlocked (the rest are empty spots: hover over one to see how to unlock it; once there are more rides than fit, the arrows at the bottom turn the page), and your buddy hops in and rolls it out. Every souvenir has its spot on the shelves and the workbench, a shadow until you pick it up; click one for a closer look. Each trip you've finished gets a flag at its end on the map (with how many times, once it's more than one) and a ribbon in its colour on the trophy board. The rest of the Garage is round the room: the mirror (your buddy's look), the coat hooks (outfits), the trophy board (awards), the calendar (stats), your newest photos, the paint cans (paint, decals and engines) and the toolbox (settings). There are no tabs: every page opens from something in the garage (the shelves open your Collection), with **Back to the garage** (or **Esc**) at the top of the page to come back. **Decorate** under the room opens a panel beside it to do the garage up; clicking the rug or either corner beside the parking spot opens it too, at that part (its tooltip says what you'll earn next). A new garage is a wreck: rusty tin walls with holes in, cracked concrete with weeds and a puddle, a frayed old mat, a junk pile on one side of the spot and a torn couch with boxes and a drip bucket on the other, bare bulbs (one blown), a cracked window patched with cardboard, and cobwebs, rust stains and dust everywhere. Doing it up takes a long time. The grime wears off slowly as you finish trips (all gone after 30), the window gets fixed after 4, and every nicer look has to be earned with finished trips or weekly challenges, from a plank wall after 3 trips to a stone wall after 40: 10 walls (plank, red brick, pegboard, diner teal, painted tin, log cabin, striped or rose wallpaper, stone), 9 floors (swept concrete, floorboards, checkerboard, herringbone, diamond plate, red tile, racing blue, terrazzo), 6 rugs (a red runner, a kilim, a road rug, rainbow stripes, a finish-line checker), what stands left of the spot (a workshop, a campsite, a potting corner, a home gym) and right of it (a reading nook, a kitchenette, an arcade, a band corner), shop lamps, lanterns or a string of bulbs, 5 kinds of curtains, 4 benches and shelves to replace the rotten old shelving (pine, varnished oak, steel, painted cream), and a postcard or photo in the picture frame on the bench. The panel shows what each locked look takes, and how much of the grime is gone. When you earn a look your buddy tells you, **Decorate** shows how many are new, and they're starred in the panel until you've seen them. The weather where your buddy is shows in the windows (rain streaking the glass, a storm's flashes, snow falling and settling on the sill), and on grey days the sunbeams fade. Tick **Arrange souvenirs** to move them about: click one to pick it up and then the spot to put it (it swaps with anything there); **Put them back** returns them all. **Share my garage** under the room saves a picture of it (your map, vehicles, souvenirs and buddy) in your Pictures folder, under *Desktop Buddy*, to share.

Up high, your seven newest postcards hang on a string between two windows (click one to see it). The windows follow your clock like the road does: sun by day, moon and stars at night. After dark the garage goes properly dark, and only your lamps light it: one bare bulb in a new garage, warm pools under the shop lamps or lanterns, a glow all along a string of bulbs, plus the reading lamp, the campsite lantern or the arcade screens if you've set those up (and your buddy is lit by whichever lamp they're under). On a rainy, stormy or snowy day, leave your buddy standing a while and they potter about the garage: over to the window to watch the weather, tinkering in the toolbox, washing your ride (with a bucket of suds, and it gleams for a while after), dusting the souvenirs, tracing a sunny-day drive on the map, tuning the radio, saying what they're up to in a little bubble. The names under the wall's things stay readable in the dark. Little things move, too: dust hanging in the sunbeams (which also throw a patch of sunlight on the floor that slides across as the day goes on), a spider on its thread in a new garage's cobwebs, the blown bulb flickering now and then, the arcade games playing, the campsite lantern's flame, music notes rising from the radio while it plays, and the Christmas lights twinkling. Your buddy is in the garage too, walking over to whatever you point at; pick a ride and they walk to its bay, climb in, and it rolls out with a honk. The garage is decorated for the holidays too: string lights along the beam, snow outside and a little Christmas tree with presents by the bench (its lights twinkle and its star glows after dark) at Christmas, glowing pumpkins on the window sills and a cobweb at Halloween, red, white and blue bunting for the Fourth of July, a string of hearts for Valentine's, shamrocks and gold coins for St. Patrick's, bunting in fall colours for Thanksgiving, and on your buddy's birthday rainbow bunting with bunches of balloons in the corners. The rest of the year it follows the seasons: out of the windows the hills are green with blossom on the trees in the spring, summer-green, gold and orange in the fall, bare in March and under snow from December to February; tulips stand on the window sills in the spring and a sunflower in the summer, a string of autumn leaves hangs along the beam with gourds on the sills in the fall, and frost creeps into the corners of the panes in the winter. Your buddy chats about the season too.

The Garage's **Trip** tab has a road map of the route, drawn from real geography (state outlines, coast, lakes, rivers, parks, interstates, towns and summits from [Natural Earth](https://www.naturalearthdata.com)'s public-domain data). On a trip too wide to read at that size (I-90, coast to coast), the small map shows the stretch around your buddy instead, and follows them along. Click it, or **Open big map**, for a large window you can resize or maximise: the map is redrawn sharp at any size, with room for more names. On the big map, scroll (or pinch, or double-click, or use the **+** and **−** buttons) to zoom in up to 6×, drag to move around (the map slides smoothly under your mouse and fills in the edges once you let go), and **Reset** to see the whole trip again; zoomed in, more detail fades in: national parks and monuments, interstates with their number signs, every Route 66 stop's name, every river's name, named mountains with their heights, and more and smaller towns the further in you go. Zoomed out, signs along the road show the road each stretch mostly takes (the trip's own shield where it's the trip's own road, as on Route 66, and otherwise that road's sign, like BC 97, Yukon 1 and Alaska 2 up the Alaska Highway, or HI 36 and HI 360 on Maui). From 2× in, the trip's road shows the number of each road it takes, on its own kind of sign (a blue Interstate shield, a white US highway shield, a state route's oval, or a brown sign for a parkway or historic road), and from 2.5× the little towns along the road are named too, down to the smallest hamlets at 4×. Click a stop or a starred sight for a card about it (a stop's card says how far away it is and what it unlocks), and press **Follow me** to keep your buddy in the middle of the map as you travel. **Save** keeps the map as you see it, zoomed or not, as a PNG in your Pictures folder (under *Desktop Buddy*). It shows the states and their borders, the Pacific coast and Lake Michigan, the Mississippi, Missouri, Rio Grande and Colorado rivers, Great Salt Lake and Lake Mead, the Rockies and other mountains, the deserts and plains, starred sights like the Grand Canyon, Arches, Hoover Dam and Meramec Caverns, and towns and cities around the road. Zoomed out, only the sights, regions and cities near the trip you're on are named, so the other trips' don't crowd it; zoom in to see them all. Names never overlap: each finds the nearest free spot, and the less important ones are left off where there's no room (a region's name stays close to the place it names, or is left off). The road you've driven is red, with your buddy (in your look and outfit) where you are now. Below the map is a list of every stop with what it unlocks. On the desktop, a strip of road runs along the taskbar under the buddy, with roadside scenery for the part of the trip you're on: farms in Illinois and Missouri, prairie windmills in Oklahoma and Texas, cacti and mesas in the desert, and palm trees in California, with the route's own marker on a post now and then (a US highway's white shield on its black plate, the number written on in the game). It drifts past as you type. On the water (the Sailboat, Paddle Steamer and Surfboard) the scenery is the far bank of the river instead of the road.

**Terrain map:** press **Terrain** on the big map (or tick it under **Settings**) to see the land from above instead of the paper map: forests, farmland and deserts in their own colours, mountains shaded so they stand up off the page, snow on the highest peaks, and the sea and lakes, with the roads, names and your buddy on top as before. It's made from public-domain data, the colours from [Natural Earth](https://www.naturalearthdata.com)'s shaded-relief picture of the world and the hills from the [AWS Terrain Tiles](https://registry.opendata.aws/terrain-tiles/) (from SRTM, USGS and other elevation surveys), by `tools/make_terrain.py`, with a detailed picture of each trip's area and a coarser one of the whole country. After dark (by your computer's clock, as on the road) the terrain map goes night-blue and the towns light up, the bigger the brighter. It has the weather of the road where your buddy is, too: a few clouds drifting east over it on a fine day, many and grey when it rains, and in winter the mountains turn white, lower down the further north and east they are. Zoomed in, the car ferries show as dotted crossings over the water, from Puget Sound to Martha's Vineyard and Cape May.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Cicero, IL | 7 | Skateboard |
| Willowbrook, IL | 19 | Bicycle |
| Joliet, IL | 39 | Little Car |
| Pontiac, IL | 96 | Red Cap |
| Springfield, IL | 193 | Top Hat, Ocean Blue paint |
| St. Louis, MO | 295 | Sailboat |
| Rolla, MO | 410 | Racing Suit |
| Springfield, MO | 525 | Tuned Engine, Lime Green paint |
| Joplin, MO | 604 | Beanie |
| Tulsa, OK | 730 | Sunglasses, Racing Stripe |
| Oklahoma City, OK | 847 | Prop Plane |
| Amarillo, TX | 1,111 | Taxi Yellow paint, Aviator Jacket |
| Tucumcari, NM | 1,224 | Bubblegum paint, Aviator Goggles |
| Albuquerque, NM | 1,399 | Magic Carpet |
| Gallup, NM | 1,536 | Pirate Hat, Turbo Engine |
| Holbrook, AZ | 1,632 | Wizard Hat |
| Winslow, AZ | 1,665 | Flying Saucer (Meteor Crater!) |
| Flagstaff, AZ | 1,724 | Tuxedo, Space Suit |
| Williams, AZ | 1,757 | Lucky Number 7, Silver paint |
| Kingman, AZ | 1,886 | Knight Armour, Scarf |
| Needles, CA | 1,954 | Midnight paint, Racing Helmet |
| Barstow, CA | 2,103 | Rocket Engine |
| San Bernardino, CA | 2,179 | Crown |
| Santa Monica, CA | 2,254 | Dragon, and the end of the trail |

**Road-trip journal:** the Garage's **Stats** tab writes up the last 14 days of the trip as a diary: how many miles you went each day and on what, from where to where, the towns you stopped in and what was there, what you unlocked, the weather on the road, what happened by the roadside and how many keys you typed. **Save as text** saves the whole journal (up to 60 days) as a text file, and **Save as picture** the last week on a page, both next to your postcards.

**Calendar:** the **Stats** tab's **Calendar** page has the last year of typing, a square a day in weeks across like a wall calendar: the more you typed, the greener, full green on the days you met your daily goal, with a gold ring on today and gold dots along your streak. Hover over a day for its keys. Underneath: how many days you typed, how many on goal, your longest streak and the one you're on.

**Race your best day:** a faded, see-through ghost of your buddy floats along the road beside them: it's where you were at this time of day on your best day, ahead of your buddy if that day was further along by now, behind if you're beating it (close races show close; a big lead keeps it near the edge). Click it to hear how far ahead or behind it is. It's just for fun: falling behind costs nothing and the ghost never nags, but your buddy cheers when you pass it, and again when you beat that day's whole total. Under **Settings** (On the road), race **Yesterday** instead, or turn it **Off**; the **Stats** tab shows how many keys you're ahead (+) or behind (-). It counts from the first day it saw, since older days weren't recorded by the time of day.

**Where I've been:** the **Stats** tab draws every trip on one map of the lower 48: the roads you've driven in red, the ones still to drive dotted, a stamp at each postcard stop you've collected and a dot where you are now, with your miles, trips, states and postcards counted up. **Save image** saves it as a picture next to your postcards.

**Year in review:** the **Stats** tab also has a card for the year: keys typed, miles on the road, towns passed, trips finished (and which ones you drove for the first time), postcards collected, souvenirs picked up, your longest streak, your best day and your favourite ride (the vehicle that went furthest), a bar for each month (the busiest in gold) and your buddy in their outfit. Pick an earlier year from the menu (months are kept for two years), and **Save image** to keep it as a PNG next to your postcards. **Save as postcard** makes a version for sharing: the year written on the back of a postcard of the last big stop you reached that year, with "Greetings from the road!" and your buddy on the stamp.

**Stop cards:** when you reach a stop, a little card pops up beside your buddy for a few seconds: the stop's name and mile, its postcard at the big stops (or what there is to see), what you've just unlocked (paints with a swatch of their colour), and the sign of the road on from there with the next stop and how far it is. At the end of a trip it names the trip that's next. It never takes the keyboard, so you can keep typing; hover over it to keep it up, or click it to close it. Turn it off under **Settings**.

**Town signs:** between the stops, your buddy holds up a green sign for the real towns the road goes through ("WISCASSET, ME · POP. 3,732"), from the 6,000-odd towns along the trips' roads; at most one every minute and a half, so a busy stretch doesn't fill the screen. Turn them off under **Settings**.

**Postcards:** each of the big stops gives you a pixel-art postcard, 145 in all: on Route 66, the skyline on the lake in Chicago, the Gateway Arch, a windmill and an oil pump in the wheat, Cadillac Ranch, balloons over the Sandias, snowy peaks over the pines, and the pier at sunset; up the coast, Bixby Creek Bridge, the Golden Gate in the fog, the redwoods, Haystack Rock and Seattle under Mount Rainier; down the river, stepping stones at the Mississippi's source, the Stone Arch Bridge in Minneapolis, Tom Sawyer's fence in Hannibal, Beale Street at night and the balconies of the French Quarter; on I-90, a tall ship in Boston Harbor, Niagara Falls, the Corn Palace, Mount Rushmore and a fly fisher under Montana's big sky; on the Blue Ridge and the Trace, Skyline Drive, Mabry Mill, Asheville, Nashville and Natchez; on the Gulf Coast, New Orleans, Pensacola, the Everglades, Miami and Key West; in canyon country, the Strip at night, Zion Canyon, Delicate Arch at sunset, the buttes of Monument Valley, the Grand Canyon and Hoover Dam; on the New England coast, Independence Hall and the Liberty Bell, the Statue of Liberty, a Newport mansion on the Cliff Walk, Beacon Hill in autumn, Portland Head Light and sunrise from Cadillac Mountain; in Colorado, Denver's towers under the Front Range at dusk, Trail Ridge Road above the trees, Leadville's false-fronted main street, the Great Sand Dunes under the Sangre de Cristos and sunrise above the clouds on Pikes Peak; and in the Cascades, the Seattle skyline from a ferry, the meadows below Mount Rainier, the blast zone of Mount St. Helens, Multnomah Falls, Timberline Lodge under Mount Hood and Crater Lake; and in Texas, the Alamo under the live oaks, bats pouring out from under the bridge in Austin at dusk, peach orchards and a stand by the road outside Fredericksburg, the pink granite dome of Enchanted Rock, the Marfa lights over the desert, the Window in the Chisos Mountains at sunset and the cliffs of Santa Elena Canyon above the Rio Grande; and on the Great Lakes, the Sleeping Bear Dunes above Lake Michigan, rows of cherry trees over Grand Traverse Bay, the Mackinac Bridge at sunset, a freighter in the Soo Locks, the root-beer-coloured water of Tahquamenon Falls, the painted cliffs of Pictured Rocks, Copper Harbor's lighthouse and Duluth's aerial lift bridge; and on the Pioneer Trail, the courthouse in Independence, sandhill cranes on the Platte, Chimney Rock, Scotts Bluff, Fort Laramie, Independence Rock, South Pass, Shoshone Falls, Boise, the ruts below Flagstaff Hill, a wagon rafting down the Columbia and Willamette Falls; and in Big Sky Country, the Tetons over Jackson's antler arches and over Jenny Lake, Old Faithful going up, Grand Prismatic Spring, the Lower Falls of the Yellowstone, the terraces at Mammoth, Helena's cathedral, Lake McDonald, the goats at Logan Pass and St. Mary Lake; and on the Atlantic Coast, the striped lighthouse at Cape Hatteras, a glider over the sand hill at Kitty Hawk, wild ponies across from Beaufort, a battleship on the Cape Fear River at sunset, the big wheel at Myrtle Beach, Rainbow Row in Charleston, a Savannah square under the moss, Driftwood Beach on Jekyll Island and the old stone fort at St. Augustine; and on the Lincoln Highway, the bright signs of Times Square, a horse and buggy by a red barn in Lancaster, a cannon on the field at Gettysburg, Pittsburgh's yellow bridges, a bell tower over the Iowa corn, the rail yard at North Platte at sunset, a bucking bronco at the Cheyenne rodeo, Salt Lake City under the snowy Wasatch, a wooden boat on Lake Tahoe and the Golden Gate from Lincoln Park; and on the Alaska Highway, the Mile 0 post in Dawson Creek, the Northern Rockies over the forest, jade-green Muncho Lake, the Sign Post Forest, the S.S. Klondike at Whitehorse, the northern lights over Tok, the end of the highway at Delta Junction and the midnight sun over the Chena in Fairbanks; and on the Road to Hana, palms along Kahului harbour under Haleakala, the painted storefronts of Pa'ia, the taro patches on the Ke'anae peninsula, the black-sand beach at Wai'anapanapa, Hana Bay and the pools of 'Ohe'o stepping down to the sea; and on the Icefields Parkway, the Banff Springs Hotel in the spruce under Mount Rundle, a red canoe on Lake Louise below the Victoria Glacier, Peyto Lake's wolf's head of turquoise from the lookout, a snowcoach on the Athabasca Glacier, Athabasca Falls in its gorge and Jasper's station under Pyramid Mountain; and from Death Valley to Yosemite, the boardwalk out onto the salt at Badwater, a dune buggy on the Mesquite Flat dunes at sunset, the Alabama Hills' boulders under Mount Whitney, gold aspens on Bishop Creek, the tufa towers standing in Mono Lake and Tunnel View, with El Capitan, Bridalveil Fall and Half Dome; and on the Romantic Road, the Residence and the Marienberg in Würzburg, the Plönlein in Rothenburg, the painted gables of Dinkelsbühl, Nördlingen's round walls from the Daniel, Augsburg's town hall, the Wieskirche in its meadow, Neuschwanstein on its crag and Füssen's castle under the Alps. They're kept in the Garage's **Collection** tab, with the day you got each one. Click one to see it twice as big, with a note from your buddy on the back, and **Save image** to keep it as a PNG in your Pictures folder (under *Desktop Buddy*): the front and, beside it, the back, with your buddy's note in blue ink, a stamp, and a postmark of the day you got it and the mile. **Save as picture** at the top of the postcards saves your whole collection on one page to share: every postcard (a blank for those still to get), the souvenir shelf, and your miles, trips, states, awards and road signs.

**Road signs:** below the postcards is a sticker book of every road the trips take, from Route 66 and I-90 to Utah's Scenic Byway 12 and Acadia's Park Loop Road, each on its own kind of sign: a red-and-blue interstate shield, a US highway's white shield, a state route's oval or a brown sign for parkways and named roads. Each one goes in colour the first time you drive on it; hover over one to see which trips take it.

**Souvenirs:** below the road signs is a shelf of 105 knick-knacks from famous places along the road, and you pick one up each time the trip takes you past the place: a little rocket from the spaceman in Wilmington, the Blue Whale of Catoosa, a spray can at Cadillac Ranch, a ball of twine from Darwin, Minnesota (a short detour off the Great River Road), Tom Sawyer's whitewash brush in Hannibal, Mardi Gras beads in New Orleans, a jackalope in Wall, the Liberty Bell in Philadelphia, a witch hat in Salem, a crab from the docks of Portland, Maine, a marmot from Trail Ridge Road, a summit donut from the top of Pikes Peak, a lump of pumice from Mount St. Helens, a Crater Lake snow globe, a jar of Marfa lights, a roadrunner from Big Bend, a cherry pie from Traverse City, fudge from Mackinaw City, a Petoskey stone, an agate from Grand Marais, a pasty from Marquette, huckleberry jam from Mount Hood, a Half Dome snow globe from Yosemite, and more. When the shelves and the bench are full, the newest stand on the window sills. Your buddy tells you when you get one, the journal notes it, and two awards count them. Until you've driven past a place its souvenir is a faint silhouette on the shelf; hover over it to see which trip goes there. Click a souvenir for a closer look: what it is, the day you picked it up, and the mile on each trip where the road goes by. (The list is `scripts/souvenirs.gd`, the art `tools/make_souvenirs.py`.)

**The Pacific Coast Highway:** after Santa Monica, the trip carries on north up the coast for about 1,390 miles to Seattle, along Highway 1 and US 101 through Big Sur, San Francisco, the redwoods and the Oregon coast. It has its own map (the Garage switches to it, drawn with the road following the coast), its own roadside scenery (lighthouses, then fir forest and ferns) and roadside adventures (sea otters, banana slugs, whales), and its own rewards: 4 hats, 2 outfits, 3 extras, 3 car decals and 10 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Malibu, CA | 17 | Sunset Orange paint |
| Santa Barbara, CA | 85 | Sun Visor |
| San Luis Obispo, CA | 190 | Big Wave decal |
| San Simeon, CA | 231 | Seafoam paint |
| Big Sur, CA | 296 | Flower Lei |
| Monterey, CA | 325 | Sailor Cap |
| Santa Cruz, CA | 367 | Surfboard, Boardwalk Blue paint |
| San Francisco, CA | 447 | Golden Gate paint |
| Bodega Bay, CA | 518 | Raincoat |
| Mendocino, CA | 616 | Harbor Fog paint |
| Leggett, CA | 669 | Ranger Hat |
| Eureka, CA | 759 | Redwood paint, Snowy Peaks decal |
| Crescent City, CA | 843 | Tide Pool paint |
| Brookings, OR | 868 | Camera |
| Coos Bay, OR | 975 | Sand Dune paint |
| Florence, OR | 1,024 | Rain Hat |
| Newport, OR | 1,073 | Deep Sea paint |
| Cannon Beach, OR | 1,182 | Binoculars |
| Astoria, OR | 1,206 | Evergreen paint |
| Olympia, WA | 1,326 | Starfish decal |
| Seattle, WA | 1,387 | Flannel Shirt |

**The Great River Road:** after Seattle comes the third trip, about 1,975 miles down the Mississippi from Lake Itasca in Minnesota, where you can walk across it on stepping stones, to Venice, Louisiana, the last town before the Gulf of Mexico. It has its own map, with the road following the river's own bends, scenery (birches and pines in the north woods, then bald cypress with Spanish moss and cotton fields in the delta, with fog on delta mornings), roadside adventures (loons, moose, barges, paddle steamers, crawfish boils), a green pilot's-wheel road sign, and its own rewards: a Paddle Steamer, 4 hats, 2 outfits, 2 extras, 3 car decals and 10 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Lake Itasca, MN | 0 | (a postcard) |
| Bemidji, MN | 31 | Trapper Hat |
| Grand Rapids, MN | 132 | Lake Blue paint |
| Brainerd, MN | 242 | Fishing Rod |
| Minneapolis, MN | 380 | Parka |
| Red Wing, MN | 446 | Bluff Ochre paint |
| La Crosse, WI | 538 | Brick Red paint |
| Dubuque, IA | 666 | Paddle Wheel decal |
| Davenport, IA | 737 | Straw Boater |
| Burlington, IA | 815 | Muddy River paint |
| Hannibal, MO | 915 | Paddle Steamer, Riverboat Captain hat |
| St. Louis, MO | 1,033 | Steamboat White paint |
| Cape Girardeau, MO | 1,148 | Mural Teal paint |
| Cairo, IL | 1,183 | Ohio Green paint |
| Memphis, TN | 1,397 | Blue Notes decal |
| Clarksdale, MS | 1,474 | Fedora |
| Greenville, MS | 1,546 | Delta Gold paint |
| Vicksburg, MS | 1,642 | Magnolia Pink paint |
| Natchez, MS | 1,717 | Bayou Green paint |
| Baton Rouge, LA | 1,809 | Mardi Gras Beads |
| New Orleans, LA | 1,896 | Bandleader Jacket |
| Venice, LA | 1,974 | Fleur-de-lis decal |

**Interstate 90:** after the Gulf comes the fourth and longest trip, about 3,100 miles coast to coast from Boston Harbor to Seattle, on the road that runs the whole way. It goes through the Berkshires and upstate New York, past Niagara Falls and along Lake Erie, back through Chicago, across Wisconsin and the prairie, through the Badlands and the Black Hills, over the Rockies and the Cascades. Its map shows the whole width of the country, with Canada to the north. It has its own scenery (autumn maples, stone walls and white churches in New England, striped buttes in the Badlands, pines and rocks in the Rockies), roadside adventures (lobster rolls, cider and donuts, prairie dogs, fossils, mountain goats, hot springs), a blue Interstate sign, and its own rewards: a Snowmobile, 4 hats, 2 outfits, 2 extras, 4 car decals and 17 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Boston, MA | 0 | (a postcard) |
| Worcester, MA | 40 | Tricorn Hat, Lobster decal |
| Lee, MA | 124 | Autumn Leaf decal |
| Albany, NY | 167 | Maple Red paint |
| Syracuse, NY | 307 | Earmuffs |
| Rochester, NY | 396 | Lake Effect paint |
| Buffalo, NY | 469 | Falls Mist paint |
| Erie, PA | 556 | Peacoat |
| Cleveland, OH | 656 | Rust Belt paint |
| Toledo, OH | 764 | Sea Glass paint |
| South Bend, IN | 907 | Golden Dome paint |
| Chicago, IL | 999 | Windy City paint |
| Madison, WI | 1,141 | Cheddar paint |
| Wisconsin Dells, WI | 1,192 | Propeller Beanie |
| Fairmont, MN | 1,453 | Prairie Sky paint |
| Sioux Falls, SD | 1,568 | Bison decal |
| Mitchell, SD | 1,636 | Corn Husk paint |
| Wall, SD | 1,856 | Badlands Pink paint |
| Rapid City, SD | 1,909 | Granite paint |
| Sheridan, WY | 2,150 | Denim Jacket |
| Billings, MT | 2,279 | Canteen |
| Bozeman, MT | 2,421 | Snowmobile, Big Sky paint |
| Butte, MT | 2,504 | Miner's Helmet, Copper paint |
| Missoula, MT | 2,622 | Lantern |
| Coeur d'Alene, ID | 2,786 | Huckleberry paint |
| Spokane, WA | 2,819 | Palouse Wheat paint |
| Snoqualmie Pass, WA | 3,046 | Cascade Snow paint |
| Seattle, WA | 3,097 | Compass Rose decal |

**Blue Ridge and Natchez Trace:** the fifth trip, about 1,300 miles from Front Royal, Virginia, to Natchez on the Mississippi. It follows Skyline Drive through Shenandoah and the Blue Ridge Parkway along the mountain tops to the Great Smoky Mountains, crosses Tennessee to Nashville, then takes the Natchez Trace Parkway, an old trail through the woods, all the way down to the river. Its map covers the South from the Atlantic to the Gulf. It has its own scenery (maples, log cabins and stone walls on the ridges, with foggy mornings; quiet woods, fields and cypress on the Trace), roadside adventures (overlooks, bluegrass jams, black bears, apple butter, wild turkeys, hot chicken), a brown wooden Parkway sign, five postcards (an overlook on Skyline Drive, the water wheel at Mabry Mill, a chateau in Asheville at sunset, neon honky-tonks in Nashville and a columned mansion under mossy oaks in Natchez), and its own rewards: a Hot Air Balloon, 3 hats, 2 outfits, 2 extras, 3 car decals and 10 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Front Royal, VA | 0 | (a postcard) |
| Luray, VA | 38 | Cavern Stone paint |
| Big Meadows, VA | 50 | Hiking Fleece, Big Meadow paint |
| Waynesboro, VA | 104 | Blue Ridge paint |
| Peaks of Otter, VA | 191 | Straw Hat |
| Roanoke, VA | 224 | Newsboy Cap |
| Mabry Mill, VA | 281 | Mill Red paint |
| Blowing Rock, NC | 396 | Banjo |
| Grandfather Mountain, NC | 408 | Mountain Laurel paint |
| Linville Falls, NC | 423 | — |
| Mount Mitchell, NC | 461 | — |
| Asheville, NC | 493 | Hot Air Balloon, Smoky Blue paint |
| Mount Pisgah, NC | 520 | Moonshine paint |
| Cherokee, NC | 582 | Spanish Moss paint |
| Gatlinburg, TN | 617 | Fireflies decal |
| Knoxville, TN | 654 | Walking Stick |
| Nashville, TN | 833 | Rhinestone Suit, Guitar decal |
| Franklin, TN | 861 | Honky-Tonk Pink paint |
| Meriwether Lewis, TN | 911 | Coonskin Cap |
| Tupelo, MS | 1,035 | Old Natchez paint |
| French Camp, MS | 1,117 | — |
| Jackson, MS | 1,205 | — |
| Port Gibson, MS | 1,259 | — |
| Natchez, MS | 1,299 | Dogwood decal |

**Gulf Coast and the Keys:** the sixth trip, about 1,155 miles from New Orleans to Key West. It runs along the beaches of Mississippi, Alabama and the Florida Panhandle, round the Big Bend and down Florida's Gulf coast past Tampa and Naples, across the Everglades to Miami, and then out over the sea on the Overseas Highway, Key to Key, to the southernmost point. Its map reaches down to Cuba. It has its own scenery, green all year (palms, live oaks and beach umbrellas on the coast; sawgrass, cypress, mangroves and flamingos in the Everglades; palms and mangroves on the Keys, with heat shimmer in summer; out on the Keys the road runs mostly on low bridges, with the sea behind a concrete wall, pelicans on old pilings and channel markers, and sandy beaches where it reaches an island), roadside adventures (pelicans, dolphins, fried shrimp, alligators, spoonbills, key lime pie, the Seven Mile Bridge), green Keys mile markers by the road, five postcards (a streetcar under the oaks in New Orleans, a lifeguard stand on Pensacola's white sand, an airboat in the Everglades, art deco hotels on Ocean Drive and the southernmost buoy at sunset), and its own rewards: an **Airboat** that skims its own little swamp with its big fan turning (double-click to spin round), 2 hats (including a Parrot that perches on your head), 2 outfits, 2 extras, 3 car decals and 10 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| New Orleans, LA | 0 | (a postcard) |
| Bay St. Louis, MS | 58 | Gulf Green paint |
| Biloxi, MS | 86 | Flamingo decal |
| Mobile, AL | 148 | Panama Hat |
| Gulf Shores, AL | 197 | White Sand paint |
| Pensacola, FL | 231 | Lifeguard Top |
| Destin, FL | 278 | Emerald Coast paint |
| Panama City Beach, FL | 324 | Gulf Sunset decal |
| Apalachicola, FL | 393 | Duck Float |
| Cedar Key, FL | 600 | Mangrove paint |
| Tampa, FL | 729 | Guayabera |
| Sarasota, FL | 787 | Coral paint |
| Fort Myers, FL | 858 | Parrot |
| Naples, FL | 894 | Mango paint |
| Everglades City, FL | 925 | Airboat |
| Miami, FL | 1,001 | Art Deco Pink paint, Palm Tree decal |
| Homestead, FL | 1,030 | Key Lime paint |
| Key Largo, FL | 1,059 | Snorkel |
| Islamorada, FL | 1,076 | — |
| Marathon, FL | 1,109 | Seven Mile Blue paint |
| Bahia Honda, FL | 1,121 | — |
| Key West, FL | 1,157 | Gator paint |

**Canyon Country:** the seventh trip, a loop of about 1,080 miles from Las Vegas through the national parks of the Southwest and back to Hoover Dam, just outside Las Vegas. It climbs into Utah to Zion, over to Bryce Canyon and along Scenic Byway 12 through the Grand Staircase to Capitol Reef, across the desert to Arches and Moab, south past the buttes of Monument Valley and across the Navajo Nation to the Grand Canyon's South Rim, then back down to Williams and home along old Route 66 through Seligman and Kingman to the dam. It has its own scenery (red rock with arches, hoodoos and mesas among junipers and sagebrush, with heat shimmer and dust devils in summer and the odd dusting of snow in winter; pines along the canyon rim), roadside adventures (bighorn sheep, frybread, slickrock, flash floods, starry nights, condors, mule trains), white Utah beehive route signs by the road, six postcards (the Strip at night, Zion Canyon, Delicate Arch at sunset, Monument Valley, the Grand Canyon and Hoover Dam), and its own rewards: an **Off-Roader** that bounces along kicking up red dust (double-click to hop a rock), 2 hats, 2 outfits, 2 extras, 3 car decals and 14 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Las Vegas, NV | 0 | (a postcard) |
| St. George, UT | 117 | Slickrock paint |
| Zion, UT | 158 | Desert Sun Hat, Zion Red paint |
| Bryce Canyon, UT | 240 | Hoodoo Orange paint |
| Escalante, UT | 286 | Lizard decal |
| Boulder, UT | 313 | Sagebrush paint |
| Capitol Reef, UT | 359 | Fruita Orchard paint |
| Hanksville, UT | 396 | Trail Map |
| Green River, UT | 452 | Juniper paint |
| Arches, UT | 500 | Delicate Arch decal |
| Moab, UT | 505 | Off-Roader |
| Monticello, UT | 559 | Park Ranger Shirt |
| Bluff, UT | 605 | Turquoise paint |
| Mexican Hat, UT | 629 | — |
| Monument Valley, UT | 649 | Bandana, Monument Red paint |
| Kayenta, AZ | 672 | Desert Poncho |
| Tuba City, AZ | 745 | — |
| Cameron, AZ | 769 | Bolo Tie |
| Desert View, AZ | 802 | Canyon Dusk paint |
| Grand Canyon, AZ | 824 | Rim Rock paint, Dark Sky decal |
| Williams, AZ | 881 | Ponderosa paint |
| Seligman, AZ | 923 | Mother Road paint |
| Kingman, AZ | 1,010 | Diner Mint paint |
| Hoover Dam, NV | 1,079 | Lake Mead Blue paint |

**New England Coast:** the eighth trip, about 745 miles from Philadelphia up the Atlantic coast to Acadia National Park in Maine. It starts at the Liberty Bell and Independence Hall, takes I-95 and US 1 across New Jersey to New York City, then follows I-95 and US 1 along Long Island Sound to New Haven and the old seaport at Mystic, crosses the bridges of Narragansett Bay to Newport, goes up to Providence and out onto Cape Cod, round by Plymouth to Boston, along the North Shore through Salem and Gloucester, and up US 1 through Portsmouth into Maine: Ogunquit, Portland, Wiscasset, Camden and the Penobscot River at Bucksport, to Bar Harbor and up the summit road to the top of Cadillac Mountain. It has its own scenery (spruce and birch on rocky shores, lighthouses, grey-shingled lobster shacks and traps stacked by the road, with fog rolling in on summer mornings and snow in winter), roadside adventures (puffins, seals, fried clams, wild blueberries, foghorns, lobster pounds, sea breezes), US 1 shields by the road, six postcards (Independence Hall, the Statue of Liberty, a Newport mansion on the Cliff Walk, Beacon Hill in autumn, Portland Head Light and sunrise from Cadillac Mountain), and its own rewards: a **Lobster Boat** that chugs across its own little harbour (double-click to toss out a buoy), 2 hats, 2 outfits, 2 extras, 3 car decals and 11 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Philadelphia, PA | 0 | (a postcard) |
| New York City, NY | 89 | Liberty Bell paint |
| New Haven, CT | 165 | Clam Shack paint |
| Mystic, CT | 219 | Anchor decal |
| Newport, RI | 265 | Cable-Knit Sweater, Nantucket Red paint |
| Providence, RI | 296 | Sea Smoke paint |
| Hyannis, MA | 368 | Weathered Shingle paint |
| Plymouth, MA | 398 | — |
| Boston, MA | 438 | Cranberry paint |
| Salem, MA | 453 | — |
| Gloucester, MA | 469 | Fisherman's Bibs |
| Portsmouth, NH | 525 | Buoy Yellow paint |
| Ogunquit, ME | 541 | Lobster Buoy |
| Portland, ME | 576 | Lobster Boat, Lighthouse decal |
| Freeport, ME | 592 | Pine Tree State paint |
| Wiscasset, ME | 620 | Lobster, Lobster Red paint |
| Camden, ME | 661 | — |
| Bucksport, ME | 697 | Puffin |
| Bar Harbor, ME | 736 | Humpback decal, Wild Blueberry paint |
| Acadia, ME | 745 | Cadillac Sunrise paint, Blueberry Pail |

**Colorado Rockies:** the ninth trip, about 645 miles from Denver up into the mountains and down to the top of Pikes Peak. It goes up US 36 to Boulder under the Flatirons, to Estes Park, over Trail Ridge Road, the highest paved through road in the country, to Grand Lake, down US 40 over Berthoud Pass to Winter Park, along I-70 to the old mining town of Georgetown and over Vail Pass, up to Leadville at two miles high, down the Arkansas valley under the Collegiate Peaks to Buena Vista and Salida, across the San Luis Valley to the Great Sand Dunes and Alamosa, over La Veta Pass and up I-25 along the Front Range through Pueblo to Colorado Springs, and up the Pikes Peak Highway to the summit. It has its own scenery (ponderosa pines and grassland along the Front Range; aspen groves, firs and grazing elk in the mountain valleys; bare tundra, rocks and snow fences above the trees; and dunes and rabbitbrush in the San Luis Valley), with afternoon thunderstorms in summer and plenty of snow in winter, roadside adventures (bugling elk and golden aspens in the fall, bighorn sheep, marmots, gold panning, whitewater rafting, hot springs, sandboarding, green chile roasting by the road in late summer, chinook winds), US 24 shields by the road, five postcards, and its own rewards: a **Steam Engine** that lays its own track along the taskbar (double-click for the whistle), 2 hats (including a Marmot that perches on your head), 1 outfit, 2 extras, 3 car decals and 12 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Denver, CO | 0 | (a postcard) |
| Boulder, CO | 29 | Flatirons paint |
| Estes Park, CO | 66 | Ski Hat |
| Trail Ridge Road, CO | 89 | Columbine decal, Alpine Tundra paint |
| Grand Lake, CO | 111 | Grand Lake paint |
| Winter Park, CO | 147 | Puffer Jacket |
| Georgetown, CO | 178 | Steam Engine, Boiler Black paint |
| Vail, CO | 229 | Skis, Fresh Powder paint |
| Leadville, CO | 267 | Marmot, Cloud City paint |
| Buena Vista, CO | 301 | Aspen Gold paint, Aspen Leaves decal |
| Salida, CO | 325 | Bull Elk decal |
| Great Sand Dunes, CO | 415 | Sandboard, Dune Shadow paint |
| Alamosa, CO | 449 | Sangre de Cristo paint |
| Walsenburg, CO | 521 | — |
| Pueblo, CO | 571 | Green Chile paint |
| Colorado Springs, CO | 615 | Garden of the Gods paint |
| Pikes Peak, CO | 645 | Alpenglow paint |

**Cascade Volcanoes:** the tenth trip, about 695 miles from Seattle past the volcanoes of the Cascade Range to Crater Lake. It goes down I-5 to Tacoma, up through Elbe to Paradise in the meadows below Mount Rainier's glaciers, back round by the logging town of Morton to Castle Rock, up the Spirit Lake Highway into the blast zone of Mount St. Helens, down to Portland, up the Columbia River Gorge past Multnomah Falls to Hood River, round Mount Hood to Timberline Lodge, down US 26 out of the trees into the high desert at Madras, by the orange walls of Smith Rock to Bend and the cinder cone of Lava Butte, and down US 97 and round the rim to Crater Lake. It has its own scenery (deep fir forest with ferns and mossy old stumps, and a snowy volcano showing through now and then; waterfalls down the Gorge's cliffs; wildflower meadows high on the volcanoes, snowed in all winter; and juniper, sage and black lava rock in the high desert), lots of rain west of the mountains, roadside adventures (drive-thru espresso, orcas in the sound, banana slugs, a glimpse of Bigfoot, salmon leaping up the fish ladder, the wind howling up the Gorge, marionberry pie, marmots and lupine in the meadows, obsidian and lava tubes, floating the river in Bend), US 97 shields by the road, six postcards, and its own rewards: a **Car Ferry** that crosses its own little sound with cars parked on deck and sounds its horn leaving the dock (double-click for the horn any time), a Bigfoot that perches on your head, 2 extras, 3 car decals and 12 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Seattle, WA | 0 | (a postcard) |
| Tacoma, WA | 32 | Car Ferry, Puget Sound paint, Orca decal |
| Paradise, WA | 104 | Glacier paint, Lupine paint |
| Morton, WA | 152 | Bigfoot |
| Castle Rock, WA | 203 | Coffee Cup |
| Mount St. Helens, WA | 254 | Volcano decal, Volcanic Ash paint |
| Portland, OR | 362 | Rose City paint |
| Multnomah Falls, OR | 392 | Gorge Moss paint, Salmon decal |
| Hood River, OR | 424 | Hood River Pear paint |
| Timberline Lodge, OR | 472 | Ice Axe, Timberline paint |
| Madras, OR | 539 | — |
| Smith Rock, OR | 564 | Smith Rock paint |
| Bend, OR | 590 | High Desert Sage paint |
| Lava Butte, OR | 601 | Obsidian paint |
| Crater Lake, OR | 695 | Crater Lake Blue paint |

**Hill Country and Big Bend:** the eleventh trip, about 790 miles from San Antonio across the Texas Hill Country and out west to the Rio Grande in Big Bend National Park. It goes up I-35 to New Braunfels to float the Comal, through Wimberley by the springs of Jacob's Well to Austin, west on US 290 through Johnson City to the German town of Fredericksburg, up Ranch Road 965 to the pink granite dome of Enchanted Rock, round by Llano and Mason to Junction, out along I-10 across the Edwards Plateau to Fort Stockton, up into the Davis Mountains to Fort Davis and the observatory, to Marfa, Alpine and Marathon, and down US 385 into Big Bend, up to the Chisos Basin and down the Ross Maxwell Scenic Drive to Santa Elena Canyon. It has its own scenery (live oaks, junipers, limestone, longhorns and peach stands in the Hill Country, with bluebonnets in spring; grassland, windmills and yucca in the Trans-Pecos; and ocotillo, cactus and bare mesas in the Chihuahuan Desert, hot in summer, with monsoon storms), roadside adventures (kolaches, armadillos, swimming holes, brisket, a dance hall, a star party, javelinas, hot springs by the river, and a roadrunner racing you along the shoulder), US 90 shields by the road, seven postcards, and its own rewards: a **River Tube** that floats down its own little river with a cooler bobbing behind (double-click to splash), an Armadillo that perches on your head, a Peach Basket, 3 car decals and 11 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| San Antonio, TX | 0 | (a postcard) |
| New Braunfels, TX | 31 | River Tube, Comal River paint |
| Wimberley, TX | 62 | Jacob's Well paint |
| Austin, TX | 101 | Bats at Dusk decal, Capitol Granite paint |
| Johnson City, TX | 151 | Pedernales Limestone paint |
| Fredericksburg, TX | 181 | Peach Basket, Hill Country Peach paint |
| Enchanted Rock, TX | 199 | Enchanted Pink paint |
| Llano, TX | 222 | Armadillo |
| Junction, TX | 301 | Longhorn decal |
| Fort Stockton, TX | 498 | Roadrunner decal |
| Fort Davis, TX | 591 | Star Party paint |
| Marfa, TX | 612 | Marfa Lights paint |
| Alpine, TX | 638 | — |
| Marathon, TX | 669 | Desert Sky paint |
| Chisos Basin, TX | 746 | Chisos Rhyolite paint |
| Santa Elena Canyon, TX | 792 | Rio Grande paint |

**Great Lakes:** the twelfth trip, about 915 miles from the Sleeping Bear Dunes on Lake Michigan to Duluth at the far end of Lake Superior. It goes from the dunes to Traverse City and the cherry orchards, up US 31 along the shore through Charlevoix and Petoskey to Mackinaw City, over the five-mile Mackinac Bridge and up I-75 to the Soo Locks at Sault Ste. Marie, out to the lighthouse at Whitefish Point, round by Tahquamenon Falls and over to Grand Marais, along the Pictured Rocks to Munising, on M-28 to Marquette, up US 41 through Houghton to Copper Harbor at the tip of the Keweenaw, back down to Lake of the Clouds in the Porcupine Mountains, along US 2 by Ironwood into Wisconsin, up to Bayfield and the Apostle Islands, and round the lake to Duluth. It has its own scenery (cherry orchards, birches, dunes and lighthouses along Lake Michigan; pines, birches, rocky shore, waterfalls and pasty shops along Lake Superior, snowy in winter), roadside adventures (cherries, the dune climb, fudge, Petoskey stones, a freighter's horn, moose, pasties, agates, the northern lights and lake-effect snow), US 2 shields by the road, eight postcards, five souvenirs (a cherry pie, a Petoskey stone, fudge, an agate and a pasty), and its own rewards: a **Lake Freighter**, a long ore boat that steams across its own little lake and blows its whistle leaving port (double-click for the whistle), Moose Antlers to wear, a Kayak Paddle, 3 car decals and 14 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Sleeping Bear Dunes, MI | 0 | (a postcard) |
| Traverse City, MI | 24 | Cherries decal, Montmorency Cherry paint |
| Charlevoix, MI | 73 | Mushroom House Stone paint |
| Petoskey, MI | 90 | Petoskey Stone paint |
| Mackinaw City, MI | 126 | Suspension Bridge decal, Straits Blue paint |
| Sault Ste. Marie, MI | 182 | Lake Freighter, Soo Locks Grey paint |
| Whitefish Point, MI | 254 | November Gale paint |
| Tahquamenon Falls, MI | 280 | Root Beer Falls paint |
| Grand Marais, MI | 339 | Lake Superior Agate paint |
| Munising, MI | 400 | Kayak Paddle, Pictured Rocks paint |
| Marquette, MI | 442 | Iron Ore paint |
| Houghton, MI | 541 | Keweenaw Copper paint |
| Copper Harbor, MI | 588 | Moose Antlers |
| Porcupine Mountains, MI | 709 | Lake of the Clouds paint |
| Ironwood, MI | 769 | Moose decal |
| Bayfield, WI | 830 | Sea Cave Sandstone paint |
| Duluth, MN | 913 | Superior Blue paint |

**Pioneer Trail:** the thirteenth trip, about 2,090 miles west along the old wagon road from Independence, Missouri, to Oregon City. It crosses the Kansas prairie by Topeka and Marysville into Nebraska, follows the Platte River past Kearney, Ogallala and Ash Hollow to Chimney Rock and Scotts Bluff, goes on into Wyoming by Fort Laramie and Register Cliff, past Casper to Independence Rock, over the Continental Divide at South Pass, round by Fort Bridger into Idaho's Bear Lake valley and Soda Springs, down the Snake River by Pocatello, Twin Falls and Three Island Crossing to Boise, over into Oregon at Farewell Bend, through Baker City and the Blue Mountains to Pendleton, along the Columbia to The Dalles, and round Mount Hood to the end of the trail at Oregon City, mostly on US 26, I-80 and I-84. It has its own scenery (grass, cottonwoods, Chimney Rock and old covered wagons along the Platte; sagebrush and pronghorn in Wyoming; sage, lava rock and hay along the Snake), roadside adventures (sandhill cranes, wagon ruts, a Pony Express rider, bison, a racing pronghorn, names carved in the rock, a Wyoming tailwind, a river ford, the potato harvest and a fiddle tune round the campfire), US 26 shields by the road, twelve postcards, six souvenirs (a trail guide, a mail pouch, a model of Chimney Rock, a bottle of spring soda, a big potato and huckleberry jam), and its own rewards: a **Covered Wagon**, pulled by an ox along the taskbar with dust puffing from its wheels and a lantern swinging at the front (double-click to crack on), a Sunbonnet to wear, a Fiddle, 3 car decals and 25 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Independence, MO | 0 | (a postcard) |
| Topeka, KS | 77 | Sunflower paint |
| Marysville, KS | 175 | Pony Express Rider decal, Pony Express paint |
| Fairbury, NE | 237 | Wagon Ruts paint |
| Kearney, NE | 402 | Sandhill Crane paint |
| Ogallala, NE | 548 | South Platte paint |
| Ash Hollow, NE | 577 | Windlass Hill paint |
| Chimney Rock, NE | 650 | Covered Wagon, Chimney Rock decal |
| Scotts Bluff, NE | 669 | Mitchell Pass paint |
| Fort Laramie, WY | 728 | Sunbonnet, Fort Adobe paint |
| Guernsey, WY | 740 | Register Cliff paint |
| Casper, WY | 851 | North Platte paint |
| Independence Rock, WY | 905 | Wagon Wheel decal, Sweetwater paint |
| South Pass, WY | 1,021 | Continental Divide paint |
| Fort Bridger, WY | 1,170 | Fiddle, Trading Post Red paint |
| Montpelier, ID | 1,287 | Bear Lake Turquoise paint |
| Soda Springs, ID | 1,317 | Soda Spring paint |
| Pocatello, ID | 1,374 | Fort Hall Timber paint |
| Twin Falls, ID | 1,492 | Snake River paint |
| Three Island Crossing, ID | 1,557 | River Ford paint |
| Boise, ID | 1,626 | City of Trees paint |
| Farewell Bend, OR | 1,704 | Farewell Bend Sage paint |
| Baker City, OR | 1,753 | Gold Rush paint |
| La Grande, OR | 1,796 | Grande Ronde paint |
| Pendleton, OR | 1,846 | Wool Blanket paint |
| The Dalles, OR | 1,972 | Columbia Blue paint |
| Government Camp, OR | 2,034 | Mount Hood Snow paint |
| Oregon City, OR | 2,092 | Willamette Green paint |

**Big Sky Country:** the fourteenth trip, about 675 miles north from Jackson, Wyoming, to St. Mary, Montana, on the edge of Glacier. It runs under the Tetons past Jenny Lake and Oxbow Bend, into Yellowstone by West Thumb, round the geyser basins at Old Faithful, Grand Prismatic Spring and Norris, to the falls at Canyon Village, through the Lamar Valley by Tower-Roosevelt to the terraces of Mammoth Hot Springs, out under the arch at Gardiner and down Paradise Valley to Livingston, over to Bozeman and Three Forks at the head of the Missouri, up to Helena and across to Missoula, north past Flathead Lake at Polson, and over Glacier on the Going-to-the-Sun Road by Lake McDonald and Logan Pass, mostly on US 89, I-90, US 93 and US 2. It has its own scenery (the jagged Tetons, steaming geysers, bison and moose in the meadows, mountain goats on the high rocks), roadside adventures (a bison jam, a geyser going up, a moose in the willows, a bugling elk, a cattle drive, a chinook wind, a cherry stand, goats on the road, a huckleberry shake and a sky that goes on for ever), US 89 shields by the road, ten postcards, six souvenirs (an antler arch, a geyser snow globe, a bison plush, a gold pan, Flathead cherries and glacier pebbles), and its own rewards: a **Horse** that trots along the taskbar kicking up dust (double-click to make it jump), a Bison Cap to wear, a Lasso, 3 car decals and 18 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Jackson, WY | 0 | (a postcard) |
| Jenny Lake, WY | 20 | Grand Teton Granite paint |
| Oxbow Bend, WY | 34 | Teton Peaks decal, Oxbow Bend paint |
| West Thumb, WY | 80 | West Thumb Blue paint |
| Old Faithful, WY | 97 | **Horse**, Geyser decal |
| Grand Prismatic Spring, WY | 104 | Prismatic Orange paint |
| Norris Geyser Basin, WY | 127 | Norris Milk paint |
| Canyon Village, WY | 139 | Bison Cap, Canyon Yellow paint |
| Tower-Roosevelt, WY | 157 | Lamar Valley paint |
| Mammoth Hot Springs, WY | 175 | Travertine paint |
| Gardiner, MT | 180 | North Gate Stone paint |
| Livingston, MT | 234 | Paradise Valley paint |
| Bozeman, MT | 259 | Lasso, Bridger Blue paint |
| Three Forks, MT | 292 | Headwaters paint |
| Helena, MT | 360 | Last Chance Gold paint |
| Missoula, MT | 472 | Clark Fork paint |
| Polson, MT | 542 | Flathead Cherry paint |
| Lake McDonald, MT | 627 | Mountain Goat decal, Lake McDonald Pebble paint |
| Logan Pass, MT | 657 | Going-to-the-Sun paint |
| St. Mary, MT | 674 | St. Mary Blue paint |

**Atlantic Coast:** the fifteenth trip, about 825 miles south from Cape Hatteras on North Carolina's Outer Banks to St. Augustine, Florida. It runs up the banks on NC 12 by Rodanthe and the Bodie Island lighthouse to Kitty Hawk, where the first airplane flew, crosses to Manteo on Roanoke Island, goes inland round Pamlico Sound to New Bern, back to the sea at Beaufort, on down US 17 to Wilmington, the Grand Strand at Myrtle Beach, Georgetown and Charleston, through the Lowcountry by Beaufort, South Carolina, to Savannah, down the Georgia coast by Darien to Jekyll Island, over into Florida at Fernandina Beach, and down A1A to St. Augustine. It has its own scenery (dunes, sea oats and lighthouses on the Outer Banks; live oaks hung with moss, palmettos and shrimp boats in the Lowcountry), roadside adventures (wild horses on the beach, a kite festival over the dunes, pelicans, dolphins in the inlet, baby sea turtles in summer, boiled peanuts, the shrimp boats coming in, a carriage under the oaks, sweet tea and a nor'easter), US 17 shields by the road, nine postcards, six souvenirs (a striped lighthouse, a model of the first airplane, a pirate flag, a sweetgrass rose, pralines and a little fort cannon), and its own rewards: a **Glider**, an old two-winged glider your buddy rides between the wings, flying laps of the screen with no engine, just the wind streaking past (double-click to loop the loop), a Shrimp Cap to wear, a Sweetgrass Basket, 3 car decals and 16 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Cape Hatteras, NC | 0 | (a postcard) |
| Rodanthe, NC | 23 | Pea Island Marsh paint |
| Bodie Island, NC | 40 | Dune Kite decal, Bodie Stripe paint |
| Kitty Hawk, NC | 46 | **Glider**, Kitty Hawk Sand paint |
| Manteo, NC | 51 | Roanoke Sound paint |
| New Bern, NC | 192 | Neuse River paint |
| Beaufort, NC | 222 | Shackleford Bay paint |
| Wilmington, NC | 312 | Cape Fear paint |
| Myrtle Beach, SC | 382 | Grand Strand paint |
| Georgetown, SC | 417 | Rice Field Gold paint |
| Charleston, SC | 475 | Sweetgrass Basket, Rainbow Row Pink paint |
| Beaufort, SC | 550 | Live Oak decal, Salt Marsh paint |
| Savannah, GA | 621 | Savannah Square paint |
| Darien, GA | 679 | Shrimp Cap, Shrimp Boat White paint |
| Jekyll Island, GA | 698 | Sea Turtle decal, Driftwood paint |
| Fernandina Beach, FL | 752 | Amelia Teal paint |
| St. Augustine, FL | 824 | Coquina paint |

**Lincoln Highway:** the sixteenth trip, about 2,990 miles coast to coast on the first road across America, from Times Square in New York City to Lincoln Park in San Francisco. It crosses New Jersey by Princeton, runs through Philadelphia, out through the farms of Lancaster to Gettysburg, over the Alleghenies by Bedford to Pittsburgh, across Ohio by Canton, Indiana by Fort Wayne and Illinois by DeKalb, over the Mississippi at Clinton, through the Iowa corn by Cedar Rapids, Tama (where a little bridge spells out the highway's name) and Ames, down to Council Bluffs on the Missouri, along the Platte through Nebraska by Grand Island and North Platte, up to Cheyenne and over Sherman Summit, the highway's highest point, across the Red Desert by Rawlins and Rock Springs, down to Salt Lake City, across the loneliest road in Nevada by Ely and Austin, over the Sierra to Lake Tahoe and down to the Pacific, mostly on US 30, I-80 and US 50. It has its own scenery in Pennsylvania (stone barns, silos, covered bridges and the old road's red, white and blue marker posts), roadside adventures (a horse and buggy, shoofly pie, soft pretzels, a covered bridge, a marker post, a tunnel through the mountain, apple butter in the fall, sandhill cranes on the Platte in spring, a mile-long coal train and the loneliest road), US 30 shields by the road, ten postcards, seven souvenirs (a New Year's ball, a stovepipe hat, a giant coffee pot, an incline car, a highway marker, a summit pennant and a wooden speedboat), and its own rewards: a **Touring Car**, an open car from the early days of motoring with brass lamps and wooden wheels (double-click for the horn), a Motoring Cap and Goggles, a Road Map, 3 car decals and 25 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Times Square, NY | 0 | (a postcard) |
| Princeton, NJ | 46 | Old Nassau Orange paint |
| Philadelphia, PA | 89 | Market Street Brick paint |
| Lancaster, PA | 143 | **Touring Car**, Buggy Black paint |
| Gettysburg, PA | 200 | Highway Marker decal, Union Blue paint |
| Bedford, PA | 277 | Allegheny Mist paint |
| Pittsburgh, PA | 367 | Motoring Cap and Goggles, Steel City Gold paint |
| Canton, OH | 453 | Buckeye Red paint |
| Fort Wayne, IN | 668 | Three Rivers Green paint |
| DeKalb, IL | 881 | Corn Silk paint |
| Clinton, IA | 969 | River Bluff paint |
| Cedar Rapids, IA | 1,048 | Cedar River paint |
| Tama, IA | 1,094 | Corn Cob decal, Tama Concrete paint |
| Ames, IA | 1,149 | Campanile Brick paint |
| Council Bluffs, IA | 1,310 | Loess Hills paint |
| Grand Island, NE | 1,458 | Prairie Dusk paint |
| North Platte, NE | 1,592 | Platte Sandbar paint |
| Cheyenne, WY | 1,807 | Road Map, Frontier Tan paint |
| Sherman Summit, WY | 1,837 | Summit Granite paint |
| Rawlins, WY | 1,952 | Red Desert paint |
| Rock Springs, WY | 2,056 | Green River paint |
| Salt Lake City, UT | 2,235 | Beehive decal, Salt Lake White paint |
| Ely, NV | 2,473 | Loneliest Road paint |
| Austin, NV | 2,614 | Toiyabe Silver paint |
| Lake Tahoe, CA | 2,808 | Tahoe Blue paint |
| Lincoln Park, CA | 2,992 | Land's End Fog paint |

**Alaska Highway:** the seventeenth trip, about 1,460 miles north on the Alcan, the road built through the wilderness in 1942, from the Mile 0 post in Dawson Creek, British Columbia, to Fairbanks, Alaska. It runs up through the Peace River farmland to Fort St. John and Fort Nelson, over the Northern Rockies by Summit Lake and jade-green Muncho Lake to the Liard River hot springs, into the Yukon at Watson Lake and its Sign Post Forest, along Teslin Lake to Whitehorse on the Yukon River, past the icefields of Kluane by Haines Junction and Destruction Bay, over the frost heaves to Beaver Creek and across into Alaska at Tok, to the end of the highway at Delta Junction and on by North Pole to Fairbanks, on BC 97, Yukon 1 and Alaska 2. Its map shows the north, and on the wall map and the trip cards Alaska sits in a box at the bottom corner of the lower 48. It has its own scenery (black spruce, caribou, stone sheep, grizzlies, fireweed, log caches on stilts, signpost forests, the oil pipeline and glaciers), a long snowy season and the northern lights on clear dark nights from late summer to spring, roadside adventures (black bears, wood bison on the road, stone sheep, frost heaves, the midnight sun, the aurora, mosquitoes, a soak at Liard, cinnamon buns as big as your head, caribou, glaciers, gravel stretches, canola fields and the pipeline), brown Alaska Highway signs by the road, two diner dishes (a giant cinnamon bun in Fort Nelson and a reindeer dog in Fairbanks), eight postcards, five souvenirs (a jade stone, a hometown sign, a sternwheeler, a candy cane from North Pole and an ulu), and its own rewards: a **Dog Sled**, pulled by two huskies with the buddy riding behind (double-click to call "Hike!"), a Sled Husky companion, a Raven to perch on your head, a Gold Pan, 3 car decals and 15 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Dawson Creek, BC | 0 | (a postcard) |
| Fort St. John, BC | 46 | Mile Zero White paint |
| Fort Nelson, BC | 282 | Muskwa River paint |
| Summit Lake, BC | 368 | Stone Sheep paint |
| Muncho Lake, BC | 436 | **Dog Sled**, Sled Husky, Muncho Jade paint |
| Liard Hot Springs, BC | 471 | Hot Spring Steam paint |
| Watson Lake, YT | 600 | Milepost decal, Sign Post Green paint |
| Teslin, YT | 762 | Nisutlin Bay paint |
| Whitehorse, YT | 872 | Raven, Klondike Gold paint |
| Haines Junction, YT | 967 | Kluane Ice paint |
| Destruction Bay, YT | 1,032 | Gold Pan, Icefield Blue paint |
| Beaver Creek, YT | 1,148 | Beringia Tundra paint |
| Tok, AK | 1,257 | Northern Lights decal, Tanana Silt paint |
| Delta Junction, AK | 1,365 | End of the Highway paint |
| North Pole, AK | 1,447 | North Pole decal, Candy Cane paint |
| Fairbanks, AK | 1,460 | Aurora Green paint |

**Road to Hana:** the eighteenth trip, only about 60 miles but some 600 curves and dozens of one-lane bridges, along the rainforest coast of East Maui, Hawaii, from Kahului to Kipahulu. It runs on HI 36 through the old sugar town of Pa'ia and past the windsurfers at Ho'okipa, then on HI 360 into the jungle at Twin Falls, past the rainbow eucalyptus at Kaumahina, the taro patches of Ke'anae, the Wailua overlook and Three Bears Falls, the fruit stands of Nahiku and the black-sand beach at Wai'anapanapa to Hana, and on round the coast by Hamoa Beach and Wailua Falls to the pools of 'Ohe'o at Kipahulu. Its map shows East Maui in fine detail, and on the wall map and the trip cards Hawaii sits in its own box beside Alaska. It has its own scenery (palms, banana plants, rainbow eucalyptus, bamboo, taro patches, waterfalls, black lava rock, banana bread stands and yellow ONE LANE BRIDGE signs), warm rain showers (and no snowmen at the holidays, only string lights), roadside adventures (one-lane bridges, hairpin bends, banana bread, a swim under a waterfall, double rainbows, sea turtles, passing showers, windsurfers, humpback whales in winter, shave ice and fresh coconuts), Hawaii route markers by the road, two diner dishes (shave ice in Pa'ia and banana bread at Ke'anae), six postcards, five souvenirs (a flower lei, a little surfboard, a painted coconut, a jar of black sand and an "I survived the Road to Hana" shirt), and its own rewards: an **Outrigger Canoe**, paddled along the coast (double-click to catch a wave), a Nene companion, a Hibiscus Flower to tuck over one ear, a Ukulele, 3 car decals and 13 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Kahului, HI | 0 | (a postcard) |
| Pa'ia, HI | 7 | Pa'ia Storefront paint |
| Ho'okipa, HI | 9 | Plumeria decal, Ho'okipa Surf paint |
| Twin Falls, HI | 18 | Twin Falls Mist paint |
| Kaumahina, HI | 28 | Rainbow Eucalyptus paint |
| Ke'anae, HI | 32 | **Outrigger Canoe**, Taro Leaf paint |
| Wailua Overlook, HI | 34 | Hibiscus Flower, Wailua Coral paint |
| Three Bears Falls, HI | 39 | Three Bears Moss paint |
| Nahiku, HI | 44 | Ukulele, Nahiku Coconut paint |
| Wai'anapanapa, HI | 48 | Gecko decal, Black Sand paint |
| Hana, HI | 50 | Nene, Hana Bay Blue paint |
| Hamoa Beach, HI | 53 | Hamoa Sand paint |
| Wailua Falls, HI | 56 | Maui Rainbow decal, Plumeria Pink paint |
| Kipahulu, HI | 60 | 'Ohe'o Pools paint |

**Icefields Parkway:** the nineteenth trip, about 185 miles through the Canadian Rockies from Banff to Jasper, Alberta, past more than a hundred glaciers. It leaves Banff on the Trans-Canada Highway, takes the old Bow Valley Parkway (AB 1A) under Castle Mountain by Johnston Canyon to Lake Louise, then follows the Icefields Parkway (AB 93) north by Hector Lake, Bow Lake and the Peyto Lake lookout, down the Mistaya to Saskatchewan River Crossing, up the Big Hill past the Weeping Wall to the Columbia Icefield and the Athabasca Glacier, and down the Sunwapta and the Athabasca by their waterfalls to Jasper. Its map shows the mountains in detail, and on the wall map and the trip cards the Rockies share Alaska's box. It has its own scenery (spruce and fir under the peaks, elk in the Bow Valley, bighorn sheep and mountain goats on the rocks, grizzlies, glaciers hanging over the road and waterfalls), a long snowy season and the northern lights over Jasper's dark-sky preserve, roadside adventures (elk jams, bear jams in summer, bighorns licking the road salt, the Athabasca Glacier, a turquoise lake, a mile-long freight train beside the river and the aurora), AB 93 shields by the road, two diner dishes (Saskatoon berry pie in Banff and poutine in Jasper), six postcards, four souvenirs (a maple-leaf bottle of syrup, a red canoe, an inukshuk and a bottle of glacier water), and its own rewards: a **Glacier Snowcoach**, a tall coach on giant balloon tyres (double-click for the horn), a Mountain Goat companion, a striped Toque, a Bear Bell, 2 car decals and 12 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Banff, AB | 0 | (a postcard) |
| Johnston Canyon, AB | 14 | Johnston Canyon Mist paint |
| Lake Louise, AB | 37 | Toque, Lake Louise paint |
| Hector Lake, AB | 53 | Hector Green paint |
| Bow Lake, AB | 63 | Maple Leaf decal, Num-Ti-Jah Red paint |
| Peyto Lake, AB | 67 | Peyto Blue paint |
| Mistaya Canyon, AB | 81 | Mistaya Slate paint |
| Saskatchewan Crossing, AB | 88 | Bear Bell, Saskatchewan Crossing paint |
| Weeping Wall, AB | 104 | Weeping Wall Ice paint |
| Columbia Icefield, AB | 120 | **Glacier Snowcoach**, Mountain Goat, Glacier decal, Athabasca Glacier paint |
| Sunwapta Falls, AB | 150 | Sunwapta Spruce paint |
| Athabasca Falls, AB | 164 | Quartzite paint |
| Jasper, AB | 183 | Pyramid Mountain paint |

**Death Valley to Yosemite:** the twentieth trip, about 330 miles from the lowest place in North America to Yosemite Valley, all in California. It starts on the salt flats at Badwater Basin, 282 feet below sea level, runs up Badwater Road (CA 178) to Furnace Creek and across the valley on CA 190 by the Mesquite Flat dunes and Stovepipe Wells, over the Panamints to Panamint Springs and down to Lone Pine under Mount Whitney. Then it goes north up the Owens Valley on US 395, past Manzanar, Independence, Big Pine and Bishop, up to Mammoth Lakes, round the June Lake Loop (CA 158) to Mono Lake, and over Tioga Pass at 9,943 feet on CA 120, by Tuolumne Meadows and Olmsted Point, down into Yosemite Valley. Its map shows the mountains in detail. It has its own scenery (bare rock, dunes and salt below sea level; sagebrush and Joshua trees under the Sierra wall, with tufa towers at Mono Lake; and pines, granite and Half Dome over the pass), hardly any rain in Death Valley, deep snow up high, roadside adventures (the heat shimmer in summer and a superbloom in spring, fighter jets low down the canyons, the Sierra lit pink at sunrise, a hot spring, a black bear on Tioga Road, climbers on the granite and, in February, the firefall), US 395 shields by the road, two diner dishes (sheepherder bread in Bishop and fish tacos at Mono Lake), six postcards, four souvenirs (Badwater salt, a film reel from Lone Pine, a bristlecone pine cone and a Half Dome snow globe), and its own rewards: a **Dune Buggy** on fat sand tyres (double-click to jump a dune), a Roadrunner companion, a Desert Cap, a Paper Fan, 2 car decals and 15 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Badwater Basin, CA | 0 | (a postcard) |
| Furnace Creek, CA | 14 | Roadrunner, Big Thermometer decal, Artists Palette paint |
| Mesquite Dunes, CA | 37 | **Dune Buggy**, Mesquite Dunes paint |
| Panamint Springs, CA | 70 | Paper Fan, Panamint Dusk paint |
| Lone Pine, CA | 120 | Desert Cap, Mount Whitney paint, Alabama Hills paint |
| Manzanar, CA | 130 | |
| Independence, CA | 136 | Inyo Sky paint |
| Big Pine, CA | 162 | Bristlecone paint |
| Bishop, CA | 178 | Bishop Creek Aspen paint |
| Mammoth Lakes, CA | 220 | Mammoth Powder paint |
| June Lake, CA | 240 | June Lake paint |
| Mono Lake, CA | 254 | Mono Tufa paint |
| Tioga Pass, CA | 267 | Tioga Pass paint |
| Tuolumne Meadows, CA | 274 | Tuolumne Meadows paint |
| Olmsted Point, CA | 284 | Olmsted Granite paint |
| Yosemite Valley, CA | 329 | Half Dome decal, Half Dome Alpenglow paint |

**Romantic Road:** the twenty-first trip, and the first outside North America: about 240 miles across southern Germany, from the vineyards of Würzburg on the Main to Füssen at the foot of the Alps, on the Romantische Straße. It goes up the Tauber valley by Tauberbischofsheim, Bad Mergentheim, Weikersheim and Creglingen to Rothenburg ob der Tauber, over the Frankenhöhe by Schillingsfürst, Feuchtwangen and Dinkelsbühl, across the meteorite crater of the Nördlinger Ries to Nördlingen, by Harburg Castle down the Wörnitz to the Danube at Donauwörth, on to Augsburg and Friedberg, south up the Lech through Landsberg and Schongau, by the Wieskirche in its meadow, to Neuschwanstein and Hohenschwangau at Schwangau and the end of the road in Füssen. The roads keep their German numbers (B 25, B 17, St 2247 and the rest, the Bundesstraßen on yellow signs) and the places their German names. Its map shows Bavaria and Baden-Württemberg, with the Danube, the Main and the Alps, and on the wall map and the trip cards southern Germany has its own box out in the Atlantic, in the bottom-right corner. It has its own scenery (vineyards and half-timbered towns on the Tauber, town walls and gate towers, onion-domed churches and maypoles on the Lechfeld and in the Pfaffenwinkel, castles on their hills, cows in the meadows and the Alps over the Allgäu), with fog in the Tauber valley and snowy winters, an oompah polka station on the radio, roadside adventures (the grape harvest, storks on the church roofs, the night watchman's round, a warm pretzel, a maypole going up in May, a Christmas market in December, the cows coming down from the Alps in their flower crowns and a first view of Neuschwanstein), roe deer, storks, red squirrels and chamois for the field guide, brown Romantische Straße signs by the road, two diner dishes (a Schneeball in Rothenburg and Kässpatzen in Füssen), eight postcards, four souvenirs (a limewood angel, a nutcracker, a chip of suevite and King Ludwig's swan), a Fairy Tale paint in the gift shop, and its own rewards: an Alpine Hat, a Gingerbread Heart, 3 car decals and 18 paint colours.

| Stop | Mile | Unlocks |
| --- | --- | --- |
| Würzburg, BY | 0 | (a postcard) |
| Tauberbischofsheim, BW | 20 | Silvaner Gold paint |
| Bad Mergentheim, BW | 30 | Spa Park Green paint |
| Weikersheim, BW | 40 | Orangery paint |
| Creglingen, BW | 49 | Limewood paint |
| Rothenburg ob der Tauber, BY | 61 | Pretzel decal, Rothenburg Red paint |
| Schillingsfürst, BY | 73 | Falcon Grey paint |
| Feuchtwangen, BY | 85 | Cloister Stone paint |
| Dinkelsbühl, BY | 92 | Gable Pink paint |
| Nördlingen, BY | 109 | Suevite paint |
| Harburg, BY | 122 | Castle Ochre paint |
| Donauwörth, BY | 129 | Danube Blue paint |
| Augsburg, BY | 158 | Gingerbread Heart, Fugger Gold paint |
| Friedberg, BY | 162 | Friedberg Plum paint |
| Landsberg am Lech, BY | 191 | Lech Turquoise paint |
| Schongau, BY | 208 | Pfaffenwinkel Meadow paint |
| Wieskirche, BY | 222 | Rococo Pink paint |
| Schwangau, BY | 236 | Fairy-Tale Castle decal, Ludwig Blue paint |
| Füssen, BY | 238 | Alpine Hat, Edelweiss decal, Lute Maple paint |

**Choosing your next trip:** at the end of a trip the next one starts by itself, from its own beginning, and you keep everything. Usually that's the next one in the list (after Füssen, Route 66 again from Chicago), but the **Trip** tab's **Next trip** cards let you pick any trip to do next, including the one you're on: each shows the trip's road on a little map of the country, how long it is, how many of its rewards you've collected and how many times you've driven it. Finishing a trip sets off fireworks over your buddy, and the card at the end sums the trip up: its miles and how many days it took, and how many of its postcards and souvenirs you got. Its **Choose another trip** button opens the trip cards; for the first 25 miles of the trip you've just set off on, clicking a card swaps to that trip instead. Each finished trip is counted in **Stats**. Below the trip cards, the **Trip log** has a row for each trip you've finished; **Open** shows its page: the road on a map, each time you drove it (the dates, how many days it took, your best day, the vehicle you rode most and the postcards, souvenirs and rewards you first got on that drive), and the trip's postcards and souvenirs, the ones still to find in shadow. Under each drive, **Save as a journal page** saves it as a picture for your journal, in Pictures/Desktop Buddy: the road on a map, when and how many days, the miles, your best day, the ride, the keys you typed on it and your fastest typing, the companion you met, what you ate at the diners, up to four of the photos you took on it, taped in (or its postcards, if you took none), and the souvenirs you found. (Drives finished before the log began are counted, but not written up.) Miles are approximate. To change the trips or add another, edit `scripts/route.gd` (`TRIPS`).

**Your own trip:** above the trip cards, **Start at** and **End at** let you drive just part of the trip you've picked, say the Colorado Rockies from Leadville to Pikes Peak, or the Great Lakes from Marquette to Houghton. You set off from the start stop (with its postcard), and at the end stop your buddy celebrates the end of your trip and goes on to the next one. The map's red line starts where you set off. **Whole trip** goes back to the trip from end to end. Only driving a whole trip counts as driving it (for awards and the trip count); trips of your own still go in the trip log, as "Your own trip, Marquette to Houghton". In the first 25 miles after setting off, changing them changes the drive you've just begun. Tick **Drive it backwards** to set off from the far end instead: Duluth to Sleeping Bear Dunes, say, or Seattle back to Boston. The stops come in reverse order, the next-stop card and the Stops page count down towards the start, and the map's red line runs back from where you set off. Driving a whole trip backwards counts as driving it, and shows in the trip log as "Drive 2, backwards".

**Vehicles:** each one moves differently. On Foot walks along the taskbar; the Skateboard rolls along it and ollies; the Bicycle pedals along and rings its bell; the Little Car drives along it; the Sailboat sails its own little sea; the Surfboard rides its own wave, throwing spray; the Paddle Steamer churns along its own little river with its wheel turning and smoke puffing from its stacks; the Prop Plane takes off, flies laps, does loops and lands; the Magic Carpet glides and swoops trailing sparkles; the Airboat skims its own little swamp, its caged fan whirring; the Off-Roader bounces along on big knobbly tyres, kicking up red dust; the Lobster Boat chugs across its own little harbour with traps stacked on deck and diesel smoke puffing, and tosses a buoy over the stern when you double-click; the Hot Air Balloon drifts slowly on the breeze, swaying gently, floats over to visit your mouse and fires its burner now and then, lighting the envelope from inside (double-click to fire it yourself); the Snowmobile zips along the taskbar throwing up snow; the Steam Engine lays its own narrow-gauge track along the taskbar, puffing smoke from its stack (double-click for the whistle); the Car Ferry crosses its own little sound with cars parked on deck and smoke drifting from its funnel (double-click for the horn); the River Tube floats lazily down its own little river with a cooler bobbing behind, turning round now and then (double-click to kick up a splash); the Flying Saucer hovers anywhere and visits your mouse cursor; the Dog Sled is pulled along the taskbar by two huskies, snow flying from its runners (double-click to call "Hike!"); the Glacier Snowcoach rumbles along on giant balloon tyres, the buddy riding under its white roof, throwing up a little snow (double-click for the horn); the Dune Buggy skips along on fat sand tyres, its flag flying, throwing up pale sand (double-click to jump a dune); the Dragon flaps around and breathes fire.

**Your character:** the Garage's **Buddy** tab is where you change how your buddy looks. Your buddy stays in view on the left; on the right, pick a page (**Skin**, **Hair**, **Hair colour**, **Eyes**, **Brows**, **Mouth**, **Beard**, **Glasses**) and click a picture of your buddy's face to choose it. All of them are free: 9 skin tones, 14 hair colours, 12 hairstyles (short, buzz cut, spiky, mohawk, side part, curly, afro, bob, long, ponytail, space buns, bald), 6 kinds of eyes, 5 brows, 5 mouths, beards and mustaches, glasses and shades, and rosy cheeks. **Surprise me** rolls a new face and **Back to the start** puts the first one back. The tray icon and the map marker show your character too.

**Outfits:** the **Outfits** tab works like an inventory. Hats, clothes and extras each have their own page of slots, grouped by the trip they come from (with how many of each group you've found; it turns green when you have them all). A padlock marks the ones still locked and a gold tick the ones you're wearing. Click a slot to see it on your buddy with its details on the left (what it is, and where it's picked up or which award gives it), then **Wear it**. Hover to try one on, even before you've unlocked it. A search box and a **Show** picker at the top narrow the slots: type part of a name, a description or a trip, or show only what you've unlocked, what's still locked, or one trip's things. Hats work with every hairstyle: most squash the hair down (an afro puffs out under the brim), while crowns and bows sit on top of it. Hat slots show your buddy's head close up, clothes slots the outfit, and extras slots everything from the brow down at twice the size, so the details read at a glance. Anything held in the hand is drawn under the buddy's own fingers, in their skin tone.

48 hats, 34 sets of clothes and 35 extras. Free to start with: the Safari Hat, Hair Bow, Bow Tie, Backpack, and a Hoodie, Striped Sweater, Overalls, Dress and Varsity Jacket that come in any of 14 colours (picked on the **Clothes** page of the **Outfits** tab). The Cowboy Hat, Cowboy Vest and Hawaiian Shirt are picked up along the way. **Paint:** 263 colours for every vehicle, picked from swatches in the **Vehicles** tab (hover to see one on the car). **Car decals:** 55. **Engine:** 3 upgrades that speed up every vehicle and multiply your feet per key, up to x1.6.

Some items are **achievement rewards** instead (Golden Helmet, Flower Crown, Cape, Royal Robe, Solid Gold and Rainbow paint, Hot Flames decal).

## Ways to move faster

- **Typing:** 1 step per key. Holding a key down counts once.
- **Daily bonus:** +1,000 ft after your first 1,000 keys each day.
- **Daily goal:** pick how many keys you'd like to type each day (1,000 to 20,000) in the Garage's **Stats** tab. The buddy cheers when you're halfway, and reaching it gives bonus feet worth a tenth of the goal's keys, plus 10% more for every day in a row you've met it (up to double). Met days turn green in the 14-day chart.
- **Companions:** a Road Dog waiting at Pontiac on Route 66, a Riverboat Cat at Hannibal, a Raccoon at Copper Harbor, an Atlantic Puffin at Bar Harbor, a Whistling Marmot on Trail Ridge Road, a Jackrabbit at Marfa, a Farm Goose at Tama on the Lincoln Highway, a Sea Otter at Monterey, a Baby Gator at Everglades City, a Bison Calf at Tower-Roosevelt in Yellowstone, a Brown Pelican at Rodanthe, a Prairie Dog at Chimney Rock, a Sled Husky at Muncho Lake on the Alaska Highway, a Nene, Hawaii's own goose, at Hana, a Mountain Goat at the Columbia Icefield and a Roadrunner at Furnace Creek. Pick one on the **Companions** page of **Outfits** and it trots along behind your ride on the desktop, sits when you stop and curls up when your buddy sleeps. It hops (with a heart over it) when you pet your buddy, and you can click it for a hello in its own voice: a woof, a mew, a chitter, a honk, a squeak, a hiss, a husky's howl, a nene's soft "nay-nay" and so on. Click it three times quickly and it does its trick: the dog rolls over, the cat chases its tail, the otter floats on its back, the pelican scoops a fish out of the air, the prairie dog and the marmot pop down a hole, the jackrabbit boings, the husky zooms off down the road and back, the goose, the nene and the puffin flap, the gator does a death roll, and the raccoon and the bison give themselves a shake. When you pull into a big stop it takes to the place, and does something special where it's at home: the otter, the puffin and the goose dive in by the water, the pelican fishes, the gator basks in the swamps, the bison grazes and the prairie dog digs in out on the grass, the marmot whistles at the mountains, the jackrabbit zooms about in the desert the husky rolls in the snow up north and the nene nibbles ohelo berries in Hawaii. The more miles you go together, the better friends you get: Pal after 50 miles (it earns a blue collar with a gold tag), Good friend after 250 (a red bandana) and Best friend after 1,000 (a pink bow as well), and it wears what it's earned everywhere. The Companions page shows how far you've come together and how far it is to the next. Now and then a photo you take has your companion posing close up in the corner, with its name on the caption. It waits on the ground while you fly, stays ashore while you're afloat, and follows your buddy round the garage. Leave your buddy standing about in the garage and after a while it goes and curls up in its pet bed by the couch, next to its bowl. The bowl empties as you drive (it's empty after a day's goal of miles); click it to fill it up and your companion trots over to eat. The bed is a decoration too (under **Pet bed** in Decorate): a soggy cardboard box to start with, then a plaid cushion after 2 trips, a wicker basket after 9, a fluffy donut for 3 weekly challenges and a royal velvet bed after 24 trips. Each is drawn chibi style, with a big head, a shining eye and its own tail: the dog's wagging curl and red collar, the cat's stripes and long S-shaped tail, the raccoon's mask and bushy ringed tail, the marmot's golden belly, the jackrabbit's long black-tipped ears and white puff of a tail. The prairie dog sits bolt upright on the lookout, the gator scuttles on four stubby legs with its tail swinging, and the puffin, the goose and the pelican waddle on two webbed feet, flapping as they hurry to keep up. Running, each goes round four frames: legs stretching out and gathering in, the body rising between strides and the tail swinging behind. The Companions page shows each at exactly four times its size, so its pixels stay square. The hats, clothes and extras cubbies show their outfits at an exact zoom too (three times for hats and extras, four times for clothes).
- **Garage radio:** click the radio on the workbench to turn it on. It plays the station for wherever you are on your trip (Big Sky Waltz on the plains, Desert Twang out west, Bayou Shuffle down south, Holler Breakdown in the hills, Shoreline Surf on the coast, Mountain Air up high), or click again to go round the dial. Every song is made up on the spot, so you never hear the same one twice. It plays only while the Garage is open and goes quiet when you mute. Songs are written in the background, so typing never waits on them.
- **Weekly challenge:** each Monday brings a new challenge for the week, shown under the daily goal in **Stats** and on the calendar in the garage: type five days' worth of your daily goal, reach your goal on 4 days, type 500 keys or more on 5 days, or have one day of twice your goal. Each season names its weeks: a **Petal Sprint** in April and May, **Fair Tickets** in the summer, a **Leaf Pile** in the autumn and a **Snow Day** in the winter. Doing one is worth five days of goal bonuses in feet; two awards count the weeks you've done, and the first one you do in each season earns that season's paint (Cherry Petal, Fairground Red, Leaf Pile and Snow Day).
- **The road wakes up slowly:** a new game starts with just the road, the scenery and the traffic. Everything else comes along one thing at a time as the keys add up, and your buddy says so when it does: typing challenges at 20,000 keys, clouds to spot at 40,000, animals at 70,000, roadside adventures at 100,000, licence plates at 140,000, kites at 180,000, I Spy at 220,000, shooting stars at 260,000, hitchhikers at 300,000, mishaps at 350,000, banner planes at 400,000, yard sales at 450,000, rainbows at 500,000, road bingo at 550,000, seashells at 600,000, drive-ins at 650,000, car washes at 700,000, the state line quiz at 750,000, fireflies at 800,000, marshmallows at camp at 850,000 and road works at 900,000: about 90 days of heavy typing (10,000 keys a day), or about a year at the usual daily goal. A Collection page for something that hasn't come yet says how many keys to go. Anything you already have something from (an animal in the field guide, a kite in the shed) stays on the road. The list is `Unfolding.STEPS` in `scripts/unfolding.gd`.
- **Roadside adventures:** every few thousand keys something happens by the road: pie at a diner, a free fill-up, a hitchhiker who knows a shortcut, bison on the prairie, a roadrunner in the desert, oranges on the coast. Some give bonus feet; others (a tailwind, a long downhill) make your next few hundred keys go twice as far. They're listed in `scripts/roadside.gd`.
- **Typing challenges:** now and then (up to three times a day) a challenge pops up at the top of the buddy's window: a storm coming that you have to beat home, a hill to climb, an exit to make, a level crossing to clear before the train, or a tunnel and a convoy where you just have to keep typing without stopping. A bar shows how far along you are and the seconds left (it flashes orange in the last five). How many keys they ask for follows your typing speed over the past week, a little under your usual pace, so they're as much of a stretch for a quick typist as a slow one (until your speed is known, they ask the usual). Win and your next 300 keys count double. Right-click your buddy and pick **Practice a typing challenge** for one whenever you like: it's just for fun, so it doesn't use up the day's challenges, double your keys or count for awards. (The game only ever counts your keys, never which ones, so there's no practice for particular keys.) Turn them off under **Settings** (*Typing challenges on the road*). The challenges are in `scripts/challenges.gd`.
- **Road works:** every so often the road's dug up for a stretch: cones line the road, a crew waves a SLOW paddle and a digger works its bucket, and for the next 240 keys you go at 60% speed. Your buddy tells you when they start and when you're through. They come with the roadside adventures, and go when those are turned off.
- **Achievements:** 121 of them, for total keys, your best day, day streaks (500+ keys a day), daily-goal streaks, typing speed, petting and throwing your buddy, roadside adventures, typing challenges won, collecting, finishing each trip, and **See the USA** for finishing every one (it gives the Star-Spangled Hat). Four more count the states you've passed a stop in (46 states and provinces across all the trips): 5 for bonus feet, 10 for the **State Stickers** decal, 20 for the **Road Atlas** paint, and all of them for a big bonus. Six more count the **roads** you've driven (the named highways on the map: 10, 25 for the **Interstate Blue** paint, and every one) and the **towns** your route passes (100, 1,000 for the **Main Street** paint, and 5,000), and two the **souvenirs** you've picked up (10, and all of them). Three count the kinds of **fish** you've caught (1, 10 for the **Bass Boat Green** paint, and every one), two your **wishes** on shooting stars (1, and 25 for the **Stardust** paint), two the **night sky** log (5, and all of it), two the **gift shops** (your first buy, and everything in every shop) three the **licence plates** you've spotted (1, 25 for the **Plate Yellow** paint, and the whole board) three the **mishaps** you've fixed (1, 10 for the **Tow Truck Orange** paint, and every kind), three the **field guide** (your first animal, 15 for the **Ranger Green** paint, and every one) one for seeing both legends of the road, three for **road bingo** (your first line, 25 lines for the **Dauber Purple** paint, and a blackout) three for the **Guestbook** (your first hitchhiker, 8 for the **Thumbs Up Teal** paint, and everyone) two for **care packages** (your first, and 15 for the **Air Mail Red** paint) two for **I Spy** (your first win, and 20 for the **Eagle Eye Gold** paint) three for the **state line quiz** (your first right answer, 25 for the **Chalkboard Green** paint, and 10 in a row) three for **knick-knacks** (your first, 10 for the **Flea Market Mauve** paint, and every one) three for **car washes** (your first, 20 for the **Showroom Shine** paint, and letting your ride get completely filthy) three for **drive-in movies** (your first film, 6 for the **Marquee Pink** paint, and every one) three for **cloud spotting** (your first shape, 10 for the **Cumulus** paint, and every one) four for **rainbows** (your first pot of gold, 10 for the **Pot o' Gold** paint, a double rainbow, and a moonbow) four for **marshmallows** (your first s'more, 25 for the **Toasted Marshmallow** paint, 5 golden in a row, and setting one on fire) three for **fireflies** (your first, your first full jar, and 10 jars for the **Mason Jar** paint) five for **kites** (your first stray caught, 6 kites for the **Kite String Sky** paint, every kite, your first loop-the-loop, and 50 tricks) and four for **seashells** (your first, 8 kinds for the **Seashell Pink** paint, every kind, and a junonia). Some give bonus feet. See the Garage's **Awards** tab, where the ones still to earn come first, the nearest to done at the top, each with how far along you are. At the top of the tab is your **Passport**: an open passport book with a rubber stamp for each of the 46 states and provinces, inked (each in its own shape, colour and tilt) with the day you first passed a stop there; the ones still to visit are faint rings, and hovering over one says which trips go there. A page with every stamp on it gets a gold PAGE DONE seal and the **Full Page** award (the **Entry Stamp** decal); fill the whole book for a red ribbon down the middle with a WELL TRAVELLED medal and the **Well Travelled** award, a **Passport** of your own to carry. **Save as picture** above it saves the open passport as a PNG in your Pictures folder (under *Desktop Buddy*). Each award has its own sticker, and the **Sticker book** at the top of the tab fills in as you earn them: blue key caps for typing, numbered road shields for each trip, map pins for states, little houses for towns, and so on, with dots for how far up each ladder you are. Click a sticker to jump to its award.
- **Fishing:** right-click your buddy and pick **Go fishing** to cast a line into the water by the road: a farm pond on the plains, Lake Superior, the Gulf, the reef off Maui, a glacier lake up north. A little pool opens up by the road (on a boat, it's over the side), the bobber floats, and fish nibble at it now and then. When it goes right under, click your buddy (or the bobber) quickly to hook the fish; click too soon and you put it off, and miss three bites and they stop biting for now. There are 36 kinds of fish, each in the places it really lives (bluegill and catfish in the farm ponds, golden trout only in the high Sierra, bonefish only on the Keys flats, mahi-mahi off Hawaii), some common and some rare, in all sizes. The first of each kind is worth 500 ft. Your buddy holds up what they caught, then lets it go. The **Fish log** on the Collection tab is a board with every kind mounted on it: the ones you've caught in their colours with the biggest you've had, the rest as shapes (rare ones starred), and hovering over one says where to find it. There's nothing to fish in the dry deserts. Typing more than a few keys reels the line back in. The fish are drawn in code in `scripts/fishing.gd`.
- **The night sky:** on clear nights the moon rises over the road in its real phase, the same in the garage's window. Now and then a **shooting star** crosses the sky over your buddy (more often while they're camping): click it to make a wish, and your next 250 keys go twice as far. On the nights of the big **meteor showers** (the Quadrantids, Lyrids, Eta Aquariids, Perseids, Orionids, Leonids and Geminids, on their real dates) there are many more, and your buddy tells you when one's on. The **Night sky** page on the Collection tab is a star chart of what you've seen: each shower you've wished on during, each month's full moon by its old name (the Wolf Moon, the Strawberry Moon, the Hunter's Moon...), and the northern lights, which you can catch up the Alaska Highway and the Icefields Parkway. It also says when the next shower and full moon are. See `scripts/night_sky.gd`.
- **Typing speed:** keep up 3+ keys a second for a few seconds to start **cruising**, or 6+ for **full throttle**. The buddy speeds up and its vehicle shoots boost flames (these don't add distance).

The **Stats** tab shows keys today, best day, streak, miles driven and a 14-day chart.

Saves from before the road trip start you as far along the road as you've typed in total, with everything you'd bought.

## Little touches

- The buddy **falls asleep** after 5 minutes without typing or clicks (flying vehicles land first) and drops to 10 FPS to save CPU. After dark it **camps** instead (unless it's afloat or up on a window): it pitches a little orange tent behind its ride, past the companion, lights a campfire in front, with sparks drifting up and the firelight flickering on the ground, switches off its lights and dozes standing by the fire. After a minute and a half it turns in and zips the tent shut, and the z's come from the tent. Typing or a click packs up camp and sets off again. Typing or clicking wakes it up.
- It says hello, chats about the road ahead, and cheers when you reach a town or unlock something. Pet it and it gets hearts.
- It remembers where it was on screen and comes back there next time.
- **Photos:** right-click the buddy and pick **Take a photo** (or press **Take a photo** on the Collection tab's **Photos** page) to snap it on the road where it is now, with the roadside behind it and the sky of the hour, framed like an instant photo with the nearest town, the trip and the date written underneath. The camera flashes and the photo is saved as a PNG in your Pictures folder, under *Desktop Buddy/Photos*. The **Photos** page is a scrapbook: an open album with a title page, then your photos taped in with washi tape, oldest first, each trip starting a new page under its name, with the place and date written under each one. Click under a photo to write a caption for it (up to 60 letters; Enter keeps it, Esc doesn't). The souvenirs you picked up on each trip are stuck in as white-edged stickers in the bottom corners of that trip's pages, two to a page (hover for which), and **Save these pages** saves the two pages open as a picture in your Pictures folder. It opens at the newest page; turn the pages with the arrows in the bottom corners, and click a photo to open it. See `scripts/scrapbook.gd`.
- It breathes, blinks, squashes when it lands and stretches when it jumps, and casts a soft shadow on the taskbar. Fire, sparkles and lights glow.
- Retro sound effects are generated in code (no audio files). While you type, the vehicle you're riding hums quietly: a car's putter, a boat's put-put, a plane's buzz, a saucer's warble, a bike's ticking freewheel, a skateboard's rumble, a surfboard's rush of water, a steamer's chuff, a snowmobile's buzz; it goes up a little at full throttle and fades when you stop. Opening the big map rustles like paper, and zooming blips. Mute everything from the menu, or just the engines with **Engine sounds**.
- The road follows your **clock**: pink at dawn, golden in the evening and blue at night, when barn lofts light up, lighthouses sweep their beams and fireflies blink over the fields. Mornings on the coast, in the redwoods and on the Blue Ridge are foggy. The trees follow the **seasons** too: blossom in April and May (with pink petals drifting across the road wherever the trees change), county fairs with a Ferris wheel (its bulbs chase round after dark) and ice-cream stands by the road in farm country from June to August, red, orange and gold leaves from September to November (New England's maples blaze: in the fall, leaves drift down across the road there, thickest at the October peak, when more of the trees are maples, cider stands open by the road, red covered bridges cross the creeks, and the roadside adventures include leaf peepers, cider donuts and apple picking), and bare branches from December to March (preview with `DESKTOP_BUDDY_MONTH`, for example `10`). On **holidays** the roadside joins in: snowmen (except where it's too warm for one: there the palm trees get lights wound round their trunks instead), and twinkling string lights on the firs, fences, walls and cabins from December 15 to New Year's Day; jack-o'-lanterns that glow after dark in the last two weeks of October; flags by day and fireworks at night around the Fourth of July; red heart signs from February 10 to Valentine's Day; little pots of gold at the ends of rainbows from March 14 to St. Patrick's Day; corn shocks with pumpkins and gourds all Thanksgiving week (the Monday before the fourth Thursday of November to the Sunday after); and balloons on your buddy's **birthday**, the anniversary of the first day you typed, from the first year on, when your buddy celebrates with fireworks and gives you a present of 2,000 bonus feet (once a year). Your buddy says hello for the day ("Merry Christmas!", "Happy Halloween! Boo!") and chats about it, counts down to midnight on New Year's Eve (an hour to go, half an hour, ten minutes, five, one, and the last ten seconds out loud), and if you're typing in the first hour of New Year's Day, cheers you into the new year with fireworks over the road and over their head, and the Garage shows a holiday banner (preview a day with `DESKTOP_BUDDY_DAY` along with the month). After dark the cars, the Bicycle and the Snowmobile light up the road ahead with their headlights (and the cars glow red behind), the boats show their mast lights and lit portholes, the ferries their cabin windows, the Paddle Steamer's windows glow, the Prop Plane flies with a green wing light and a blinking red beacon, the saucer's rim lights chase round, and the balloon's burner lights it from inside. Lanterns sway under the fruit, peach and cider stands' awnings, the pasty shack's window is lit, and out in the desert a pair of coyote eyes glints out of the brush now and then. (To preview another time, set `DESKTOP_BUDDY_HOUR`, for example to `21.5`.)
- The road is **busy**: cars, pickups, vans, motorbikes, RVs (more of them near the national parks), big rigs (more on the plains) and logging trucks (in the woods) come the other way in the far lane, with their headlights on after dark and spray off their wheels in the rain. Now and then there's a hitchhiker by the road with a cardboard sign and their thumb out, who waves as you go by, or a farm stand selling what grows there: corn on the plains, chile in the desert, peaches in the Hill Country, apples in New England, cherries by Lake Michigan. Turn it all off under **Settings** (*Traffic, hitchhikers and farm stands*). See `scripts/traffic.gd`.
- **Diners:** two stops on every trip have a famous diner, and your buddy stops to eat there as you pass (deep-dish pizza in Chicago, green chile stew in Albuquerque, a Juicy Lucy in Minneapolis, beignets in New Orleans, a lobster roll in Portland, Maine, and 29 more), shows you the dish. Everything you've tried goes on the **Diner menu**, a chalkboard on the Collection tab, with the ones still to try left as silhouettes; hover over a dish to read about it. The dishes are in `scripts/diners.gd`, and their pictures are drawn by `tools/make_food.py`.
- **Year in review:** from December 26 to the first week of January, a gold ribbon on the garage calendar says your year in review is ready; click the calendar to see it (Stats › Year: miles, keys, your fastest minute, best day, souvenirs and photos). Your buddy lets you know once, too.
- The road has **weather**, picked every few hours from where you are and the time of year: rain on the Pacific Northwest coast, in the redwoods, New England and the delta (and now and then on the plains), snow from November to March up north and in the mountains, with snow lying on the verge, and heat shimmering over the desert road on summer afternoons, with the odd dust devil. In the Southwest (and over the Colorado mountains), the summer monsoon brings thunderstorms on July to September afternoons: heavy rain, lightning forking down behind the mesas and lighting up the road, and now and then a rumble of thunder. Desert wildflowers bloom by the road from March to May, and on winter mornings fog fills the Grand Canyon below the rim. Snow settles on the tops of trees, fences, barns and signs, and there are no fireflies in the rain or snow. Turn it off under **Settings**. (To preview it, set `DESKTOP_BUDDY_WEATHER` to `rain`, `storm`, `snow`, `heat` or `clear`, and `DESKTOP_BUDDY_MONTH` to a month's number.)
- On Windows it hides from the **taskbar and Alt-Tab** and has a **tray icon** instead.
- **Full-screen programs:** on Windows, while a game, a film or a slideshow runs full screen on the buddy's screen, the buddy gets out of the way: its window hides and its sounds go quiet, and it comes back when you leave full screen (or switch to another window). It keeps counting your keys the whole time, so you still move along the road, but nothing pops up meanwhile (no stop cards, quizzes or typing challenges), and the things that wait for a click (a quiz, I Spy, a care package, a bite on the line, a typing challenge already on) wait until it's back. It only steps aside for a program on its own screen: one full screen on another monitor leaves it be, and so does a maximised window or the Garage. It runs at 10 frames a second while hidden. Turn it off under **Settings** (*Hide and go quiet while a game, film or slideshow is full screen*). It needs the key counter running (see below), and isn't on macOS or Linux yet.
- **More than one screen:** with a second monitor (or more), every 15 to 30 minutes or so, while you're typing, your buddy drives off the right of the screen it's on and on to the next one, and stops about as far across it as it was. From the right-most screen it drives off the edge and comes back on at the left of the left-most one, since the road only goes forward. Where two screens sit edge to edge it drives straight over the join (dropping down or hopping up if their taskbars are at different heights), and on a screen with a different scaling it changes size as it arrives, as when you drag it there. Right-click it and pick **Drive to the next screen** to send it now (that menu item only shows with more than one screen). Picking it up, or a program going full screen, calls the drive off, and in stream mode it stays put on its own. Thrown, or flying the plane, dragon or other flyers, it carries on across the join into a screen beside it instead of bouncing off the edge. Turn the drives off under **Settings** (*With more than one screen, drive over to the next one now and then*).
- **Hide for a while:** for a meeting or a screen share, right-click your buddy and pick **Hide for a while**: for 15 minutes, 30 minutes, an hour, or until you bring it back. Or press **Ctrl+Alt+B** (Control+Option+B on a Mac) from any program to hide it, and again to bring it back. It's out of the way just as it is for a full-screen program: keys still count, nothing pops up, and it's quiet. It comes back when the time's up, when you press the shortcut again, when you click its tray icon, or from the tray icon's right-click menu (**Come back now**). On Windows its window hides; elsewhere, or if the key counter isn't running, it goes see-through and lets every click through instead. The shortcut needs the key counter, which only tells the game that it was pressed (see below); if another program already uses Ctrl+Alt+B, the menu says so. Turn the shortcut off under **Settings** (*Hide or bring back the buddy with Ctrl+Alt+B*). The rules are in `scripts/hiding.gd`.
- **Other windows:** on Windows, drop or throw your buddy onto the top edge of another program's window and they land there and sit on it, instead of falling all the way down to the taskbar. Move the window and they ride along with it; close it, minimise it, cover that bit of its edge with another window, or slide them off the end, and they drop back down to the road. Only the edges you can see count, and only where there's room above for the buddy. Up on a window the road and its scenery (traffic, I Spy, the night sky) wait below on the taskbar, and fishing waits till they're back down. The Garage's own windows aren't stood on. Turn it off under **Settings** (*Land on top of other windows*). It needs the key counter running (see below), and isn't on macOS or Linux yet.
- On a **high-DPI screen** (Windows at 150% or 200%, a Retina Mac, a 4K monitor) the Garage and the big map scale up to match, in steps of 0.5, so text stays readable. If it picks the wrong size, choose one under **Text size** in the Garage's **Settings** tab (or set the `DESKTOP_BUDDY_UI_SCALE` environment variable, for example to `1.5`, before starting it).
- **Buddy size:** under **Sizes and colours** in the Garage's **Settings** tab, pick how big your buddy is on your desktop: **Match the screen** (the size it starts at), **Small**, **Normal**, **Big** or **Huge** (2, 4, 6 or 8 screen pixels to each pixel of the art). **Match the screen** is Normal on an ordinary screen and bigger on a high-resolution one, following the **Text size** setting: Big at 150%, Huge from 200%. The road, the scenery and everything along it come too, and falls, bounces, jumps and hovering stay the same size next to your buddy. The text by your buddy (speech bubbles, the odometer, town signs, typing challenges, quizzes) follows **Text size**, like the Garage's, as far as the buddy has grown, so it always fits; the right-click menu follows **Text size** too. Only even sizes are offered, because the art has two pixels to each pixel of the buddy: at those, every pixel shows the same size, with no blur. It changes straight away, keeping your buddy where it is on the road, and photos are always saved at the Normal size and shape.
  - **Width** and **Height**, under the size, give your buddy a width or a height of its own (Small, Normal, Big or Huge, the same steps as the size) to make it wider, narrower, taller or shorter; **Same as the size** keeps it in proportion. The road and scenery stretch with it, so a wide buddy has a wider window and sees more of the road. Jumps and hovering follow the height. The text by your buddy grows only as far as the smaller of the two, so it still fits.
- The Garage's **Collection** tab keeps its 18 pages in four sections, with a row of section buttons over the pages of the open one: **Road trip** (postcards, road signs, plates, the guestbook and letters), **Nature** (the field guide, fish log, cloud spotting, shell box and night sky), **Keepsakes** (photos, souvenirs, knick-knacks, ticket stubs and kites) and **Shops & games** (the gift shop, diner menu and road bingo).
- The Garage's **Settings** tab has everything in one place, on three pages. The first is in groups: **Sound** (mute, engine sounds and a volume slider, dimmed while muted), **The trip** (pausing it, and a button to your daily goal), **On the road** (roadside adventures, typing challenges, traffic, weather and mishaps), **Little things along the way** (one switch each for the sky: clouds, rainbows and banner planes; kites; seashells; fireflies; the yard sales, car washes and drive-ins, with road dirt; and the road games, I Spy and the state line quiz: turn one off and its bingo squares go too), **Cards, signs and maps** (stop cards, town signs and the terrain map) and **Your buddy** (chatting now and then and pointing things out, which it does at most once every 45 seconds; opening the Garage at start; hiding while another program is full screen and landing on other windows, both on Windows; driving over to your other screens; and Start with Windows, or Start when I log in), with **Put these back as they were** to undo your changes. The second has the size of your buddy and of the text, and the colours, and the third updates and your save (with a button that opens the save folder). A save with a setting of the wrong sort in it, edited by hand, keeps the default for that one.
- **Colours:** under **Sizes and colours**, **High contrast** gives the Garage near-black panels, white text and bright edges, and **Colour-blind friendly** shows "done" (a finished group, a met goal, an earned award) in blue instead of green, so it can't be mixed up with the gold of "chosen" or "on the way". The Garage redraws itself straight away.
- **State line quiz:** when you cross into a new state or province, your buddy welcomes you and asks a quick question about it, with three answers to click right there in the window: its capital, what its licence plates say, or which of three towns is in it (from the stops on the trips). You have 30 seconds. A right answer wins 200 keys' worth of feet, a quarter more for each right in a row before it (up to double); a wrong one ends the streak. See `scripts/state_quiz.gd`.
- **Yard sales:** by day you'll sometimes pass a folding table by the road with a hand-painted sign. Click it to have a rummage: there's always one knick-knack you haven't got yet (a lava lamp, a garden gnome, a jackalope mount, a rubber duck, 24 in all), with a price in Road Cash, and you choose **Buy it** or **No thanks**. Everything you buy goes in the **Knick-knacks** cabinet on the Garage's Collection tab, with where and when you found it; the ones still to find are shadows. Buying one also marks a road bingo square. See `scripts/yard_sale.gd`.
- **Road dirt and car washes:** your ride gets dustier the further you drive (twice as fast in deserts, badlands and dry plains): specks of dust build up over the paint, thickest low down, and when it's filthy someone writes WASH ME (or just WASH, if that's all that fits) in it. Rain rinses some of it off and water rides come clean on their own. By day you'll sometimes pass a car wash by the road: click it to pay 5 Road Cash and go through, suds and spray and all, and come out shining with up to 400 keys of double distance (more the dirtier you were). See `scripts/car_wash.gd`.
- **Drive-in movies:** after dark you'll sometimes pass a drive-in by the road, its marquee flashing in neon. Click it to buy a ticket for 3 Road Cash, and a screen lights up in the sky: a title card, a short animated B-movie (12 of them, from *Gorgonzilla Eats Ohio* to *Beach Party Bigfoot*, some in black and white), and THE END. Your buddy munches popcorn through it and gives it stars and a review after. A film you haven't seen before gives 150 keys' worth of feet and a ticket stub for the **Ticket stubs** corkboard on the Garage's Collection tab. See `scripts/drive_in.gd`.
- **Cloud spotting:** on fair days, soft pixel clouds drift across the sky above the road (tinted pink and gold at dawn and dusk, gone in rain and snow). Now and then one looks like something: a duck, a whale, a teapot, an ice cream cone, a dinosaur, 19 shapes in all, and your buddy may point it out. Click it before it drifts away to spot it: a shape you haven't seen before gives 100 keys' worth of feet and goes in the **Cloud spotting** log on the Garage's Collection tab, with where you first saw it. Spotting one also marks a road bingo square. See `scripts/clouds.gd`.
- **Rainbows:** when a shower clears by day, sometimes a rainbow arcs over the road for the next three quarters of an hour; now and then the sun breaks through near the end of a rainy spell too (a sun shower). About one in four is a **double rainbow**. After rain on a night near the full moon there's sometimes a pale, silvery **moonbow**. Your buddy points it out, and at its foot by the road sits a pot of gold: click it for 15 Road Cash (30 for a double, 25 for a moonbow), once a rainbow. Rainbows come a few days a week in rainy country and hardly ever in the desert, and not at all with the weather turned off. See `scripts/rainbows.gd`.
- **Roasting marshmallows:** while your buddy's sitting up by the campfire, click the fire. They hold a marshmallow over the flames on a stick, and it toasts as you watch: white, warm, golden, brown, and then it catches fire and goes black. Click the fire again to pull it out. Golden makes a s'more (held up proudly), worth 120 keys' worth of feet and part of a streak; too soon is still cold in the middle, too late is crunchy charcoal. Each marshmallow toasts at a slightly different speed, so you have to watch it, and roasting keeps your buddy up by the fire a while longer. See `scripts/marshmallows.gd`.
- **Firefly jar:** on clear summer nights (May to September) fireflies blink over the fields on the plains, in the woods, down the Blue Ridge and the Natchez Trace and in the Everglades. Click a lit one to catch it: it goes in a glass jar your buddy holds up (or holds by the campfire), which glows brighter with each. Catch ten and your buddy lets them all go in a swirl of lights, for 200 keys' worth of feet. Come morning, any still in the jar are let go home. See `scripts/firefly_jar.gd`.
- **Kites:** on breezy days (by day in fair weather, in spells a few hours long; most often out on the plains and prairie, the coasts and the dunes) your buddy lets a kite out on a string behind the ride, its tail of bows flapping in the wind. Click it to loop the loop. Every ten minutes or so someone else's kite comes loose and blows by on a broken string: click it to catch it, and if it's one you haven't got it's yours (150 keys' worth of feet; 40 for one you have). There are 12, from the Classic Diamond you start with to a box kite, a koi windsock, a monarch butterfly, an octopus and a long-tailed dragon. The **Kites** page on the Collection tab hangs them all on a shed wall: click one to fly it. A loop-the-loop marks a road bingo square. See `scripts/kites.gd`.
- **Beachcombing:** on the coasts and the Great Lakes' shores, shells wash up along the road by day. Click one to pick it up: a kind you haven't found gives 100 keys' worth of feet and goes in the **Shell box** on the Collection tab (with where you found it and how many); hover over one there for a word about it. Each coast has its own: sand dollars and abalone on the Pacific, mussels, moon snails and sea glass in New England, queen conch in the Keys, cowries and puka shells in Hawaii, lettered olives in the Carolinas, Petoskey stones on Lake Michigan, and, very rarely on the Gulf, a junonia (on Sanibel they put your picture in the paper for one). 18 in all. Picking one up marks a road bingo square. See `scripts/seashells.gd`.
- **I Spy:** every so often your buddy starts a game: "I spy with my little eye... something beginning with W!" or "...something red!" A tag in the corner keeps the clue, with a bar for the time left (45 seconds). Click anything on the road that fits: any prop going by, an animal, a car (a windmill, a red barn, a red car, a white-tailed deer all count, as in the real game). A wrong guess gets "Nope, that's a fence!" and another go; a right one wins 250 keys' worth of feet. Stop typing to keep things in view while you look. See `scripts/i_spy.gd`.
- **Banner planes:** every ten to twenty minutes on the road, by day, a little red prop plane crosses the top of the window towing a banner. Mostly it's about your trip: GO SAM GO! (with the names you've given), how many miles to the next stop, how many keys to today's goal, BINGO: ONE TO GO!, a welcome for whoever's riding with you, a holiday greeting; otherwise one of the old roadside ads (PIE - 5 MILES, MOTEL: VACANCY!). Sometimes the plane drops a **care package** on a parachute: click it before it's gone and it holds a shortcut (300 keys' worth of feet), 10 Road Cash, or a tailwind (the next 300 keys go twice as far). See `scripts/banner_planes.gd`.
- **Hitchhikers:** now and then someone stands by the road with their thumb out: a backpacker, a retired trucker, Grandma Bea with a tin of cookies, and people who belong to the place (a cowboy whose horse ran off out west, a surfer by the sea, a lumberjack up north, a mariachi on her way to a wedding, a bush pilot in the Yukon), 15 in all. Click one to give them a lift. They ride on the back of whatever you're driving to the next stop, chatting now and then on the way, and when you get there they thank you with bonus feet (400 keys' worth) and sign your **Guestbook** on the Collection tab. Nobody hitches after dark, except one very small green visitor out in the desert. See `scripts/hitchhikers.gd`.
- **Road bingo:** every day there's a new 5-by-5 bingo card (right-click your buddy and pick **Road bingo**, or see **Road bingo** on the Collection tab), made for the road ahead that day: the things that grow by it (a windmill, a red barn, a saguaro, a lighthouse), the animals that live there, cars going by (a pickup, a big rig, a purple car) and plates from the states along the way, and things to do (reach a stop, pass a town, hit today's goal, pet your buddy, type 5,000 keys). Squares mark themselves as they go by, and your buddy calls them out. Five in a row, across, down or corner to corner, is a **BINGO**, worth 600 keys' worth of feet; mark the whole card for a **blackout**, worth 6,000 more. Cars and plates are only on the card with Traffic on, and mishaps only when they're on. See `scripts/bingo.gd`.
- **Wildlife field guide:** now and then an animal turns up by the road, different ones in different places: jackrabbits and prairie dogs on the plains, roadrunners in the desert, alligators and roseate spoonbills in the Everglades, moose and caribou up north, sea lions on the Pacific coast, nēnē on Maui, and 30 in all. Raccoons and owls only come out after dark (with eyes that shine). One you haven't seen yet has a twinkle over it: click it before it's gone by and it goes in the **Field guide** on the Collection tab, with bonus feet (more for the rare ones). Two legends of the road are out there too, and hardly anybody sees them: a jackalope on the high plains, and Bigfoot in the northwest woods. See `scripts/wildlife.gd`.
- **Letters from your buddy:** when you've been away a while (3 hours or more since your last key), your buddy writes you a letter about what they got up to while you were gone, at the stop they're at: the weather there, the river or lake or the sight nearby, what your companion did, the stop ahead, a holiday greeting, and often a P.S. Each is put together to suit the day, so no two read quite the same. The first time you type when you're back, your buddy tells you there's mail, and the **mailbox** on the garage floor (left of the parking spot) has its red flag up and a letter sticking out. Click it (or open **Letters** on the Collection tab) to read it; the last 60 are kept there, newest first. One a day at most. See `scripts/letters.gd`.
- **Breaks and focus:** your buddy keeps an eye on how long you've been typing without a rest. After an hour of it (choose 30 minutes to 2 hours, or never, under **Breaks and focus** in Settings) it suggests a stretch, a glass of water or resting your eyes, and asks again every 15 minutes if you keep going. Five minutes away from the keyboard counts as a break (about when your buddy nods off), and when you come back from one it asked for, it welcomes you back. Right-click your buddy and pick **Start a 25-minute focus session** for some quiet: a countdown shows in the corner of its window, it stops chatting, and no typing challenges start. When it's done your buddy cheers and gives you a short break (5 minutes after 25, a fifth of the session), with its own countdown, then tells you when it's over. Pick 15, 25, 45 or 50 minutes under Settings; the menu stops a session or skips its break early. Finished sessions are counted on the Stats page. See `scripts/breaks.gd`.
- **Your town's weather:** type your town under **Your town's weather** in Settings (add its state or country to pick one of several: *Springfield, Illinois*) and the Garage windows show its real weather instead of the road's: clear skies, clouds drifting past, fog, rain, thunderstorms, snow or a heat shimmer, with the town's name and temperature (in °F if your computer is set to the US) along the bottom of the left window. It's off until you type a town; then the town's name (when you look it up) and its position go to [Open-Meteo](https://open-meteo.com), a free weather service with no account, and only while the Garage is open, at most every half hour. **Turn off** forgets the town. Offline for more than three hours, the windows go back to the road's weather. See `scripts/town_weather.gd`.
- **Mishaps:** a couple of times a day at most, something goes wrong with the ride, to suit it: a flat tire or an empty tank in the car, the chain off the bike, an untied shoelace or a pebble in your shoe on foot, a horse that throws a shoe, weeds round the propeller or a leak on the water, cows on the tracks for the train, or a bird that lands on the plane and won't budge. Your buddy stops by the road with a spare tire, a gas can or whatever it needs, and a bar shows the repair: keep typing to fix it (150 keys), or click your buddy to help. Nothing is lost: the miles those keys would have gone come back once it's fixed, with 300 bonus feet. A half-fixed mishap is still there next time. Turn them off with **Mishaps** in Settings. See `scripts/mishaps.gd`.
- **Licence plates:** now and then a car coming the other way has a plate you can make out. If it's one you haven't got, it glints: click the car before it's gone to spot it (your buddy tells you whose it is, and a new plate gives 200 bonus feet). Most are from the state you're driving through or others along the trip, and now and then one from far away; Alaska and Hawaii plates are rare a long way from home. The **Plates** page on the Collection tab is a pegboard with a spot for all 56 (the 50 states, DC, British Columbia, Alberta and the Yukon, and Bavaria and Baden-Württemberg), each in its place's colours with its nickname. The plates are drawn simply, not copies of the real designs. It needs **Traffic** on in Settings. See `scripts/plates.gd`.
- **Gift shops:** every mile your buddy drives earns $1 of **Road Cash** (spending it never takes away miles; an old save starts with up to $150 from the miles it had already driven). Each trip has its own gift shop, open on the trip you're driving and any trip you've driven before: the **Gift shop** page on the Collection tab (or the **Gift shop** button under the garage). Each sells a felt **pennant** in the trip's colour with its road number ($25), which hangs from the garage's beam with the others (they come down for the Fourth of July, when the bunting goes up; hover over one to see which trip it's from, click it for the shop), and a **paint job with a special finish** you can't get anywhere else ($120): colours that slowly shift (Neon Motel, pink to teal like a buzzing VACANCY sign), pearl that shimmers (Abalone), metal flake that glints now and then (Riverboat Brass), and paint that glows after dark (Firefly). They're under **Gift shops** on the Paint page. See `scripts/gift_shop.gd`.
- **Names:** on the mirror page (**Look**), give your buddy a name and tell them what to call you. They say hello by name ("Good morning, Sam!"), chat about it now and then, sign their postcards with it ("Dear Sam ... Love, Biscuit"), and the tray icon goes by it. Each companion can have a name too, on the **Companions** page of **Outfits**: it's on the photos it poses in and on a little sign by its bed in the garage, and your buddy calls it by name when you become better friends. Leave a name empty to go back to plain "your buddy".
- **Friend visits:** swap visit codes with a friend, and their buddy comes to see you on your road. On the **Friends** page of **Collection**, click **Copy code** (or **Save as file…**) and send it however you like; paste a friend's code into the box there (or click **Open a file…**). Their buddy drives up beside you in the far lane, on their own ride, in their own outfit and paint, with their companion trotting behind, rides along for a couple of minutes while your buddy says hello, where they are on their trip and how far they've come, then pulls ahead and away. Click them and they wave. After that, a friend comes by on their own every hour or two (the one who's been least lately), or click **Come visit** to have one come now. A code only carries your buddy's look, ride and outfit, names, companion and where you are on the trip: nothing you've typed, and nothing that can change the other game. There's no server: it's just text, so it works by message, email or a file. Codes from others are checked before anything in them is used (a damaged code says so, unknown items become the plain ones). Boats and trains come on foot when you're on the road, and a visit waits while you're up in the air or out on the water. Turn visits off in Settings, under **Your buddy**.
- **Tour:** the first time you open the Garage, it shows you round the garage itself: each step dims the room, puts a gold ring round one thing in it (the map, your ride, the mirror, the coat hooks, the paint cans, the shelves, the trophy board, the calendar, the toolbox) and pins a paper note beside it saying what it's for. **Show me around** in Settings plays it again.
- **Keyboard:** in the Garage, **Esc** goes back to the garage from a page, **Ctrl+]** and **Ctrl+[** change page within a page's row of pages, **Ctrl+F** jumps to the search box, **Tab** moves between buttons and pictures (a gold ring shows where you are, and an outfit is tried on as you land on it), **Enter** or **Space** picks, and **Esc** in the garage room closes the Garage. In the garage room, the **arrow keys** move between the things in it (a bar along the bottom says what you're on) and **Enter** picks one.

## How typing is counted

Godot only sees keys typed while its own window is focused, so `tools/key_counter.py` listens system-wide and sends the game **only the number** of key presses, over a localhost-only connection. Which keys you pressed is never recorded. (On Windows the only other things it sends are a yes or no on whether a full-screen program is in front, and where other windows' top edges are: see below. Everywhere, it also says when you press the hide shortcut, Ctrl+Alt+B: just "it was pressed".) On Windows it uses Raw Input, which hands it a copy of each key press after the key has reached the program you're typing in, so it can't slow your typing down (a keyboard hook would make every key wait for it). On macOS and Linux it uses [pynput](https://pypi.org/project/pynput/).

**Mouse use counts a little too**, for days spent drawing or gaming: the counter tells the game only **how many seconds** the mouse moved, scrolled or clicked in, and **how many clicks** (never where the pointer was, what you clicked, or in which program). The game gives a step for every 4 seconds of mouse use and every 4 clicks, up to 2,000 steps a day (less than the starting daily goal, so typing stays the main way to travel). Those steps count like keys. The Garage's Settings (under The trip) shows how many the mouse has added today, and turning it off there makes the counter throw away what it counted. On Windows it hears the mouse through Raw Input, like the keyboard, after the fact (and also notices the pointer moving, for pens and touch screens); elsewhere through pynput.

You can also run the counter yourself (`python tools\key_counter.py`). It keeps counting while the game is closed and hands the total over the next time the game starts.

**Windows notes:**
- Keys typed into windows running as administrator (Task Manager, an admin terminal) aren't counted. Windows doesn't let normal apps see them.
- The key counter is also what hides the buddy from the taskbar, so if it isn't running, the buddy shows in the taskbar.
- It also watches, twice a second, whether the window in front is another program's covering the whole of the buddy's screen, and tells the game only **yes or no** (never which program, or its title). The game then asks it to hide or show the buddy's window, since Godot can't hide its own main window. If the game or the counter stops while the buddy's hidden, the counter shows it again. Programs that take over the screen in exclusive full-screen mode are covered too, since their window fills the screen; a window that only looks full screen but leaves a sliver uncovered isn't.
- While the hide shortcut is on, it asks Windows to tell it when **Ctrl+Alt+B** is pressed (RegisterHotKey), so the shortcut is never picked out of your typing: Windows says "the shortcut", and the counter passes on only that. While it's registered, other programs don't get Ctrl+Alt+B; it's let go when the game closes or the setting's off. (On macOS and Linux, pynput's HotKey spots it inside the counter, which still sends only that it was pressed.)
- While landing on other windows is on, it also looks, ten times a second, at where the top edges of other programs' windows can be seen, and sends the game only their **positions** when they change (never a window's title or which program it is), for the buddy to land on.
- On Windows the game draws with Direct3D 12 (Godot's Mobile renderer) instead of OpenGL, because Godot can only make the window see-through there on every PC: on Windows on Arm laptops (Snapdragon) OpenGL runs through a translation layer that can't, so the buddy sat in a gray box. If Direct3D 12 can't start, it falls back to OpenGL.
- **Start with Windows** adds a `DesktopBuddy` entry under *HKCU\…\CurrentVersion\Run*. On a Mac, **Start when I log in** adds `~/Library/LaunchAgents/io.github.desktopbuddy.plist`; on Linux, `~/.config/autostart/desktop-buddy.desktop`. If you move the game, toggle it off and on again so the entry points to the new location.

**Other OSes:** on macOS, allow the app running Python under *System Settings → Privacy & Security → Input Monitoring*. On Linux, it works on X11 but not Wayland. The tray icon is Windows and macOS only.

## Project layout

| Path | What it is |
| --- | --- |
| `scripts/buddy.gd` | The buddy window: dragging, sleep, speech bubbles, particles, menu, tray |
| `scripts/parts/` | The little things the buddy does on the road, each in its own file (a `BuddyPart`: it updates, says what can be clicked, and draws itself): rainbows, clouds, kites, seashells and the firefly jar. New ones go here, not in `buddy.gd` |
| `scripts/vehicles/` | One script per vehicle. `vehicle.gd` is the base class with ground movement |
| `scripts/catalog.gd` | **All unlockables and achievements.** Add new items here |
| `scripts/route.gd` | **The road trip:** every stop, its miles, map position and rewards |
| `scripts/roadside.gd` | The roadside adventures that pop up while you type |
| `scripts/scenery.gd` | The road and roadside props behind the buddy |
| `scripts/traffic.gd` | Traffic coming the other way, hitchhikers, farm stands and road works on the road behind the buddy |
| `scripts/challenges.gd` | The typing challenges on the road |
| `scripts/diners.gd` | The diner at two stops on each trip, and their dishes |
| `scripts/fishing.gd` | Fishing: the fish, where they live, how they're drawn, and one go at casting and hooking |
| `scripts/fish_log.gd` | The Fish log board on the Collection tab |
| `scripts/night_sky.gd` | The moon's phase, meteor showers, shooting stars and wishes |
| `scripts/sky_log.gd` | The Night sky star chart on the Collection tab |
| `scripts/state_quiz.gd` | The state line quiz: capitals, plates and towns, and making each question |
| `scripts/yard_sale.gd` | Yard sales by the road and the knick-knacks you can buy at them |
| `scripts/knick_knacks.gd` | The Knick-knacks cabinet on the Collection tab |
| `scripts/car_wash.gd` | Road dirt on your ride, WASH ME, and car washes by the road |
| `scripts/drive_in.gd` | Drive-ins by the road at night, and the films and their scenes |
| `scripts/ticket_stubs.gd` | The Ticket stubs corkboard on the Collection tab |
| `scripts/clouds.gd` | Clouds in the sky, the shapes in them, and drawing them |
| `scripts/cloud_log.gd` | The Cloud spotting log on the Collection tab |
| `scripts/rainbows.gd` | Rainbows, double rainbows and moonbows after the rain, and the pot of gold |
| `scripts/marshmallows.gd` | Roasting marshmallows at camp: toasting, stages, the stick and the s'more |
| `scripts/firefly_jar.gd` | Catching fireflies on summer nights, and the jar |
| `scripts/kites.gd` | Kites: when it's breezy, the 12 kites and drawing them |
| `scripts/kite_shed.gd` | The Kites page on the Collection tab |
| `scripts/seashells.gd` | Beachcombing: the shells, where each washes up, and their pictures |
| `scripts/shell_box.gd` | The Shell box page on the Collection tab |
| `scripts/i_spy.gd` | I Spy: what everything by the road is called and its colour, and the clues |
| `scripts/banner_planes.gd` | Banner planes: what the banners say, what's in the care packages, and drawing them |
| `scripts/hitchhikers.gd` | Hitchhikers: who hitches where, what they say, and drawing them |
| `scripts/guestbook.gd` | The Guestbook on the Collection tab |
| `scripts/bingo.gd` | Road bingo: making each day's card for the road ahead, what the squares say, and the lines |
| `scripts/bingo_card.gd` | Today's bingo card on the Collection tab |
| `scripts/wildlife.gd` | The animals by the road: who lives where, how often they turn up, and their pixel pictures |
| `scripts/field_guide.gd` | The field guide on the Collection tab |
| `scripts/monitors.gd`, `scripts/parts/monitor_part.gd` | More than one screen: which screens are side by side, and the buddy's drives from one to the next |
| `scripts/ledges.gd` | Other windows' top edges as places for the buddy to land, sit and ride along |
| `scripts/letters.gd` | Letters from your buddy: when they write, and putting each one together |
| `scripts/mishaps.gd` | Mishaps on the road: what can go wrong with each ride, and fixing it |
| `scripts/plates.gd` | The licence plate game: the plates, which turn up where, and drawing them |
| `scripts/plate_board.gd` | The plate board on the Collection tab |
| `scripts/gift_shop.gd` | The trips' gift shops: what they sell, and drawing the pennants |
| `scripts/shop_swatch.gd` | A pennant or moving paint chip on the Gift shop page |
| `scripts/trip_map.gd` | The route map in the Garage's Trip tab |
| `scripts/map_geo.gd` | What goes on the map besides its shapes: names, mountains, sights, cities |
| `scripts/map_shapes.gd` | Loads the map's state outlines, coast, lakes and rivers from `data/map_shapes.json` (made by `tools/make_map_geo.py`, with each outline packed as base64 floats, which loads much faster than a script full of numbers) |
| `scripts/game_state.gd` | Trip progress, stats, combos, achievements, save/load (autoload) |
| `scripts/unfolding.gd` | When each thing along the road first comes along, by the keys typed (the road wakes up slowly) |
| `scripts/garage_room.gd` | The garage room, the Garage's first page: the wall map, the parking spot and ride picker, the souvenir shelves and the things to click |
| `scripts/us_map.gd` | The country maps' shapes, with Alaska and the Yukon in a box at the bottom corner and Hawaii in another beside it (the wall map, the trip cards and the travel map) |
| `scripts/garage.gd` | The Garage window. It's loaded the first time you open it, not at start-up, and freed again a few minutes after you close it, so the buddy stays small in memory while you work |
| `scripts/fmt.gd` | Number formatting (feet with commas, miles) shared by the buddy and the Garage |
| `scripts/look.gd` | Character options (skin, hair, face) and drawing the buddy in layers |
| `scripts/ui_theme.gd` | The Garage's look: colours, buttons, tabs and font |
| `scripts/paint.gdshader` | Recolours vehicle paint while keeping its shading |
| `scripts/sfx.gd` | Synthesized sound effects (autoload) |
| `scripts/key_counter.gd` | Talks to the keystroke counter (autoload) |
| `scripts/autostart.gd` | "Start with Windows" (or when you log in, on a Mac or Linux) |
| `scripts/friends.gd` | Friend visits: reading and making visit codes, and drawing a friend's buddy (the visit itself is `scripts/parts/visitor_part.gd`) |
| `scripts/photo.gd` | Frames a photo of the buddy on the road (Take a photo) |
| `tools/key_counter.py` | System-wide keystroke counter; on Windows it also hides the window from the taskbar, says when another program is full screen (hiding and showing the buddy for it), and where other windows' top edges are |
| `tools/make_sprites.py` | Draws the pixel art in `art/` (all but the garage room) |
| `tools/make_garage.py` | Paints the garage room's pixel art in `art/garage/`: every wall, floor, rug, bench and corner look, the wear and grime of a new garage, furniture and plants |
| `tools/make_ui.py` | Paints `art/ui/`, which dresses the Garage's windows as part of the garage: plank buttons, wooden page tags, framed boards, the chalkboard sign, cubbies, sunk-in text boxes, the tape measure, paper tooltips, the canvas banner, toggles, the fader and the brass scroll bar (see `scripts/ui_theme.gd`; the odometer is `scripts/odometer.gd`) |
| `tools/spritekit.py` | The shape-shading toolkit `make_sprites.py` uses |
| `tools/make_postcards.py` | Draws the postcards in `art/postcards/` (`python3 tools/make_postcards.py`) |
| `tools/make_souvenirs.py` | Draws the souvenirs in `art/souvenirs/` |
| `tools/make_terrain.py` | Makes the Terrain map's pictures in `art/terrain/` and `data/terrain.json` (downloads its data; set `TERRAIN_CACHE` to keep it) |
| `tools/make_map_geo.py` | Builds `data/map_shapes.json` from Natural Earth map data (`python3 tools/make_map_geo.py`), plus hand-drawn Florida Keys, which are too small for the data |
| `tools/road_routes/` | Routes every trip along the real roads (historic Route 66, the Great River Road, I-90, Skyline Drive, the Blue Ridge and Natchez Trace parkways, the coast highways, the Overseas Highway, canyon country's byways) using Overture Maps road data, and writes the road's points and the numbered roads each leg takes into `scripts/route.gd` (steps in `fetch.py`); `fetch_towns.py` writes the small towns along the roads to `data/route_towns.json` (read only when the big map is zoomed in), and where each trip passes them to `data/route_town_marks.json` (read at start-up for the towns achievements) |
| `tests/run_tests.gd` | Tests for the trip maths, saves, backups and rewards |
| `tests/test_key_counter.py` | Tests for the key counter's full-screen watching, window edges and hide shortcut (Python) |
| `fonts/` | [Atkinson Hyperlegible](https://www.brailleinstitute.org/freefont/) by the Braille Institute, chosen so letters and numbers are easy to tell apart, under the SIL Open Font License (`fonts/OFL.txt`) |

Progress is saved to Godot's user data folder as `save.json` (on Windows: `%APPDATA%\Godot\app_userdata\Desktop Buddy`). Each save is written to `save.json.tmp` and read back first, and the previous good save is kept as `save.json.bak`, so a crash or power cut mid-save can't lose your trip. To move to another computer, press **Export save…** in the Garage's settings (under *Save*): it makes one `.zip` with your save and your scrapbook's photos. On the other computer, **Import save…** shows what's in it (trip, miles, keys, photos) before anything changes, keeps the save that was there as `save.json.before-import`, puts the photos in that computer's Pictures folder (never over a different photo with the same name), and restarts to load it. Older `.json` exports still import, without photos. If `save.json` is ever damaged, it's set aside as `save.json.damaged-<time>` and the backup is loaded instead (the buddy tells you). When run from the editor, the Garage has a **+10 miles (debug)** button.

## Art

All of the art is drawn by `tools/make_sprites.py` out of shapes (ellipses, rounded boxes, polygons). Each part is shaded as if lit from the top left and outlined in a darker shade of its own colour, using a cosy palette in `tools/spritekit.py`. To change the art, edit the script and run it (it needs `pip install numpy pillow`):

```bash
python3 tools/make_sprites.py
python3 tools/make_garage.py   # the garage room
python3 tools/make_ui.py       # the Garage's buttons and panels
```

Images are drawn at **2x detail**: one pixel in `art/` is 2 screen pixels, and the game draws them at half size (`Buddy.ART_RES`). The buddy is 32×44 pixels.

**Paint:** vehicle parts that take the paint job are in separate `_paint.png` images, drawn in five greys (`spritekit.PAINT_GREYS`). `scripts/paint.gdshader` turns those greys into a shaded ramp of the paint colour, with cool shadows and warm highlights.

**Characters:** the buddy's body (`art/pilot_*.png`) has a bald head with its skin in paint greys, tinted with the chosen skin tone. Hairstyles (`art/look/hair_*.png`, plus `_back` for hair behind the body and `_hat` for what shows under a hat) and beards are in greys too, tinted with the hair colour. Eyes, brows, mouths, glasses and blush are separate overlays in `art/look/`. Clothes marked `tint` in `Catalog.SUITS` are drawn in greys and tinted with the clothes colour; the hands (`art/look/hands.png`) are drawn over clothes in the skin tone. Every suit starts from `suit()` in `make_sprites.py`: cloth lit from the left like a tube, with shadows under the chin, beside the arm, at the elbow and the hem (`darken()` shades whatever is drawn one step down its own ramp). Coats pass a lower `hem` so they hang over the legs, and helpers draw the details: `collar_points`, `placket`, `zipper`, `pocket`, `cuff`, `waistband` (ribbed or not), `flared_skirt` and `flower`. Hats marked `perch` (crowns) sit on the full hairstyle, raised by `Look.HAT_LIFT` for big hair (list them in `PERCHED` in `make_sprites.py` too); other hats use each style's `_hat` image, which is exactly the skull grown by two pixels (`HEAD_FIT`). So that no ring of hair pokes out round a hat, hats are built on a crown fitted to it (`fitted(band)`, or `fit()` to put one under a brimmed hat), and every hat casts a soft shadow onto the head below it (`hat_shadow`). The hands are drawn after a held extra, so items held at the side (`EXTRAS`) leave the front hand at x 20 to 25, y 34 to 38 for the fingers. Things that hang from the hand (the lantern, the canteen) put their handle or strap under the fingers and hang just right of them, so they show past the hand. Seated in a ride whose side would hide the hands, the buddy holds things in the front hand up over it (extras marked `hold = "up"` in `Catalog.EXTRAS`, raised to the ride's `hold_up`, with the raised hand from `art/look/hand_up.png`), and puts away ones that hang from it (`hold = "stow"`). The default jumpsuit is part of the body (`pilot_body`) and is shaded the same way as the suits. To add a hairstyle or face part, draw it in `make_sprites.py` and list it in `Look.PARTS`.

**Hand-drawn art:** you can draw over any PNG in `art/` (e.g. in Aseprite), keeping its canvas size and position, and stop running the generator, or delete just that item's function from it. Keep paint layers to the five paint greys.

## Languages

Pick a language in the Garage's toolbox, under **Settings → Sizes and colours → Language** (or **Match my computer**). Spanish, French and German cover the Garage, the menus and what your buddy says so far; anything not translated yet stays in English.

The game's text is written in English in the scripts, and Godot translates it as it's shown, from `translations/<language>.po` (gettext files, with the English as `msgid`). Text the game puts together from a pattern, such as `Now %s keys a day.`, is translated from the pattern, so new text needs no code change, just an entry in the `.po` file (a translation can reorder the gaps with `%1$s`, `%2$d`). Text the game draws itself goes through `tr()`. `scripts/lang.gd` does the looking up.

```
python tools/translations.py pot          # every piece of text, in translations/messages.pot
python tools/translations.py check es     # how much is in Spanish, file by file (--missing lists it)
python tools/translations.py lint         # translations whose %s and %d don't match the English
```

## Adding content

- **Hat, suit or extra:** add a function that draws it to `HATS`, `SUITS` or `EXTRAS` in `tools/make_sprites.py` (or draw a 32×44 PNG lined up with `art/pilot_idle.png`, with only the new pixels), and add an entry to `HATS`, `SUITS` or `EXTRAS` in `scripts/catalog.gd`.
- **Make it unlockable:** add its id to a stop's `rewards` in `scripts/route.gd`, or make it an achievement's `item`. Items with `free = true` are owned from the start.
- **Paint:** add a colour to `PAINTS`.
- **Vehicle:** add art as `art/vehicles/<id>_front0_paint.png` / `_lines.png` (more frames: `front1`, ...; a `back` layer is drawn behind the pilot). Write `scripts/vehicles/<id>.gd` extending `Vehicle` (copy `car.gd` for something that drives, or `dragon.gd` for something that flies), and add it to `VEHICLES`. Vehicles are laid out on a 48×48 grid of art pixels (96×96 image pixels).
- **Achievement:** add an entry to `ACHIEVEMENTS` with a stat, a goal and a reward.

## Tests

`tests/run_tests.gd` checks the trip maths (passing stops, crossing from one trip into the next, choosing the next trip, very long jumps), moving old saves to the new trip format, saving and loading, recovering from a damaged save, rewards, daily goals, roadside adventures, road works, typing challenges, the diners, the weather's rules, the year in review and the buddy size, width and height settings, and that every trip's stops are in order and their rewards exist. They run without opening a window and never touch your own save:

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```

It prints each failure and `N checks, N failed`, and exits with 1 if anything failed. (One test damages a save on purpose, so a `Save file is damaged` error in the output is expected.) They take about ten seconds; set `TEST_TIMES=1` to list the slowest. The Build workflow runs them first and stops if any fail.

`tests/test_key_counter.py` checks the key counter's full-screen watching: when a window counts as full screen, that a quick switch of windows doesn't make the buddy blink, that nothing new is sent to a game that didn't ask for it, that only a yes or no is sent, and that a hidden buddy is shown again if the game goes; and the window edges it reports: which bits a window in front hides, that only positions are sent, and only when they change. They need only Python 3:

```bash
python3 -m unittest discover -s tests -p "test_*.py"
```

The Build workflow runs them on Linux and again on Windows, where they also look at the real windows once.

## Building it yourself

The **Build** workflow (`.github/workflows/windows-build.yml`) does this automatically, for Windows, macOS and Linux. To do it by hand:

1. **Project → Export**, choose the included **Windows Desktop** preset (or **macOS** or **Linux**), and export (Godot offers to download the export templates).
2. Put `key_counter.exe` (built with `pyinstaller --onefile --noconsole tools/key_counter.py`) or `tools\key_counter.py` next to the exported `.exe`.
3. Run the `.exe` and switch on **Start with Windows** from the right-click menu.
