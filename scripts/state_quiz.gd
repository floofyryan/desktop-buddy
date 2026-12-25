class_name StateQuiz
## The state line quiz: when you cross into a new state (or province), your
## buddy asks a quick question about it, with three answers to click. Its
## capital, or what its licence plates say (Plates), or the other way round.
##
## The buddy asks it and draws the answers (Buddy._ask_quiz); this makes
## the questions.

## A right answer, in keys' worth of feet (GameState.stride()), and a bit
## more for each in a row before it (up to STREAK_CAP).
const RIGHT_KEYS := 200
const STREAK_BONUS := 0.25
const STREAK_CAP := 4
## Seconds to answer.
const TIME := 30.0

## Every capital, by the codes Plates and Route use.
const CAPITALS := {
	AL = "Montgomery", AK = "Juneau", AZ = "Phoenix", AR = "Little Rock", CA = "Sacramento", CO = "Denver",
	CT = "Hartford", DE = "Dover", FL = "Tallahassee", GA = "Atlanta", HI = "Honolulu", ID = "Boise",
	IL = "Springfield", IN = "Indianapolis", IA = "Des Moines", KS = "Topeka", KY = "Frankfort", LA = "Baton Rouge",
	ME = "Augusta", MD = "Annapolis", MA = "Boston", MI = "Lansing", MN = "Saint Paul", MS = "Jackson",
	MO = "Jefferson City", MT = "Helena", NE = "Lincoln", NV = "Carson City", NH = "Concord", NJ = "Trenton",
	NM = "Santa Fe", NY = "Albany", NC = "Raleigh", ND = "Bismarck", OH = "Columbus", OK = "Oklahoma City",
	OR = "Salem", PA = "Harrisburg", RI = "Providence", SC = "Columbia", SD = "Pierre", TN = "Nashville",
	TX = "Austin", UT = "Salt Lake City", VT = "Montpelier", VA = "Richmond", WA = "Olympia", WV = "Charleston",
	WI = "Madison", WY = "Cheyenne", BC = "Victoria", AB = "Edmonton", YT = "Whitehorse",
	BY = "München", BW = "Stuttgart",
}


## A question about a place you've just come into: {text, answers (three),
## right (the index of the right one), answer (its words), kind}: its
## capital, what its plates say, or which town is in it (a stop on one of
## the trips there, not `here`, the one you're at). Nothing that its name
## gives away.
static func question(code: String, rng: RandomNumberGenerator, here := "") -> Dictionary:
	var place := Plates.find(code)
	if place.is_empty():
		return {}
	var kinds := ["slogan"]
	if CAPITALS.has(code):
		kinds.append_array(["capital", "capital"])
	var towns := towns_in(code).filter(func(town): return town != here)
	if not towns.is_empty():
		kinds.append("town")
	var kind: String = kinds[rng.randi() % kinds.size()]
	var others := Plates.codes().filter(func(other): return other != code)
	var text := ""
	var right := ""
	var wrong := []
	match kind:
		"capital":
			text = "What's the capital of %s?" % place.name
			right = CAPITALS[code]
			wrong = others.filter(func(other): return CAPITALS.has(other)).map(func(other): return CAPITALS[other])
		"town":
			text = "Which of these is in %s?" % place.name
			right = towns[rng.randi() % towns.size()]
			var theirs := towns_in(code)
			wrong = []
			for other in others:
				for town in towns_in(other):
					if town not in theirs and town not in wrong:
						wrong.append(town)
		"slogan":
			text = "What do %s licence plates say?" % place.name
			right = place.nickname
			wrong = others.map(func(other): return Plates.find(other).nickname)
	wrong = wrong.filter(func(words): return words != right)
	var answers := [right]
	while answers.size() < 3:
		var pick: String = wrong[rng.randi() % wrong.size()]
		if pick not in answers:
			answers.append(pick)
	# Shuffled, so the right one isn't always first.
	for i in range(answers.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap = answers[i]
		answers[i] = answers[j]
		answers[j] = swap
	return {text = text, answers = answers, right = answers.find(right), answer = right, kind = kind}


## The stops on the trips in a place, by name.
static func towns_in(code: String) -> Array:
	var out := []
	for trip in Route.TRIPS:
		for stop in trip.stops:
			if stop.state == code and stop.name not in out:
				out.append(stop.name)
	return out


## The feet for a right answer with `streak` right before it.
static func reward_keys(streak: int) -> int:
	return int(RIGHT_KEYS * (1.0 + STREAK_BONUS * mini(streak, STREAK_CAP)))
