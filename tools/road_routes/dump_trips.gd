extends SceneTree
## Writes every trip's stops (and their current via points) to
## road_cache/trips.json for the road_routes tools. See fetch.py.


func _initialize() -> void:
	var out := []
	for trip in Route.TRIPS:
		var stops := []
		for stop in trip.stops:
			stops.append({id = stop.id, lat = stop.lat, lon = stop.lon, miles = stop.miles, via = stop.get("via", [])})
		out.append({id = trip.id, name = trip.name, stops = stops})
	var folder := OS.get_environment("ROAD_CACHE")
	folder = folder if folder else ProjectSettings.globalize_path("res://road_cache")
	DirAccess.make_dir_recursive_absolute(folder)
	var file := FileAccess.open(folder.path_join("trips.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(out))
	quit()
