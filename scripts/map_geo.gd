class_name MapGeo
## What goes on the trip map (scripts/trip_map.gd) besides its shapes, which
## are in map_shapes.gd: where to write names, mountains, hills, desert,
## regions, sights and cities near Route 66.

## Where to write each state's name, [lat, lon] (inside the map's edges).
const STATE_LABELS := {
	CALIFORNIA = [36.0, -117.2], NEVADA = [38.3, -116.8], ARIZONA = [33.7, -111.4], UTAH = [39.5, -111.6],
	COLORADO = [38.9, -105.6], "NEW MEXICO" = [33.8, -104.9], TEXAS = [34.4, -101.6], OKLAHOMA = [35.0, -97.4],
	KANSAS = [38.5, -98.4], NEBRASKA = [41.5, -99.5], IOWA = [41.9, -93.4], MISSOURI = [38.2, -92.6],
	ARKANSAS = [35.5, -91.8], ILLINOIS = [40.1, -89.0],
}

const PACIFIC_LABEL := [33.55, -119.45]
const LAKE_LABEL := [42.75, -87.15]
## Smaller lakes' names: text, [lat, lon].
const LAKE_LABELS := [["Great Salt\nLake", [41.2, -112.5]], ["Lake Mead", [36.3, -114.45]]]

## Rivers' names and where to write them, [lat, lon].
const RIVER_LABELS := [
	["Mississippi R.", [33.9, -90.0]], ["Missouri R.", [39.75, -92.5]], ["Rio Grande", [33.9, -107.55]],
	["Colorado R.", [37.7, -109.7]], ["Arkansas R.", [37.8, -99.0]], ["Canadian R.", [35.75, -99.8]],
	["Pecos R.", [34.2, -104.1]], ["Red R.", [34.2, -97.5]], ["Platte R.", [40.75, -99.2]], ["Gila R.", [33.1, -110.5]],
]

## Mountain peaks [lat, lon], and some rolling hills.
const PEAKS := [
	[39.6, -105.8], [39.0, -106.2], [38.4, -105.5], [37.7, -105.5], [37.0, -105.3], [36.4, -105.6],
	[35.8, -105.7], [37.6, -107.4], [38.3, -107.6], [35.35, -111.68], [34.2, -116.9], [34.3, -117.7],
	[37.4, -118.6], [36.6, -118.3], [38.2, -119.4], [40.6, -111.6], [39.6, -111.7], [33.9, -109.6],
]
const HILLS := [[37.0, -92.6], [36.6, -93.5], [37.4, -91.6], [36.2, -92.2]]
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
]
## Sights near the road, marked with a star: name, [lat, lon], what it is.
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
	["Evansville", [37.97, -87.57]],
]
