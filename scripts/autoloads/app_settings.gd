extends Node
## Application preferences, audio routing, and scene-scoped tavern music.
const CONFIG_PATH: String = "user://settings.cfg"
const TAVERN_TRACK: AudioStreamMP3 = preload("uid://bhsnn27a3ao3e")
const TAVERN_ACTIVITIES: Dictionary[String, String] = {
	ScenePaths.FORGE: "forge",
	ScenePaths.WORD_GAME: "word_game",
	ScenePaths.HANDWRITING_GAME: "handwriting_game",
	ScenePaths.ICE_FISHING: "ice_fishing",
}
const DEFAULTS: Dictionary = {
	"display_mode": 2, "resolution": Vector2i(1280, 720),
	"master_volume": 50.0, "music_volume": 50.0, "sfx_volume": 50.0,
	"auto_equip_enabled": false, "auto_equip_same_element_only": false,
}
const RESOLUTIONS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440)]
var preferences: Dictionary = DEFAULTS.duplicate(true)
var _tavern_music: AudioStreamPlayer
var _applied_display: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_audio_buses()
	get_tree().node_added.connect(_on_node_added)
	get_tree().scene_changed.connect(_sync_tavern_music)
	load_preferences()
	apply_preferences(preferences)
	_route_existing_audio.call_deferred()
	_sync_tavern_music.call_deferred()


func _is_tavern_scene(path: String) -> bool:
	# Shared minigames reached from the route are not a tavern visit.
	if TAVERN_ACTIVITIES.has(path):
		return RunState.pending_route_activity != TAVERN_ACTIVITIES[path]
	return path.begins_with("res://scenes/tavern/")


func _sync_tavern_music() -> void:
	var scene: Node = get_tree().current_scene
	if scene == null or not _is_tavern_scene(scene.scene_file_path):
		if is_instance_valid(_tavern_music):
			_tavern_music.stop()
		return
	if not is_instance_valid(_tavern_music):
		# Script reloads can clear the field while its existing player survives.
		_tavern_music = get_node_or_null("TavernMusic") as AudioStreamPlayer
	if not is_instance_valid(_tavern_music):
		# This existing autoload owns one voice across tavern scene changes.
		_tavern_music = AudioStreamPlayer.new()
		_tavern_music.name = "TavernMusic"
		_tavern_music.bus = &"Music"
		var track: AudioStreamMP3 = TAVERN_TRACK.duplicate() as AudioStreamMP3
		track.loop = true
		_tavern_music.stream = track
		add_child(_tavern_music)
	_stop_duplicate_tavern_players()
	if not _tavern_music.playing:
		_tavern_music.play()


func _is_tavern_track(stream: AudioStream) -> bool:
	if not stream is AudioStreamMP3:
		return false
	return stream == TAVERN_TRACK \
		or stream.resource_path == TAVERN_TRACK.resource_path \
		or stream.data == TAVERN_TRACK.data


func _stop_duplicate_tavern_players() -> void:
	for audio: Node in get_tree().root.find_children("*", "AudioStreamPlayer", true, false):
		if audio != _tavern_music and _is_tavern_track(audio.stream):
			audio.autoplay = false
			audio.stop()

func _route_existing_audio() -> void:
	for type_name: String in ["AudioStreamPlayer", "AudioStreamPlayer2D", "AudioStreamPlayer3D"]:
		for player: Node in get_tree().root.find_children("*", type_name, true, false):
			_route_audio(player)

func _ensure_audio_buses() -> void:
	for bus: String in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			var index: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus)
			AudioServer.set_bus_send(index, "Master")

func _on_node_added(node: Node) -> void:
	# Stop before an incoming non-tavern scene's children autoplay music.
	# Root-level overlays on an existing scene must not interrupt the track.
	var tree: SceneTree = get_tree()
	if node.get_parent() == tree.root \
			and (tree.current_scene == null or node == tree.current_scene) \
			and not node.scene_file_path.is_empty() \
			and not _is_tavern_scene(node.scene_file_path):
		if is_instance_valid(_tavern_music):
			_tavern_music.stop()
	if not (node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D):
		return
	# Route after the player has finished initializing its bus/playback state.
	_route_audio.call_deferred(node)

func _route_audio(node: Node) -> void:
	if not is_instance_valid(node):
		return
	if node is AudioStreamPlayer and node != _tavern_music and _is_tavern_track(node.stream):
		# Suppress legacy scene/autoload voices regardless of their bus assignment.
		node.autoplay = false
		node.stop()
		return
	# Respect explicitly routed players. Current music uses these existing assets;
	# stream-less pooled party voices are effects and receive SFX before playback.
	if node.bus != &"Master":
		return
	var path: String = node.stream.resource_path if node.stream != null else ""
	var music: bool = path.begins_with("res://assets/Art/Music/") or path == "res://assets/Audio/Death.mp3"
	node.bus = &"Music" if music else &"SFX"

func supported_resolutions() -> Array[Vector2i]:
	var options: Array[Vector2i] = []
	var available: Vector2i = DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()).size
	for resolution: Vector2i in RESOLUTIONS:
		if resolution == DEFAULTS.resolution or (resolution.x <= available.x and resolution.y <= available.y):
			options.append(resolution)
	return options

func _sanitize(values: Dictionary) -> Dictionary:
	var clean: Dictionary = DEFAULTS.duplicate(true)
	var mode = values.get("display_mode", DEFAULTS.display_mode)
	if mode is int:
		clean.display_mode = clampi(mode, 0, 2)
	var resolution = values.get("resolution", DEFAULTS.resolution)
	if resolution is Vector2i and resolution in RESOLUTIONS:
		clean.resolution = resolution
	for key: String in ["master_volume", "music_volume", "sfx_volume"]:
		var volume = values.get(key, DEFAULTS[key])
		if (volume is float or volume is int) and is_finite(float(volume)):
			clean[key] = clampf(float(volume), 0.0, 100.0)
	for key: String in ["auto_equip_enabled", "auto_equip_same_element_only"]:
		var enabled = values.get(key, DEFAULTS[key])
		if enabled is bool:
			clean[key] = enabled
	return clean


func set_auto_equip_preferences(enabled: bool, same_element_only: bool) -> void:
	var updated: Dictionary = preferences.duplicate(true)
	updated.auto_equip_enabled = enabled
	updated.auto_equip_same_element_only = same_element_only
	save_and_apply(updated)

func load_preferences(path: String = CONFIG_PATH) -> void:
	var config := ConfigFile.new()
	var values: Dictionary = DEFAULTS.duplicate(true)
	if config.load(path) == OK:
		for key: String in DEFAULTS:
			values[key] = config.get_value("settings", key, DEFAULTS[key])
	preferences = _sanitize(values)

func save_and_apply(values: Dictionary, path: String = CONFIG_PATH) -> Error:
	var clean: Dictionary = _sanitize(values)
	var config := ConfigFile.new()
	for key: String in clean:
		config.set_value("settings", key, clean[key])
	var error: Error = config.save(path)
	if error == OK:
		apply_preferences(clean)
	return error

func apply_preferences(values: Dictionary) -> void:
	preferences = _sanitize(values)
	_apply_display()
	for entry: Array in [["Master", "master_volume"], ["Music", "music_volume"], ["SFX", "sfx_volume"]]:
		var index: int = AudioServer.get_bus_index(entry[0])
		var linear: float = float(preferences[entry[1]]) / 100.0
		AudioServer.set_bus_mute(index, linear <= 0.0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(linear, 0.0001)))

func _apply_display() -> void:
	var display: Dictionary = {
		"display_mode": preferences.display_mode,
		"resolution": preferences.resolution,
	}
	# Apply on startup or a display preference change, not on audio/auto-equip
	# saves. The OS owns subsequent resizing, maximizing and fullscreen changes.
	if display == _applied_display:
		return
	_applied_display = display
	if DisplayServer.get_name() == "headless":
		return
	# Keep the project's 1280x720 canvas and aspect ratio; only resize the window.
	var window: Window = get_window()
	if preferences.display_mode == 0:
		window.borderless = false
		window.mode = Window.MODE_FULLSCREEN
		return
	window.mode = Window.MODE_WINDOWED
	var screen: int = DisplayServer.window_get_current_screen()
	if preferences.display_mode == 1:
		window.borderless = true
		window.size = DisplayServer.screen_get_size(screen)
		window.position = DisplayServer.screen_get_position(screen)
	else:
		window.borderless = false
		var usable: Rect2i = DisplayServer.screen_get_usable_rect(screen)
		var requested: Vector2i = preferences.resolution
		var fitted := Vector2i(mini(requested.x, usable.size.x), mini(requested.y, usable.size.y))
		# Move off the maximized frame first: macOS ignores resizing that frame.
		window.position = usable.position + Vector2i(Vector2(usable.size - fitted) / 2.0)
		window.size = fitted
