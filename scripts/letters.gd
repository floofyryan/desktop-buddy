class_name Letters
## Letters from your buddy. When you've been away a while (AWAY_HOURS or
## more since your last key), your buddy writes you a letter about what they
## got up to while you were gone, there, at the stop they're at: the weather,
## the place, your companion, what's coming up. It's waiting in the mailbox
## in the garage (the flag's up), and you can read them all again on the
## Letters page of the Collection.
##
## A letter is put together from the lines below, picked to suit the day, so
## no two read quite the same.

const AWAY_HOURS := 3.0
const KEPT := 60

## How long you were away, in words.
static func away_words(hours: float) -> String:
	if hours < 5.0:
		return "a few hours"
	if hours < 20.0:
		return "most of the day"
	if hours < 40.0:
		return "a whole day"
	if hours < 24.0 * 6.0:
		return "%d days" % roundi(hours / 24.0)
	return "ages"


const OPENINGS := [
	"You were gone %s, so I went exploring around %s.",
	"While you were away (%s!) I had a good look around %s.",
	"It's been %s! I didn't just sit in the car, though. I explored %s.",
	"You were away %s, and I wasn't bored for a minute in %s.",
]

const WEATHER := {
	rain = ["It rained all afternoon, so I sat in the car listening to the drops and reading the map.",
			"It poured. I splashed in every puddle I could find, and some I couldn't.",
			"Rain on the roof all day. I counted the drops racing down the windshield. The left ones won."],
	storm = ["There was a big storm! I hid under a blanket and counted between the flashes and the booms.",
			"Thunder all afternoon. I wasn't scared. I was just checking under the seat for something."],
	snow = ["It snowed! I built a tiny snowman on the hood. He's called Gus.",
			"Snow everywhere. I made snow angels until I couldn't feel my nose."],
	heat = ["It was SO hot. I sat in the shade with my feet in a bucket of water.",
			"It was hot enough to fry an egg on the hood. I didn't, but I thought about it."],
}
const CLEAR := {
	spring = ["The trees are in blossom here and everything smells sweet.", "I found a patch of wildflowers and picked you one (it's pressed in the map)."],
	summer = ["The sun was out all day, so I had an ice cream. Okay, two.", "Lovely and sunny. I lay on the hood and watched the clouds go by."],
	autumn = ["The leaves are turning. I jumped in a big pile of them.", "Crisp and sunny. I kicked through the leaves all the way to the end of the road."],
	winter = ["Cold and clear today. I could see my breath, so I pretended to be a dragon.", "Bright and frosty. Everything sparkled."],
}

## A line about the place, by the water there (its name says "a" or "the"
## itself), or failing that, the stop's sight.
const BY_WATER := [
	"I sat by %s and skipped stones. My best was five skips!",
	"I went down to %s and dipped my toes in. Brrr.",
	"I sat watching %s for ages. I think I saw a fish wave.",
]
const AT_SIGHT := [
	"The best bit? %s. You'd have loved it.",
	"Today's highlight: %s.",
	"I made a list of things to show you. Number one: %s.",
	"I took a photo for you (in my head): %s.",
]

const COMPANION := [
	"%s chased a squirrel and came back very proud of themselves.",
	"%s and I shared a sandwich. Well, %s ate most of it.",
	"%s made friends with everyone at the gas station.",
	"%s fell asleep in a sunny spot and snored like an engine.",
]

const AHEAD := [
	"Next stop is %s, %s miles on. I can't wait!",
	"I've been reading up on %s. Only %s miles to go!",
	"%s is %s miles away. Let's go there next, okay?",
]

const PS := [
	"P.S. I cleaned the windshield. You're welcome.",
	"P.S. I found a penny on the road. I'm keeping it for luck.",
	"P.S. A cow looked at me today. I looked back. It was a tie.",
	"P.S. I learned a new song on the radio. I'll sing it to you later.",
	"P.S. I tried to fold the map back up. I need help.",
	"P.S. Type fast, I'm ready to roll!",
	"P.S. I saved you the window seat.",
]

const SIGN_OFFS := ["Love, %s", "Your pal, %s", "See you on the road! %s", "Miss you! %s", "Hugs, %s"]


## Writes a letter. `context` has: you (what to call you), buddy (their
## name), place (the stop's name), sight (what there is to see there, or ""),
## water (the river or lake there, or ""), weather (Scenery.weather), season
## (Scenery.season), hours (away), pet (the companion's name, or ""),
## next_place and next_miles (the stop ahead, or "" and 0), holiday (a
## greeting, or ""). The same context and seed give the same letter.
static func write(context: Dictionary, seed: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var pick := func(lines: Array) -> String: return lines[rng.randi() % lines.size()]
	var lines := []
	lines.append("Dear %s," % context.get("you", "you"))
	var body := []
	if context.get("holiday", "") != "":
		body.append(context.holiday)
	body.append(pick.call(OPENINGS) % [away_words(context.get("hours", AWAY_HOURS)), context.get("place", "here")])
	var weather: String = context.get("weather", "clear")
	if WEATHER.has(weather):
		body.append(pick.call(WEATHER[weather]))
	else:
		body.append(pick.call(CLEAR.get(context.get("season", "summer"), CLEAR.summer)))
	var water: String = context.get("water", "")
	var sight: String = context.get("sight", "")
	if water != "" and (sight == "" or rng.randi() % 2 == 0):
		body.append(pick.call(BY_WATER) % water)
	elif sight != "":
		body.append(pick.call(AT_SIGHT) % sight.rstrip(".!"))
	var pet: String = context.get("pet", "")
	if pet != "":
		var line: String = pick.call(COMPANION)
		body.append(line % ([pet, pet] if line.count("%s") == 2 else [pet]))
	if context.get("next_place", "") != "":
		body.append(pick.call(AHEAD) % [context.next_place, Fmt.with_commas(int(context.get("next_miles", 0)))])
	lines.append(" ".join(body))
	if rng.randi() % 3 != 0:
		lines.append(pick.call(PS))
	lines.append(pick.call(SIGN_OFFS) % context.get("buddy", "your buddy"))
	return "\n\n".join(lines)
