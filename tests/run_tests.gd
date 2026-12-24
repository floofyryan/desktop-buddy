extends SceneTree
## Tests for the trip maths and saving. Run them with:
##   godot --headless --path . --script res://tests/run_tests.gd
## (after `godot --headless --path . --import` the first time; set
## TEST_TIMES=1 to see the slowest tests). Exits with 1 if anything fails.
## Each test gets a fresh GameState that isn't in the
## scene tree. Godot still starts the game's autoloads, but GameState sees
## it was started by a script and uses a throwaway save, so your own save is
## never touched.
##
## The tests are in tests/suite.gd, loaded only once this has started: in
## newer Godot (4.8), a --script is compiled before the autoloads exist, so naming
## the game's scripts here would make every one that uses GameState fail.


func _initialize() -> void:
	var suite = load("res://tests/suite.gd").new()
	suite.root = root
	quit(suite.run())
