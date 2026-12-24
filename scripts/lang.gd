class_name Lang
extends Translation
## The game in other languages. The text is written in English in the
## scripts, and Godot translates it as it's shown: buttons, labels, tooltips
## and menus on their own, and text the game draws itself through tr() (the
## buddy's speech bubble, the names in the garage).
##
## Each language is a gettext file, translations/<code>.po, with the English
## as msgid. Text the game builds from a pattern ("Now %s keys a day.") is
## translated too, without the scripts having to ask: when a piece of text
## isn't in the file as it is, it's matched against the file's patterns, and
## what fills the gaps (a number, or a name that's translated in its turn) is
## put into the translated pattern. A translation can put the gaps in another
## order with %1$s, %2$d and so on. tools/translations.py lists the text
## that's still to translate.

## [code, name]: the languages to pick from, each named in itself. "" is
## whatever language the computer is set to.
const LANGUAGES := [["", "Match my computer"], ["en", "English"], ["es", "Español"], ["fr", "Français"], ["de", "Deutsch"]]

## A pattern needs at least this many letters of its own, so that one like
## "%s %s" can't match just anything.
const PATTERN_LETTERS := 2
## Text translated already, kept so a label that's set every frame doesn't
## go through the patterns every frame. Cleared when it gets this big.
const CACHE_SIZE := 4000

static var _installed := false
static var _added := []
static var _letter := RegEx.create_from_string("[^\\W\\d_]")
## A lowercase word: English, not a name.
static var _prose := RegEx.create_from_string("(?<!['’])\\b[a-z]{2,}\\b")
## The space after a sentence's end.
static var _sentence_end := RegEx.create_from_string("(?<=[.!?]) (?=\\S)")

## The language's file, as Godot loaded it.
var words: Translation
## Its pieces of text that start or end with a space or a line break, without
## them, for a piece that ends up on a line of its own.
var _trimmed := {}
## [RegEx, translated pattern, fragment the text has to contain], the
## patterns with the most letters of their own first.
var _patterns := []
var _cache := {}
var _parts := {}  ## what _by_parts() found for each piece of text, at each depth
## How deep a pattern's gaps can be translated by patterns in their turn.
const MAX_DEPTH := 3


## Loads the languages, once, and switches to `code` ("": the computer's).
static func apply(code: String) -> void:
	if not _installed:
		_installed = true
		for language in LANGUAGES:
			var path := "res://translations/%s.po" % language[0]
			if language[0] and ResourceLoader.exists(path):
				_added.append(Lang.wrap(load(path)))
				TranslationServer.add_translation(_added[-1])
	TranslationServer.set_locale(code if code else OS.get_locale())


## Takes the languages out again, for the game closing: Godot frees its
## translations after the scripts, and a Lang can't outlive its script.
static func remove() -> void:
	for lang in _added:
		TranslationServer.remove_translation(lang)
	_added.clear()
	_installed = false


## The language that's showing, as a code from LANGUAGES ("en" if none).
static func showing() -> String:
	var locale := TranslationServer.get_locale()
	for language in LANGUAGES:
		if language[0] and TranslationServer.compare_locales(locale, language[0]) >= 5:
			return language[0]
	return "en"


## `text` in the language that's showing, for code that has no node to call
## tr() on (a static function).
static func t(text: String) -> String:
	return TranslationServer.translate(text)


## A Lang for a language's file.
static func wrap(file: Translation) -> Lang:
	var lang := Lang.new()
	lang.words = file
	lang.locale = file.locale
	for english in file.get_message_list():
		var translated := String(file.get_message(english))
		if not translated:
			continue
		var forms := [[english, translated]]
		if english.strip_edges() != english:
			forms.append([english.strip_edges(), translated.strip_edges()])
			lang._trimmed[forms[1][0]] = forms[1][1]
		for form in forms:
			if "%" in form[0]:
				var pattern := _pattern(form[0])
				if not pattern.is_empty():
					lang._patterns.append([pattern[0], form[1], pattern[1], pattern[2]])
	lang._patterns.sort_custom(func(a, b): return a[3] > b[3])
	return lang


## [RegEx, longest fragment, how many letters] for an English pattern, or []
## if it's not one that can be matched safely.
static func _pattern(english: String) -> Array:
	var regex := "(?s)^"
	var fragments := [""]
	var at := 0
	var gaps := 0
	var placeholder := RegEx.create_from_string("%[-+ 0]*(\\d*)(?:\\.\\d+)?([sdif%])")
	for found in placeholder.search_all(english):
		var literal := english.substr(at, found.get_start() - at)
		regex += _escape(literal)
		fragments[-1] += literal
		at = found.get_end()
		match found.get_string(2):
			"%":
				regex += "%"
				fragments[-1] += "%"
			"s":
				regex += "(.*?)"
				fragments.append("")
				gaps += 1
			"d", "i":
				regex += " *(-?[0-9]+)" if found.get_string(1) else "(-?[0-9]+)"
				fragments.append("")
				gaps += 1
			_:
				regex += "(-?[0-9]+(?:\\.[0-9]+)?)"
				fragments.append("")
				gaps += 1
	regex += _escape(english.substr(at)) + "$"
	fragments[-1] += english.substr(at)
	if gaps == 0:
		return []
	var letters := _letter.search_all("".join(fragments)).size()
	if letters < PATTERN_LETTERS:
		return []
	var longest := ""
	for fragment in fragments:
		if fragment.length() > longest.length():
			longest = fragment
	return [RegEx.create_from_string(regex), longest, letters]


static func _escape(literal: String) -> String:
	var out := ""
	for c in literal:
		out += "\\" + c if c in "\\.^$|?*+()[]{}/" else c
	return out


func _get_message(src_message: StringName, context: StringName) -> StringName:
	var text := String(src_message)
	if _cache.has(text):
		return _cache[text]
	var out := words.get_message(src_message, context)
	if out.is_empty() and _trimmed.has(text):
		out = StringName(_trimmed[text])
	if out.is_empty() and _letter.search(text):
		out = StringName(_by_parts(text, 0)[0])
	if _cache.size() >= CACHE_SIZE:
		_cache.clear()
		_parts.clear()
	_cache[text] = out
	return out


func _get_plural_message(src_message: StringName, src_plural_message: StringName, n: int,
		context: StringName) -> StringName:
	return _get_message(src_message if n == 1 else src_plural_message, context)


## [translation, how many of its letters it covers] for text that isn't in
## the file as it is, whichever way covers the most of it: through a
## pattern (with its gaps translated in their turn), or a line, a sentence
## or a part (either side of a colon or a dot) at a time. ["", 0] if none of
## it can be translated.
func _by_parts(text: String, depth: int) -> Array:
	var exact := words.get_message(text)
	if exact.is_empty():
		exact = _trimmed.get(text, &"")
	if exact:
		return [String(exact), _letters(text)]
	if depth >= MAX_DEPTH or not _letter.search(text):
		return ["", 0]
	var key := "%d %s" % [depth, text]
	if not _parts.has(key):
		_parts[key] = _by_parts_uncached(text, depth)
	return _parts[key]


## Whether an untranslated gap reads as a name ("Peaks of Otter, VA",
## "Ho'okipa, HI") rather than English words: a name starts with a capital
## and has no lower-case word longer than "and" or "the".
static func _is_name(gap: String) -> bool:
	var capital := gap != "" and gap[0] != gap[0].to_lower()
	for word in _prose.search_all(gap):
		if not capital or word.get_string().length() > 3:
			return false
	return true


func _by_parts_uncached(text: String, depth: int) -> Array:
	var best := ["", 0]
	for pattern in _patterns:
		if not text.contains(pattern[2]):
			continue
		var found: RegExMatch = pattern[0].search(text)
		if found == null:
			continue
		var gaps := []
		var covered: int = pattern[3]
		var sound := true
		for i in range(1, found.get_group_count() + 1):
			var gap := found.get_string(i)
			var translated := _by_parts(gap, depth + 1)
			if translated[0]:
				gaps.append(translated[0])
				covered += translated[1]
			else:
				gaps.append(gap)
				# A gap with English words in it: the pattern's split the
				# text in the wrong place (a name's fine).
				sound = sound and _is_name(gap)
		if sound and covered > best[1]:
			best = [fill(pattern[1], gaps), covered]
	for separator in ["\n", " ", ": ", " · "]:
		var pieces: PackedStringArray = _sentences(text) if separator == " " else text.split(separator)
		if pieces.size() < 2:
			continue
		var covered := 0
		for i in pieces.size():
			var translated := _by_parts(pieces[i], depth + 1)
			if translated[0]:
				pieces[i] = translated[0]
				covered += translated[1]
		if covered > best[1]:
			best = [separator.join(pieces), covered]
	# A piece without the full stop it has in the file, or with one it hasn't.
	var last := text.right(1)
	if last in [".", "!", "?", ":"]:
		var without := _by_parts(text.left(-1), depth + 1)
		if without[1] > best[1]:
			best = [without[0] + last, without[1]]
	return best


## How many letters `text` has.
static func _letters(text: String) -> int:
	return _letter.search_all(text).size()


## `text` cut into its sentences (text put together from sentences that
## are translated one by one).
static func _sentences(text: String) -> PackedStringArray:
	var out := PackedStringArray()
	var at := 0
	for found in _sentence_end.search_all(text):
		out.append(text.substr(at, found.get_end() - at - 1))
		at = found.get_end()
	out.append(text.substr(at))
	return out


## A translated pattern with its gaps filled in: in order, or by number
## where it says %2$s.
static func fill(translated: String, gaps: Array) -> String:
	var out := ""
	var next := 0
	var at := 0
	var placeholder := RegEx.create_from_string("%(?:(\\d+)\\$)?[-+ 0]*\\d*(?:\\.\\d+)?([sdif%])")
	for found in placeholder.search_all(translated):
		out += translated.substr(at, found.get_start() - at)
		at = found.get_end()
		if found.get_string(2) == "%":
			out += "%"
			continue
		var index := int(found.get_string(1)) - 1 if found.get_string(1) else next
		next += 1
		out += str(gaps[index]) if index >= 0 and index < gaps.size() else ""
	return out + translated.substr(at)
