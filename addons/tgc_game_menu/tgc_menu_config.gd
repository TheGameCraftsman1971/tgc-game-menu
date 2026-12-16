@tool
class_name TgcMenuConfig
extends Resource

## Everything a game decides about its menu, in one Resource edited in the Inspector.
##
## Save one as a `.tres`, fill it in, and give it to [member TgcMenuSession.config]. Every
## field has a working default, so an empty config already gives a main menu and a pause
## menu with the display page, the master volume and a remappable pause action.
##
## It is data and nothing else: no setting is read from it after the session has started,
## and nothing in the add-on writes to it. A bench or a capture tool that must not touch the
## player's files works on a copy ([method redirected]).

const _GENERAL_PAGE := "res://addons/tgc_game_menu/menu/tgc_general_page.tscn"
const _DISPLAY_PAGE := "res://addons/tgc_game_menu/menu/tgc_display_page.tscn"
const _SOUND_PAGE := "res://addons/tgc_game_menu/menu/tgc_sound_page.tscn"
const _CONTROLS_PAGE := "res://addons/tgc_game_menu/menu/tgc_controls_page.tscn"

## How the root and the Settings sub-menu show.
enum Presentation {
	## On the screen, over a veil, where [member horizontal_placement] and
	## [member vertical_placement] put it: in the middle by default. (Called [code]CENTRED[/code]
	## up to 1.2.0; the value is the same.)
	ON_SCREEN,
	## Hanging under a button of the game ([method TgcGameMenu.drop_from]), unrolling from
	## it and rolling back into it, like an application's menu; a click beside it closes it.
	DROP_DOWN,
}

## Where an on-screen menu stands across the screen.
enum HorizontalPlacement {
	LEFT,
	CENTRE,
	RIGHT,
}

## Where an on-screen menu stands up and down the screen.
enum VerticalPlacement {
	TOP,
	CENTRE,
	BOTTOM,
}

## What the menu calls the program when it offers to quit it.
enum Wording {
	GAME,
	APPLICATION,
}

@export_group("Menu")
## The title of the main menu: a translation key, or plain text. Empty: the project's name
## ([code]application/config/name[/code]).
@export var title := ""
## The program opens on the main menu, paused, and waits for "Play". Off: a game starts at
## once, and the menu is only ever a pause menu.
@export var start_on_main_menu := true
## The pause menu's title: a translation key, or plain text. Empty: "Paused". An application
## that opens straight on its screen, its menu behind a button, may show its own name.
@export var pause_title := ""
## "New game" in the pause menu. Off for a program with nothing to start over (a tool, an
## application). The main menu's "Play" always shows.
@export var show_new_game := true
## "Main menu" in the pause menu. Off for a program that never shows a main menu
## ([member start_on_main_menu] off), where it would lead nowhere useful.
@export var show_main_menu_button := true
## How "Quit" speaks: of the game ("Quit game", "Quit the game?") or of an application
## ("Quit", "Quit?").
@export var wording := Wording.GAME
## Where the menu shows: on the screen (see the placements below), or dropping down from a
## button of the game (an application's "burger" menu), each level taking the place of the
## one before.
@export var presentation := Presentation.ON_SCREEN
## On the screen: left, in the middle or right. The root, Settings and the pages stand there;
## a confirmation always shows in the middle. Off the middle, the rest of the screen stays
## free for what the game shows behind its menu.
@export var horizontal_placement := HorizontalPlacement.CENTRE
## On the screen: at the top, in the middle or at the bottom.
@export var vertical_placement := VerticalPlacement.CENTRE
## Off the middle, the gap between the menu and the edge it stands against, in the pixels of
## the game's canvas.
@export_range(0.0, 600.0, 1.0, "suffix:px") var screen_margin := 96.0
## How dark the veil laid over the game under the menu is: 0, none; 1, black. A drop-down
## menu lays half of it, to keep the game in sight around the button.
@export_range(0.0, 1.0, 0.01) var veil_opacity := 0.62
## How long a drop-down menu takes to unroll, and to roll back (0: at once).
@export_range(0.0, 1.0, 0.01) var drop_down_seconds := 0.18
## A game in progress pauses itself when the window loses the focus.
@export var pause_on_focus_loss := true
## "Quit" is hidden in a web build, where it would close nothing.
@export var hide_quit_on_web := true
## "New game", "Main menu" and "Quit" ask for a confirmation when they would abandon a game
## in progress ([member TgcMenuSession.progress_at_risk]). Off for a game that saves all the
## time, where leaving loses nothing.
@export var confirm_progress_loss := true
## "Quit" always asks, even from the main menu with no game in progress: a program that
## closes on a stray click or button is a lost moment too.
@export var confirm_quit := true
## The action that opens the pause menu and closes it again. If the project does not
## declare it, the session creates it at run time with Esc and Start.
@export var pause_action: StringName = &"game_pause"
## The menu's theme. Empty: the project's own theme ([code]gui/theme/custom[/code]), or
## Godot's default one.
@export var theme: Theme
## A scene to use instead of the built-in menu. Its root must extend [TgcGameMenu]: start
## from a copy of [code]menu/tgc_game_menu.tscn[/code].
@export var menu_scene: PackedScene

@export_group("Pages")
@export var show_general_page := true
@export var show_display_page := true
@export var show_sound_page := true
@export var show_controls_page := true
## The game's own pages, after the built-in ones. Each scene's root must extend
## [TgcMenuPage].
@export var extra_pages: Array[PackedScene] = []

@export_group("Languages")
## The languages the General page offers, as locale codes. Empty: those of the project's own
## translations. The add-on's catalogue is never counted: the menu speaking German does not
## mean the game does.
@export var languages := PackedStringArray()

@export_group("Display")
@export var show_window_mode := true
@export var show_window_size := true
@export var show_vsync := true
@export var show_max_fps := true
## Off for a 2D game: the 3D render scale changes nothing there.
@export var show_render_scale := true
## Off for a 2D game: this is the 3D multisample anti-aliasing.
@export var show_msaa := true
@export var show_ui_scale := true
## The frame rate limits offered, in frames per second. 0 means unlimited.
@export var fps_limits: Array[int] = [30, 60, 120, 144, 0]
## The interface sizes offered, as multiples of the designed size.
@export var ui_scales: Array[float] = [0.75, 1.0, 1.25, 1.5, 2.0]
@export_range(0.25, 1.0, 0.05) var min_render_scale := 0.5

@export_group("Sound")
## One slider per channel, in this order. A channel whose bus the project does not have is
## not shown. Empty: the master volume alone.
@export var audio_channels: Array[TgcAudioChannel] = []

@export_group("Controls")
## The actions the player can remap, **in the order the Controls page shows them**. An
## action the project does not declare is skipped, with a warning. Empty: the pause action
## alone.
@export var remappable_actions: Array[TgcRemappableAction] = []
## Inputs per action and per family (keyboard and mouse; gamepad).
@export_range(1, 4) var slots_per_family := 2
## Off for a game that is not played with a gamepad.
@export var show_gamepad_column := true
## Seconds the Controls page waits for an input before giving up on its own.
@export_range(2.0, 30.0, 0.5) var capture_timeout := 6.0
## Gives [code]ui_accept[/code] the A button and [code]ui_cancel[/code] the B button at run
## time when they have no gamepad button: Godot's defaults have none, and a gamepad could
## move through the menu without ever confirming anything.
@export var gamepad_ui_buttons := true
## Godot's fullscreen shortcut (Alt+Enter, and Ctrl+Cmd+F on macOS) goes through the session:
## the Display page follows it, the mode is saved, and the shortcut is remappable on the
## Controls page, after the game's actions. Off: the engine keeps it to itself, and the page
## no longer knows the mode. Without effect if the project turns the shortcut off
## ([code]display/window/size/enable_toggle_fullscreen_shortcut[/code]).
@export var fullscreen_shortcut := true

@export_group("Saves")
## Saving and loading, from the menu and from shortcuts. The game also has to hand the session
## its [TgcSaveProvider] (`session.saves`): the add-on never knows how a game is saved.
@export var enable_saves := false
## The slots of the Save page. 0: no Save page, quick saves only.
@export_range(0, 99) var save_slots := 5
## The slots the quick save writes in turn (the empty one first, then the oldest). 0: no quick
## save and no quick load.
@export_range(0, 10) var quick_save_slots := 1
## Each save of the Save and Load pages gets a "Delete" button, which asks first.
@export var allow_delete_saves := false
## The shortcuts, remappable on the Controls page like any action. If the project does not
## declare them, the session creates them: F5 and F9.
@export var quick_save_action: StringName = &"quick_save"
@export var quick_load_action: StringName = &"quick_load"
## A short message on screen after a quick save or a quick load, and when one cannot be done.
@export var show_save_notifications := true

@export_group("Files")
@export var general_file := "user://settings_general.cfg"
@export var display_file := "user://settings_display.cfg"
@export var audio_file := "user://settings_audio.cfg"
@export var controls_file := "user://settings_controls.cfg"


## The files the session reads and writes on the player's machine.
func player_files() -> PackedStringArray:
	return PackedStringArray([general_file, display_file, audio_file, controls_file])


## A copy whose files are renamed with `prefix` (`user://settings_audio.cfg` →
## `user://bench_settings_audio.cfg`). For benches and capture tools, which must never read
## nor write the player's own settings.
func redirected(prefix: String) -> TgcMenuConfig:
	var copy := duplicate() as TgcMenuConfig
	copy.general_file = _prefixed(general_file, prefix)
	copy.display_file = _prefixed(display_file, prefix)
	copy.audio_file = _prefixed(audio_file, prefix)
	copy.controls_file = _prefixed(controls_file, prefix)
	return copy


## The pages of the menu, built-in ones first, in the order of their buttons.
func page_scenes() -> Array[PackedScene]:
	var scenes: Array[PackedScene] = []
	var built_in := {
		_GENERAL_PAGE: show_general_page,
		_DISPLAY_PAGE: show_display_page,
		_SOUND_PAGE: show_sound_page,
		_CONTROLS_PAGE: show_controls_page,
	}
	for path: String in built_in:
		if built_in[path]:
			scenes.append(load(path) as PackedScene)
	for scene in extra_pages:
		if scene != null:
			scenes.append(scene)
	return scenes


## The volume sliders: those declared, or the master volume alone.
func volume_channels() -> Array[TgcAudioChannel]:
	if not audio_channels.is_empty():
		return audio_channels
	var master: Array[TgcAudioChannel] = [TgcAudioChannel.new()]
	return master


## The rows of the Controls page: those declared, or the pause action alone; then, with the
## quick saves on, their two shortcuts if the list does not have them already.
func remappable() -> Array[TgcRemappableAction]:
	var rows: Array[TgcRemappableAction] = []
	if remappable_actions.is_empty():
		rows.append(TgcRemappableAction.make(pause_action, "TGC_ACTION_PAUSE", true))
	else:
		rows.append_array(remappable_actions)
	var listed: Array[StringName] = []
	for row in rows:
		if row != null:
			listed.append(row.action)
	if quick_saves_enabled():
		if not listed.has(quick_save_action):
			rows.append(TgcRemappableAction.make(quick_save_action, "TGC_ACTION_QUICK_SAVE"))
		if not listed.has(quick_load_action):
			rows.append(TgcRemappableAction.make(quick_load_action, "TGC_ACTION_QUICK_LOAD"))
	if fullscreen_shortcut_handled() and not listed.has(TgcControlBindings.FULLSCREEN_ACTION):
		rows.append(TgcRemappableAction.make(TgcControlBindings.FULLSCREEN_ACTION, "TGC_ACTION_FULLSCREEN"))
	return rows


## The inputs of the actions the session creates when the project does not declare them, in
## plain text ([method TgcControlBindings.encode]): the pause (Esc, Start), and with the quick
## saves on, their shortcuts (F5, F9).
func built_in_inputs() -> Dictionary[StringName, PackedStringArray]:
	var inputs: Dictionary[StringName, PackedStringArray] = {
		pause_action: PackedStringArray(["t:%d" % KEY_ESCAPE, "b:%d" % JOY_BUTTON_START]),
	}
	if quick_saves_enabled():
		inputs[quick_save_action] = PackedStringArray(["t:%d" % KEY_F5])
		inputs[quick_load_action] = PackedStringArray(["t:%d" % KEY_F9])
	return inputs


## True if the session handles the fullscreen shortcut ([member fullscreen_shortcut]), which
## the project has not turned off.
func fullscreen_shortcut_handled() -> bool:
	return fullscreen_shortcut and bool(ProjectSettings.get_setting(
			"display/window/size/enable_toggle_fullscreen_shortcut", true))


## True if the quick save and the quick load exist (their shortcuts with them).
func quick_saves_enabled() -> bool:
	return enable_saves and quick_save_slots > 0


static func _prefixed(path: String, prefix: String) -> String:
	return path.get_base_dir().path_join(prefix + path.get_file())
