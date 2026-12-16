class_name MapGeo
## What goes on the trip map (scripts/trip_map.gd) besides its shapes, which
## are in map_shapes.gd: where to write names, mountains, hills, desert,
## regions, sights and cities near the trips' roads (Route 66, the Pacific
## Coast Highway, the Great River Road, I-90 and the Blue Ridge and Natchez Trace, the Gulf Coast and canyon
## country). Whatever's in view is drawn.

## Where to write each state's name, [lat, lon] (inside the map's edges).
const STATE_LABELS := {
	CALIFORNIA = [36.0, -117.2], NEVADA = [38.3, -116.8], ARIZONA = [33.7, -111.4], UTAH = [39.5, -111.6],
	COLORADO = [38.9, -105.6], "NEW MEXICO" = [33.8, -104.9], TEXAS = [34.4, -101.6], OKLAHOMA = [35.0, -97.4],
	KANSAS = [38.5, -98.4], NEBRASKA = [41.5, -99.5], IOWA = [41.9, -93.4], MISSOURI = [38.2, -92.6],
	ARKANSAS = [35.5, -91.8], ILLINOIS = [40.1, -89.0], OREGON = [43.9, -120.6], WASHINGTON = [47.4, -120.4],
	IDAHO = [44.2, -114.8], MONTANA = [46.9, -111.5], WYOMING = [43.0, -107.5],
	MINNESOTA = [45.9, -95.6], WISCONSIN = [44.7, -89.9], TENNESSEE = [35.8, -86.8], MISSISSIPPI = [32.6, -89.6],
	LOUISIANA = [31.1, -92.5], KENTUCKY = [37.5, -85.6], ALABAMA = [32.7, -86.8], INDIANA = [40.0, -86.2],
	"SOUTH DAKOTA" = [44.4, -100.3], "NORTH DAKOTA" = [47.4, -100.4], MICHIGAN = [45.6, -85.4],
	OHIO = [40.3, -82.8], GEORGIA = [32.7, -83.4], "WEST VIRGINIA" = [38.7, -80.6],
	"NEW YORK" = [42.9, -75.3], PENNSYLVANIA = [40.9, -77.6], MASSACHUSETTS = [42.5, -72.0], VERMONT = [44.0, -72.7],
	"NEW HAMPSHIRE" = [43.6, -71.6], MAINE = [45.3, -69.3], CONNECTICUT = [41.6, -72.7], VIRGINIA = [37.6, -78.6],
	"NORTH CAROLINA" = [35.55, -79.4], "SOUTH CAROLINA" = [33.9, -80.9], FLORIDA = [30.5, -83.6], MARYLAND = [39.45, -76.9],
	"RHODE ISLAND" = [41.62, -71.52], "NEW JERSEY" = [40.15, -74.55], "New Brunswick" = [46.3, -66.4], "Québec" = [46.6, -71.6],
	"Nova Scotia" = [44.9, -64.9],
	Ontario = [48.5, -86.0], Manitoba = [51.0, -97.5], Saskatchewan = [51.5, -106.0], Alberta = [51.5, -114.5],
	"British Columbia" = [51.3, -121.5],
}

const LAKE_LABEL := [42.75, -87.15]
## Smaller lakes' names: text, [lat, lon].
const LAKE_LABELS := [["Great Salt\nLake", [41.2, -112.5]], ["Lake Mead", [36.3, -114.45]],
	["Lake\nSuperior", [47.6, -87.6]], ["Upper Red\nLake", [48.25, -94.75]], ["Lake Erie", [42.2, -81.2]],
	["Lake\nOntario", [43.65, -77.9]], ["Lake\nHuron", [44.8, -82.2]], ["Lake\nWinnipeg", [52.4, -97.8]],
	["Lake\nOkeechobee", [26.95, -80.83]], ["Lake Powell", [37.25, -110.95]]]

## Rivers' names and where to write them, [lat, lon].
const RIVER_LABELS := [
	["Mississippi R.", [33.9, -90.0]], ["Missouri R.", [39.75, -92.5]], ["Rio Grande", [33.9, -107.55]],
	["Colorado R.", [37.7, -109.7]], ["Arkansas R.", [37.8, -99.0]], ["Canadian R.", [35.75, -99.8]],
	["Pecos R.", [34.2, -104.1]], ["Red R.", [34.2, -97.5]], ["Platte R.", [40.75, -99.2]], ["Gila R.", [33.1, -110.5]],
	["Columbia R.", [45.75, -120.6]], ["Snake R.", [43.0, -114.6]], ["Sacramento R.", [39.4, -122.05]],
	["Klamath R.", [41.55, -123.5]], ["Willamette R.", [44.9, -123.05]], ["Ohio R.", [37.75, -87.6]],
	["Tennessee R.", [35.2, -88.15]], ["Illinois R.", [40.5, -89.75]], ["Wabash R.", [39.2, -87.5]],
	["Hudson R.", [41.9, -73.95]], ["Yellowstone R.", [46.3, -106.4]], ["St. Lawrence R.", [45.2, -74.6]],
	["Cumberland R.", [36.45, -87.5]], ["Shenandoah R.", [38.75, -78.6]], ["James R.", [37.55, -77.9]],
	["Pearl R.", [31.6, -89.95]], ["Tombigbee R.", [33.0, -88.45]], ["Suwannee R.", [29.9, -83.0]],
	["Apalachicola R.", [30.5, -85.1]], ["St. Johns R.", [29.6, -81.65]],
]

## Mountain peaks [lat, lon], and some rolling hills.
const PEAKS := [
	[39.6, -105.8], [39.0, -106.2], [38.4, -105.5], [37.7, -105.5], [37.0, -105.3], [36.4, -105.6],
	[35.8, -105.7], [37.6, -107.4], [38.3, -107.6], [35.35, -111.68], [34.2, -116.9], [34.3, -117.7],
	[37.4, -118.6], [36.6, -118.3], [38.2, -119.4], [40.6, -111.6], [39.6, -111.7], [33.9, -109.6],
	# The Cascades and the Olympics.
	[46.85, -121.76], [46.2, -121.49], [46.19, -122.19], [45.37, -121.7], [44.67, -121.8], [44.1, -121.77],
	[42.9, -122.1], [41.41, -122.19], [40.49, -121.5], [47.8, -123.7], [48.1, -121.1], [39.0, -120.2],
	# The Blue Ridge and the Smokies.
	[38.6, -78.35], [38.1, -78.85], [37.5, -79.6], [36.1, -81.8], [35.76, -82.27], [35.4, -82.8],
	[35.56, -83.5], [35.75, -83.2],
	# The Davis Mountains, the Chisos and the Guadalupes.
	[30.6, -104.1], [30.75, -104.0], [29.25, -103.3], [29.33, -103.42], [31.89, -104.86],
]
const HILLS := [[37.0, -92.6], [36.6, -93.5], [37.4, -91.6], [36.2, -92.2],
	[37.0, -80.6], [36.5, -81.2], [38.4, -79.4], [35.9, -84.9], [35.3, -85.5],
	[30.15, -98.55], [30.45, -99.3], [29.9, -99.4], [30.6, -98.35]]
## Desert shrubs and cacti.
const DESERT := [
	[34.9, -116.1], [35.3, -115.4], [34.6, -115.2], [35.6, -116.6], [34.2, -114.9], [33.8, -113.4],
	[34.5, -113.1], [35.6, -110.4], [35.1, -109.9], [33.8, -111.0],
]

## Landmarks and regions: text, [lat, lon].
const PLACES := [
	["Ozarks", [36.2, -92.9]], ["Rocky Mountains", [38.0, -106.6]], ["Great Plains", [38.0, -100.6]],
	["Sierra Nevada", [37.75, -118.6]], ["Mojave Desert", [35.35, -116.1]], ["Painted Desert", [35.75, -110.2]],
	["Llano Estacado", [34.0, -102.6]], ["Flint Hills", [38.4, -96.5]], ["Ouachita Mts.", [34.65, -94.2]],
	["Death Valley", [36.4, -117.0]], ["Sandhills", [42.0, -101.0]],
	["Cascade Range", [44.6, -121.25]], ["Coast Ranges", [40.3, -123.2]], ["Central Valley", [37.4, -120.6]],
	["Olympic Mts.", [47.75, -123.55]], ["Great Basin", [40.0, -117.2]], ["Snake River Plain", [43.2, -113.3]],
	["Willamette Valley", [44.5, -122.9]],
	["North Woods", [46.6, -91.4]], ["Driftless Area", [43.3, -90.4]], ["Mississippi Delta", [33.6, -90.2]],
	["Atchafalaya Basin", [30.55, -91.75]], ["Iron Range", [47.55, -92.4]],
	["Berkshires", [42.45, -73.2]], ["Adirondacks", [44.1, -74.3]], ["Finger Lakes", [42.6, -76.9]],
	["Black Hills", [43.9, -103.75]], ["Badlands", [43.75, -102.3]], ["Bighorn Mts.", [44.6, -107.4]],
	["Bitterroot Range", [46.4, -114.6]], ["Appalachians", [40.6, -78.6]],
	["Blue Ridge", [37.0, -80.95]], ["Shenandoah Valley", [38.55, -79.05]], ["Great Smoky Mts.", [35.35, -83.05]],
	["Natchez Trace", [33.2, -88.95]], ["Everglades", [25.95, -80.75]], ["Florida Keys", [24.95, -81.1]],
	["Florida Panhandle", [30.75, -85.9]], ["Cape Cod", [41.75, -70.0]], ["Downeast", [44.6, -67.75]],
	["White Mountains", [44.2, -71.35]], ["Penobscot Bay", [44.25, -68.85]],
	["Grand Staircase", [37.35, -111.95]], ["Navajo Nation", [36.4, -109.8]], ["San Rafael Swell", [38.85, -110.75]],
	["Kaibab Plateau", [36.6, -112.25]], ["Front Range", [39.95, -105.45]], ["San Luis Valley", [37.55, -106.0]],
	["Sangre de Cristo Mts.", [37.45, -105.3]], ["Collegiate Peaks", [38.9, -106.42]], ["South Park", [39.1, -105.85]],
	["High Desert", [43.55, -120.75]],
	["Hill Country", [30.05, -98.95]], ["Edwards Plateau", [30.75, -100.9]], ["Trans-Pecos", [30.95, -103.2]],
	["Davis Mts.", [30.72, -104.15]], ["Chisos Mts.", [29.22, -103.2]],
	["Upper Peninsula", [46.2, -87.4]], ["Keweenaw", [47.28, -88.25]], ["Leelanau", [45.08, -85.72]],
	["Porcupine Mts.", [46.68, -89.75]], ["Huron Mts.", [46.82, -87.85]],
	["Platte Valley", [40.85, -99.9]], ["Sandhills", [41.9, -101.0]], ["Wind River Range", [43.0, -109.6]],
	["Great Divide Basin", [42.0, -108.2]], ["Snake River Plain", [43.15, -113.6]], ["Blue Mountains", [45.15, -118.35]],
	["Flint Hills", [38.8, -96.5]],
	["Teton Range", [43.75, -110.95]], ["Absaroka Range", [44.95, -110.0]], ["Paradise Valley", [45.38, -110.72]],
	["Gallatin Valley", [45.75, -111.3]], ["Mission Mts.", [47.45, -113.85]], ["Flathead Lake", [47.9, -114.15]],
	["Outer Banks", [35.55, -75.42]], ["Pamlico Sound", [35.3, -75.95]], ["Grand Strand", [33.75, -78.75]], ["Sea Islands", [31.6, -81.2]],
	["Wet Mountains", [38.1, -105.1]], ["Big Bend", [29.85, -83.75]], ["Cumberland Plateau", [35.6, -85.3]], ["Piedmont", [36.2, -79.8]],
]
## Sights near the road, marked with a star: name, [lat, lon], what it is.
## Car ferries across the water, drawn as dotted lines with a little boat
## when zoomed in far enough to see them: [[lat, lon] from, [lat, lon] to].
const FERRIES := [
	[[47.602, -122.340], [47.623, -122.511]],  # Seattle to Bainbridge Island
	[[47.813, -122.385], [47.796, -122.497]],  # Edmonds to Kingston
	[[47.523, -122.396], [47.511, -122.464]],  # Fauntleroy to Vashon Island
	[[47.306, -122.514], [47.333, -122.507]],  # Point Defiance to Vashon Island
	[[47.948, -122.304], [47.969, -122.399]],  # Mukilteo to Clinton
	[[48.507, -122.677], [48.535, -122.946]],  # Anacortes to the San Juan Islands
	[[41.524, -70.672], [41.455, -70.602]],  # Woods Hole to Martha's Vineyard
	[[41.640, -70.277], [41.284, -70.098]],  # Hyannis to Nantucket
	[[38.968, -74.960], [38.783, -75.122]],  # Cape May to Lewes
	[[44.387, -68.204], [44.237, -68.330]],  # Bar Harbor to the Cranberry Isles
	[[35.217, -75.690], [35.108, -75.979]],  # Hatteras to Ocracoke
]

const LANDMARKS := [
	["Grand Canyon", [36.1, -112.1], "A mile-deep canyon carved by the Colorado River. Route 66 travellers turned north at Williams to see it."],
	["Gateway Arch", [38.62, -90.18], "The 630-foot steel arch on the St. Louis riverfront, the tallest monument in the US."],
	["Cadillac Ranch", [35.19, -101.99], "Ten old Cadillacs buried nose-first in a field west of Amarillo. Visitors bring spray paint."],
	["Blue Whale", [36.32, -95.57], "A smiling concrete whale in a pond at Catoosa, Oklahoma, built in the 1970s as an anniversary gift."],
	["Meteor Crater", [35.03, -111.02], "A crater almost a mile wide, left by a meteorite about 50,000 years ago."],
	["Petrified Forest", [34.91, -109.81], "Logs turned to rainbow-coloured stone, and the only national park that Route 66 runs through."],
	["Hoover Dam", [36.02, -114.74], "The huge 1930s concrete dam on the Colorado River that holds back Lake Mead."],
	["Santa Monica Pier", [34.0, -118.5], "The end of the trail: a sign on the pier marks the end of Route 66."],
	["Monument Valley", [37.0, -110.1], "Red sandstone buttes on the Navajo Nation, seen in countless westerns."],
	["Arches", [38.73, -109.59], "Over 2,000 natural stone arches in the Utah desert."],
	["Zion", [37.3, -113.03], "Towering red and cream cliffs along the Virgin River."],
	["Bryce Canyon", [37.59, -112.19], "Amphitheatres full of hoodoos: tall, thin spires of orange rock."],
	["Mesa Verde", [37.18, -108.49], "Cliff dwellings built by Ancestral Puebloans over 700 years ago."],
	["Pikes Peak", [38.84, -105.04], "A 14,115-foot mountain whose view inspired the song \"America the Beautiful\"."],
	["Great Sand Dunes", [37.73, -105.51], "The tallest sand dunes in North America, below snowy peaks."],
	["Joshua Tree", [33.88, -115.9], "Desert where the Mojave meets the Colorado Desert, dotted with spiky Joshua trees."],
	["Lincoln Home", [39.8, -89.65], "Abraham Lincoln's house in Springfield, where he lived before he became president."],
	["Chain of Rocks Bridge", [38.76, -90.18], "An old Route 66 bridge over the Mississippi with a 22-degree bend in the middle."],
	["Meramec Caverns", [38.2, -91.1], "Limestone caves advertised on barn roofs all along Route 66."],
	["Hot Springs", [34.5, -93.06], "A spa town built around natural hot springs, with a row of old bathhouses."],
	["Taos Pueblo", [36.44, -105.54], "Adobe homes lived in for over 1,000 years, below the Sangre de Cristo Mountains."],
	["Sedona", [34.87, -111.76], "A town ringed by red rock buttes, south of Flagstaff."],
	["Four Corners", [36.999, -109.045], "The one spot where four states meet: Arizona, New Mexico, Colorado and Utah."],
	# Along the Pacific coast.
	["Golden Gate Bridge", [37.82, -122.48], "The orange suspension bridge over the mouth of San Francisco Bay, opened in 1937."],
	["Hearst Castle", [35.69, -121.17], "A hilltop mansion above San Simeon, with an outdoor pool lined in marble."],
	["Bixby Creek Bridge", [36.37, -121.9], "A concrete arch bridge high over a canyon on the Big Sur coast, built in 1932."],
	["Point Reyes", [38.0, -122.98], "A windswept headland with a lighthouse, elk and miles of empty beaches."],
	["Yosemite", [37.75, -119.59], "Granite cliffs and giant waterfalls in the Sierra Nevada, like El Capitan and Half Dome."],
	["Lake Tahoe", [39.1, -120.03], "A deep, clear mountain lake on the California–Nevada line."],
	["Avenue of the Giants", [40.3, -123.9], "A road through groves of coast redwoods, the tallest trees in the world."],
	["Crater Lake", [42.94, -122.1], "The deepest lake in the United States, filling the crater of a collapsed volcano."],
	["Oregon Dunes", [43.7, -124.13], "Some of the biggest coastal sand dunes in North America, up to 500 feet high."],
	["Haystack Rock", [45.88, -123.97], "A 235-foot sea stack off Cannon Beach where tufted puffins nest in summer."],
	["Mount St. Helens", [46.2, -122.19], "A volcano that blew its top in 1980; you can see into the crater."],
	["Mount Rainier", [46.85, -121.76], "A glacier-covered volcano, 14,410 ft high, that looks over Seattle on clear days."],
	["Space Needle", [47.62, -122.35], "A 605-foot tower built for the 1962 World's Fair, with a view of the Sound."],
	["Olympic N.P.", [47.8, -123.6], "Rainforest, glaciers and wild beaches on the Olympic Peninsula."],
	["Columbia Gorge", [45.7, -121.9], "A river canyon through the Cascades, with dozens of waterfalls."],
	["Newberry Crater", [43.7, -121.25], "The caldera of a huge volcano, with two lakes and a flow of shiny black obsidian."],
	["Natural Bridge Caverns", [29.692, -98.343], "Caves under the Hill Country, named for the limestone bridge over their entrance."],
	["Pedernales Falls", [30.308, -98.257], "The Pedernales River tumbling over tilted shelves of limestone."],
	["McDonald Observatory", [30.671, -104.022], "Telescopes on a mountaintop under some of the darkest skies in the country."],
	["Balmorhea Springs", [30.944, -103.788], "A huge spring-fed pool in the desert, cold and clear, with little fish swimming by."],
	["Mackinac Island", [45.85, -84.62], "An island where no cars are allowed: just bikes, horses and carriages, and fudge shops."],
	["Grand Sable Dunes", [46.66, -86.05], "Sand dunes perched on bluffs 300 feet above Lake Superior."],
	["Split Rock Lighthouse", [47.2, -91.37], "A yellow-brick lighthouse on a cliff over Lake Superior's North Shore."],
	["Alcove Spring", [39.75, -96.66], "A spring falling over a ledge of rock, where the wagons waited for the Big Blue to go down."],
	["Courthouse Rock", [41.62, -103.11], "Two great buttes of clay and sandstone, the first big landmark along the Platte."],
	["Register Cliff", [42.24, -104.71], "A cliff of soft sandstone carved all over with pioneers' names and dates."],
	["Devil's Gate", [42.44, -107.21], "A deep, narrow notch the Sweetwater River cut straight through a granite ridge."],
	["Craters of the Moon", [43.42, -113.52], "Lava flows and cinder cones so black and bare the astronauts trained here."],
	["Multnomah Falls", [45.576, -122.115], "A waterfall dropping 620 feet in two steps, with a footbridge across between them."],
	["Yellowstone N.P.", [44.6, -110.5], "The first national park, in 1872: half the world's geysers, and herds of bison and elk."],
	["Grand Teton N.P.", [43.79, -110.68], "Jagged granite peaks rising straight up from the lakes of Jackson Hole."],
	["Glacier N.P.", [48.7, -113.75], "Glacier-carved peaks and lakes on the Continental Divide, crossed by the Going-to-the-Sun Road."],
	["Roosevelt Arch", [45.03, -110.705], "The stone arch at Yellowstone's north gate: For the benefit and enjoyment of the people."],
	["Lewis and Clark Caverns", [45.82, -111.85], "Limestone caves full of stalactites, high above the Jefferson River."],
	["Bison Range", [47.37, -114.26], "Prairie hills set aside in 1908 for some of the last wild bison."],
	["Cape Hatteras N.S.", [35.45, -75.5], "Seventy miles of wild beach and dunes on the Outer Banks, with three lighthouses."],
	["Wright Brothers N.M.", [36.014, -75.668], "The sand hill where the first airplane flew, on December 17, 1903."],
	["Jockey's Ridge", [35.96, -75.63], "The tallest sand dune on the East Coast, where people fly kites and hang gliders."],
	["Fort Sumter", [32.75, -79.87], "The island fort in Charleston harbour where the Civil War began."],
	["Cumberland Island", [30.85, -81.45], "A wild barrier island of live oaks, salt marsh and wild horses."],
	["Castillo de San Marcos", [29.898, -81.311], "A star-shaped fort of coquina stone, built in the 1690s and never taken."],
	["Monterey Bay Aquarium", [36.62, -121.9], "A huge aquarium on Cannery Row, with a kelp forest you can watch through glass."],
	["Effigy Mounds", [43.09, -91.19], "Ancient earth mounds shaped like bears and birds, on the bluffs above the river."],
	["Cahokia Mounds", [38.66, -90.06], "The biggest earthwork in North America, built by a city here a thousand years ago."],
	["Graceland", [35.05, -90.03], "Elvis Presley's home in Memphis, with his cars, his planes and his Jungle Room."],
	["Niagara Falls", [43.08, -79.07], "Three waterfalls on the border with Canada, pouring over a cliff in a cloud of mist."],
	["Devils Tower", [44.59, -104.72], "A huge column of rock rising out of the plains of Wyoming, America's first national monument."],
	["Little Bighorn", [45.57, -107.43], "The battlefield where the Lakota and Cheyenne defeated Custer's cavalry in 1876."],
	["Walden Pond", [42.44, -71.34], "The pond where Henry David Thoreau lived in a little cabin and wrote Walden."],
	["Natural Bridge", [37.63, -79.54], "A 215-foot arch of limestone carved by a creek, with a road running over the top."],
	["Clingmans Dome", [35.56, -83.5], "The highest point in the Smokies, with a spiral ramp up to a tower above the clouds."],
	["Cumberland Gap", [36.6, -83.67], "The pass through the mountains that Daniel Boone and the early settlers took west."],
	["Vicksburg", [32.34, -90.85], "A Civil War battlefield on the bluffs, where a siege won control of the river."],
	["Emerald Mound", [31.64, -91.25], "A huge flat-topped earth mound built about 800 years ago, just off the Trace."],
	["Kennedy Space Center", [28.57, -80.65], "Where rockets launch for space, from the Moon missions to today."],
	["Seven Mile Bridge", [24.7, -81.15], "A bridge almost seven miles long, across open sea between two Keys."],
	["Dry Tortugas", [24.63, -82.87], "A huge brick fort on a tiny island, 70 miles out to sea past Key West."],
	["St. Augustine", [29.9, -81.31], "The oldest city in the US founded by Europeans, with a stone fort from 1695."],
	["Delicate Arch", [38.744, -109.499], "A lone arch of red rock on the edge of a sandstone bowl, the symbol of Utah."],
	["Horseshoe Bend", [36.88, -111.51], "The Colorado River loops right round a tower of rock, 1,000 feet below the rim."],
	["Goblin Valley", [38.57, -110.71], "A valley full of knobbly rock goblins, carved by wind and rain."],
	["Natural Bridges", [37.6, -110.0], "Three huge bridges of stone, cut by streams through a canyon's walls."],
	["Valley of Fire", [36.43, -114.51], "Red sandstone that seems to burn in the sun, with ancient rock art."],
	["Statue of Liberty", [40.69, -74.04], "A copper lady holding up her torch in New York Harbor since 1886."],
	["Washington Crossing", [40.30, -74.87], "Where George Washington crossed the icy Delaware River on Christmas night, 1776."],
	["Mount Washington", [44.27, -71.3], "The highest peak in the Northeast, where some of the world's strongest winds have been measured."],
	["Martha's Vineyard", [41.39, -70.62], "An island off Cape Cod, with gingerbread cottages and lighthouses, reached by ferry."],
	["Pemaquid Point", [43.84, -69.51], "A lighthouse on folded rock ledges, with the surf crashing below."],
	["Walden Pond", [42.44, -71.34], "The pond where Henry David Thoreau built a little cabin and wrote about simple living."],
	["Nantucket", [41.28, -70.1], "A faraway island of grey-shingled houses that was once the whaling capital of the world."],
	["Weeki Wachee Springs", [28.52, -82.57], "A clear blue spring where mermaid shows have run since 1947."],
	["Garden of the Gods", [38.88, -104.88], "Red sandstone fins tilted up on end at the foot of Pikes Peak."],
	["Red Rocks", [39.67, -105.21], "A concert amphitheater set between two huge red sandstone rocks."],
	["Maroon Bells", [39.07, -106.99], "Two striped, pyramid-shaped peaks over a lake: the most photographed mountains in Colorado."],
	["Royal Gorge Bridge", [38.46, -105.33], "A suspension bridge nearly 1,000 feet above the Arkansas River."],
	["Hanging Lake", [39.6, -107.19], "A turquoise lake perched on a cliff ledge, fed by waterfalls."],
]
## Cities off the route, for bearings: name, [lat, lon].
const CITIES := [
	["Kansas City", [39.1, -94.58]], ["Denver", [39.74, -104.99]], ["Las Vegas", [36.17, -115.14]],
	["Memphis", [35.15, -90.05]], ["Wichita", [37.69, -97.34]],
	["Santa Fe", [35.69, -105.94]], ["Salt Lake City", [40.76, -111.89]], ["Little Rock", [34.75, -92.29]],
	["Omaha", [41.26, -95.94]], ["Des Moines", [41.59, -93.62]], ["Phoenix", [33.45, -112.07]],
	["Colorado Springs", [38.83, -104.82]], ["Topeka", [39.05, -95.68]], ["Lincoln", [40.81, -96.7]],
	["Lubbock", [33.58, -101.86]], ["Fort Smith", [35.39, -94.4]], ["Peoria", [40.69, -89.59]],
	["Cheyenne", [41.14, -104.82]], ["Grand Junction", [39.06, -108.55]], ["Bakersfield", [35.37, -119.02]],
	["Dodge City", [37.75, -100.02]], ["Pueblo", [38.25, -104.61]], ["St. George", [37.1, -113.58]],
	["Prescott", [34.54, -112.47]], ["Palm Springs", [33.83, -116.55]], ["Durango", [37.27, -107.88]],
	["Evansville", [37.97, -87.57]], ["Duluth", [46.79, -92.1]], ["Fargo", [46.88, -96.79]],
	["Madison", [43.07, -89.4]], ["Milwaukee", [43.04, -87.91]], ["Rochester", [44.02, -92.47]],
	["Sioux Falls", [43.55, -96.73]], ["Nashville", [36.16, -86.78]], ["Jackson", [32.3, -90.18]],
	["Shreveport", [32.5, -93.75]], ["Lafayette", [30.22, -92.02]], ["Mobile", [30.69, -88.04]],
	["Cedar Rapids", [41.98, -91.67]], ["Quincy", [39.94, -91.41]], ["Paducah", [37.08, -88.6]],
	["New York", [40.71, -74.0]], ["Philadelphia", [39.95, -75.17]], ["Pittsburgh", [40.44, -80.0]],
	["Detroit", [42.33, -83.05]], ["Columbus", [39.96, -83.0]], ["Indianapolis", [39.77, -86.16]],
	["Hartford", [41.76, -72.69]], ["Providence", [41.82, -71.41]], ["Portland", [43.66, -70.26]],
	["Toronto", [43.65, -79.38]], ["Montreal", [45.5, -73.57]], ["Ottawa", [45.42, -75.7]],
	["Winnipeg", [49.9, -97.14]], ["Regina", [50.45, -104.6]], ["Calgary", [51.05, -114.07]],
	["Vancouver", [49.28, -123.12]], ["Helena", [46.59, -112.04]], ["Great Falls", [47.5, -111.3]],
	["Casper", [42.87, -106.31]], ["Bismarck", [46.81, -100.78]], ["Pierre", [44.37, -100.35]],
	["Los Angeles", [34.05, -118.24]], ["San Diego", [32.72, -117.16]], ["Sacramento", [38.58, -121.49]],
	["San Jose", [37.34, -121.89]], ["Fresno", [36.74, -119.79]], ["Portland", [45.52, -122.68]],
	["Eugene", [44.05, -123.09]], ["Salem", [44.94, -123.04]], ["Boise", [43.62, -116.2]], ["Reno", [39.53, -119.81]],
	["Spokane", [47.66, -117.43]], ["Redding", [40.59, -122.39]], ["Medford", [42.33, -122.87]],
	["Bend", [44.06, -121.31]], ["Yakima", [46.6, -120.51]], ["Tacoma", [47.25, -122.44]],
	["Washington", [38.9, -77.04]], ["Richmond", [37.54, -77.44]], ["Charlottesville", [38.03, -78.48]],
	["Lynchburg", [37.41, -79.14]], ["Greensboro", [36.07, -79.79]], ["Charlotte", [35.23, -80.84]],
	["Raleigh", [35.78, -78.64]], ["Atlanta", [33.75, -84.39]], ["Chattanooga", [35.05, -85.31]],
	["Birmingham", [33.52, -86.8]], ["Huntsville", [34.73, -86.59]], ["Columbia", [34.0, -81.03]],
	["Greenville", [34.85, -82.4]], ["Bristol", [36.6, -82.19]], ["Lexington", [38.04, -84.5]],
	["Louisville", [38.25, -85.76]], ["Montgomery", [32.38, -86.3]], ["Hattiesburg", [31.33, -89.29]],
	["Meridian", [32.36, -88.7]], ["Baton Rouge", [30.45, -91.19]], ["New Orleans", [29.95, -90.07]],
	["Norfolk", [36.85, -76.29]], ["Baltimore", [39.29, -76.61]],
	["Jacksonville", [30.33, -81.66]], ["Orlando", [28.54, -81.38]], ["Tallahassee", [30.44, -84.28]],
	["Gainesville", [29.65, -82.32]], ["Daytona Beach", [29.21, -81.02]], ["West Palm Beach", [26.71, -80.05]],
	["Fort Lauderdale", [26.12, -80.14]], ["Lakeland", [28.04, -81.95]], ["Ocala", [29.19, -82.14]],
	["Savannah", [32.08, -81.09]], ["Dothan", [31.22, -85.39]],
	["Fort Collins", [40.59, -105.08]], ["Aspen", [39.19, -106.82]], ["Cañon City", [38.44, -105.24]],
	["Glenwood Springs", [39.55, -107.32]], ["Trinidad", [37.17, -104.51]], ["Taos", [36.41, -105.57]],
	["Page", [36.91, -111.46]], ["Kanab", [37.05, -112.53]], ["Cedar City", [37.68, -113.06]],
	["Worcester", [42.26, -71.8]], ["Springfield", [42.1, -72.59]], ["Manchester", [42.99, -71.46]],
	["Concord", [43.21, -71.54]], ["Augusta", [44.31, -69.78]], ["Bangor", [44.8, -68.77]], ["Lewiston", [44.1, -70.21]],
	["Stamford", [41.05, -73.54]], ["New London", [41.36, -72.1]], ["Burlington", [44.48, -73.21]],
	["Richfield", [38.77, -112.08]], ["Cortez", [37.35, -108.59]], ["Mesquite", [36.8, -114.07]],
]
