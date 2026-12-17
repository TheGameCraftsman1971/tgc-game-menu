# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A Godot 4.8 project that serves as the development bench and demo for **one deliverable
add-on**: `addons/tgc_game_menu/`. That folder is the product. Everything outside it
(`demo/`, `tools/`, `screenshots/`, `project.godot`, `icon.svg`) exists only to develop,
check and show it, and is **not** shipped (`.gitattributes`: everything but `addons/` is
`export-ignore`).

The add-on is a main menu and a pause menu with the player's settings — language, display,
volumes per bus, keyboard/mouse/gamepad controls remapped on screen — configured from one
resource (`TgcMenuConfig`). It is meant for the **Godot Asset Store** (the successor of the Asset Library).

It was extracted from the TheGameCraftsman project template
(`../../___Template-Godot___/project/`, then `src/app/`, `src/menu/`, `src/settings/`), which
now **uses it**: the template holds a copy of `addons/tgc_game_menu/`, and so do the games
created from it. **This repository is the source.** A change is made here, checked by the
bench here, then copied into the template (and into the games that want it) with
`tools/install-into.sh <project>`, after which the template's own bench is run too. A fix made
in a copy is lost at the next copy.

## Language

**The add-on is written entirely in English**: identifiers, node names, docstrings (`##`),
comments, user documentation, error messages. Its user-facing **texts** are keys of its own
catalogue (`addons/tgc_game_menu/i18n/tgc_game_menu.csv`, `keys,en,fr,de,es`), all prefixed
`TGC_`, so they never collide with a game's.

**User documentation ships in two versions, English first.** While the add-on is being
worked on, only the English version is written; the French translation is made at the very
end of a release, so that the two never drift. Files: `README.md` (the store page) and
`addons/tgc_game_menu/README.md` (the reference, shipped), translated into `README.fr.md`
beside each; the French store page shows the `fr_*` screenshots. A release whose English
documentation changed brings its French one up to date before it is tagged.

Conversation with the author is in French. That is a separate matter from what gets written
to disk.

## Architecture reference

`BONNES-PRATIQUES-GODOT4-SOLID.md`, at the repository root, is **authoritative on
architecture**. It is deliberately **not** versioned (see `.gitignore`): a personal reference
kept beside each project it governs, not this repository's to publish. The add-on's code does
not cite its sections, since its readers do not have it. Check its §12 checklist before adding
a system.

What it has already decided here, and which must not be quietly undone:

- **§4/§10 — a Context, not an Autoload.** `TgcMenuSession` is a node the game places, and it
  holds the settings. There is no autoload: a game that has a menu of its own pays nothing.
- **The session is the only one that knows whether the game is paused.** The menu asks (signals
  up), the session decides; the game only learns that a game starts (`game_started`) or stops
  (`game_stopped`). The session never calls the game.
- **§5 — observable settings.** `TgcGeneralSettings`, `TgcDisplaySettings`,
  `TgcAudioSettings` (Resources) and `TgcControlBindings` (RefCounted, with its own `changed`)
  emit `changed`; the session applies and saves. A page only changes a field: it never
  applies, never saves.
- **§9 — configuration is data.** `TgcMenuConfig` is a Resource; nothing reads it after the
  session started, nothing writes to it. Benches work on `config.redirected(prefix)`.
- **§9 — Zero-Trust on the player's files.** Each value is checked for its type, then bounded
  or brought back among the allowed ones; inputs are plain text (`t:87`, `s:1`, `b:0`,
  `a:1:+`), never serialised objects.
- **The languages offered are the game's** (`TgcI18n.game_locales()`, which leaves out the
  add-on's own catalogue). That the menu speaks German must never make an English game offer
  German.
- **Display defaults are what the project declares** (window mode and size, vsync, max fps,
  3D scale, 3D MSAA). The config decides what is shown and offered, not the defaults.
- **Three levels: the root, the Settings sub-menu, the pages.** Going back climbs one level
  at a time and gives the focus back to the button one came from: a gamepad never loses its
  place. `TgcGameMenu.SETTINGS` is a reserved page id.
- **Nothing abandons a game without asking.** "New game", "Main menu" and "Quit" open a modal
  while `session.needs_confirmation()` (a game, its progress at risk, the config allowing
  it); "Quit" also asks with no game at all (`confirm_quit`), without the line about a loss.
  The focus starts on "Cancel" and is trapped; the root is hidden meanwhile, because a
  theme's panels may be translucent. The modal is the menu's own, not a `ConfirmationDialog`:
  a separate window would not follow the menu's theme, scale nor focus rules.
- **The game does the saving; the add-on only says when and where.** `TgcSaveProvider` is the
  whole contract (save, load, delete, describe, can_save), handed over in code. The add-on
  numbers the slots (`TgcSaveSlot.id`) and stores nothing in them. Loading **starts a game**
  (`game_started`) and then restores over it, so a game loads exactly as it starts. The quick
  load asks too when the game is at risk: the modal is shown alone over the frozen game, and
  "Cancel" lets it go on (or goes back to the page, asked from the menu). `progress_at_risk` is the session's, kept from
  `_process`: a frame played since the last save is a frame "Main menu" would lose.
- **Every script is a tool script, and inert in the editor.** That is what lets
  `TgcMenuPreview` drive the real menu there. A session in a scene opened in the editor
  returns at once from `_ready()`; the menu and the pages do nothing without a session (the
  menu must not hide itself: that would be saved in the scene). A preview session
  (`setup_preview()`) has settings at their defaults, controls read from the project settings
  (`TgcControlBindings.preview()`, never the editor's InputMap), fake saves
  (`TgcPreviewSaves`), refuses every real action, and speaks through a translation domain of
  its own (`TgcI18n.open_preview_domain()`): nodes inherit it, and `TgcI18n.translate()`
  follows it for the few texts translated outside a node.
- **§11 — YAGNI.** Four built-in pages and an extension point (`TgcMenuPage`,
  `extra_pages`). A game-specific setting is the game's: its own Resource, its own page, its
  own file.

## Branches

**One branch per piece of work, and merging is the author's call.** Create the branch before
the first edit, name it after the work, commit and push to it as you go — then stop. Announce
that the branch is ready; never merge, and never delete a merged branch, without being asked.
Anything that only states the convention goes straight to `main`.

## Commands

No build system, no linter. The Godot binary on this machine:

```
GODOT="/Applications/Godot v4.8.app/Contents/MacOS/Godot"
```

| Goal | Command |
|---|---|
| Run the demo | `"$GODOT" --path .` |
| **Import, and check every script parses** (rebuilds the class cache and the catalogues) | `"$GODOT" --headless --path . --editor --quit-after 150` |
| **The bench** — codec, remapping, damaged files, window sizes, catalogues, languages, then the demo mounted and played | `"$GODOT" --headless --path . res://tools/checks.tscn` |
| **The editor's bench** (opens the editor): sessions inert in opened scenes, the preview in every screen and language, captures `captures/editor_*.png` | `TGC_EDITOR_CHECK=1 "$GODOT" --path . --editor` |
| **Screenshots** of every page (opens a window), in `captures/` | `"$GODOT" --path . res://tools/capture.tscn --resolution 1600x900 -- en fr de es` |
| **The store's thumbnail** (16:9, opens a window), `captures/store_thumbnail.png` | `"$GODOT" --path . res://tools/store_thumbnail.tscn` |
| **The store's title picture**: the icon and the name alone, same size, `captures/store_title.png` | `"$GODOT" --path . res://tools/store_thumbnail.tscn -- title` |
| **The store's zip**: `addons/` alone (`.gitattributes`), at the zip's root, in the ignored `build/` | `git archive --format=zip -9 -o build/tgc_game_menu-<version>.zip HEAD` |
| **Copy the add-on into a project** (the template, a game) | `tools/install-into.sh <project folder>` |

The bench exits non-zero on failure, and also fails on a script error raised along the way
(`tools/bench_log.gd`): an error in the middle of a check interrupts it silently otherwise.
macOS has no `timeout`: `perl -e 'alarm shift; exec @ARGV' 120 "$GODOT" …`. After changing
the CSV, run the import before the bench. `screenshots/` holds the pictures of the store page,
chosen among `captures/` and brought down to 1600 pixels wide (`sips --resampleWidth 1600`):
on a high-density screen the window, and so the captures, are larger than `--resolution`.

## Verified pitfalls

| Pitfall | Symptom | The rule |
|---|---|---|
| **A `Dictionary` saved in a `.tres`** | its keys come back **sorted**: the order the game chose is lost | an ordered list of small Resources (`TgcRemappableAction`, `TgcAudioChannel`) |
| **`ui_accept` and `ui_cancel` have no gamepad button** in Godot 4.7 and 4.8 | the menu is browsed with the D-pad but nothing confirms | the session gives them A and B at run time (`gamepad_ui_buttons`) |
| On the web, `OS.get_locale()` is the browser's **first preferred language**, not its interface's | an English Chrome preferring French pages opens the game in French on "System language" | `TgcSystemLanguage`: `Intl` first, then the preferred languages |
| `keyboard_get_label_from_physical` headless or on the web | one error per key named | `TgcInputLabels.knows_keyboard_layout()` |
| **macOS gives a window leaving fullscreen its old position back**, after the animation | the window comes back off-centre | `TgcDisplaySettings._size_window` places it again 0.8 s later |
| The wait for an input read in `_unhandled_input` | the left click cannot be bound, the hovered button takes it | read it in `_input`, keep presses only |
| Default inputs read from the InputMap | "Reset" restores what an earlier instance remapped | read them from `ProjectSettings` (`input/<action>`); an undeclared action is snapshotted when the bindings are built |
| **Changing the window's mode or size draws a frame at once** (macOS) | at launch, the game shows for an instant without its main menu, half set up | the session applies the window last in `_ready()`, once the menu is built and open |
| A property set **after** `add_child` | `_ready()` has already read the player's files | set `TgcMenuSession.config` before `add_child` |
| **A menu closed on a page** | the page stays marked visible, and shows through the next modal shown alone | `close()` puts the menu back to its root, every page hidden; the modal hides them all |
| **A script that is not `@tool`, run in the editor** | "Attempt to call a method on a placeholder instance" | every add-on script is `@tool`; a game's page that is not is shown inert by the menu (`_inert_pages`) |
| **A control taking the focus in a viewport takes it from the whole window** | typing in the Inspector, the field loses the focus at each letter: the preview redraws, and the menu's first button takes it | in a preview, the menu gives the focus to nothing (`_focus()`), and the preview gives back any focus a page took |
| **An editor window the system does not draw** (hidden, behind another app) | `await RenderingServer.frame_post_draw` never returns, and the editor bench hangs | `_drawn()` waits five seconds at most, then forces a drawing (`RenderingServer.force_draw()`): the viewports render off screen |
| **The editor's first window after a headless import** | the preview's viewport photographs black | run the editor bench again; the checks hold either way |
| A page built before `setup()` | `_ready()` finds no session | the menu calls `setup(session)` **before** adding the page; the session does the same for the menu |
| The tree's root is pausable, but a bench parent may not be | a game under a `PROCESS_MODE_ALWAYS` bench node never pauses | the demo's `World` declares `process_mode = PAUSABLE` itself |
| A lambda captures locals **by value** | a signal counter stays at zero, and the check passes | count in an array |
| A fabricated click does not reach `_unhandled_input()` headless | a bench that "clicks" triggers nothing | play through public methods (`session.play()`, `page.assign()`) |

## Invariants

- **The add-on never reads nor writes a player file outside its four settings objects**, at
  the paths of the config.
- **A bench never reads nor writes the player's files**, and checks it (fingerprint in, out).
  The InputMap is global: a bench that remaps restores the defaults on its way out.
- **A file read from disk never crashes the game.**
- **No text on screen outside a catalogue**, and no catalogue with a hole: the bench checks
  the add-on's and the demo's, every key used, and that every add-on key starts with `TGC_`.
- **A check never recomputes what the code it checks computes**: expected values are written
  by hand.

## Where this stands

**1.3.0, tagged `v1.3.0` on 2026-11-25** (a pause menu for applications, the drop-down menu): merged into
`main` on 2026-11-16, checked (bench: 241 checks, editor bench: 13), installed into the
template (its bench: 52 checks) and into GrooveCraft. Then, on the branch `menu-left-and-veil` (2026-11-24, asked
for Airwolf Reborn): `horizontal_placement`, `vertical_placement`, `screen_margin` and `veil_opacity` (bench: 249 checks, editor
bench: 13), installed into Airwolf Reborn; then (2026-11-25) printable keys named by their
character ("^", "$") rather than `OS.get_keycode_string`'s English names (bench: 250 checks),
installed into Airwolf Reborn. Merged into `main` on 2026-11-25 (bench: 250 checks), installed
into the template (its bench: 52 checks), GrooveCraft (188), Hover Forge (398), Iron Man
Simulator (346), Hotte Shot (166) and Airwolf Reborn. Then, on the branch `release-1.3.0`
(2026-11-25): `plugin.cfg` at 1.3.0, the French documentation brought up to date (the
reference's new options, the store page's two new features), new store pictures (every
screenshot retaken, cropped to 16:9 without the window's edge; the menu placed on the left and
an application's drop-down menu, which `tools/capture.gd` now takes), `STORE.md` for 1.3.0.
Merged into `main` and tagged `v1.3.0` on 2026-11-25, released on GitHub with its zip
(`tgc_game_menu-1.3.0.zip`), installed into the template (its bench: 52 checks), Hover Forge
(398), Iron Man Simulator (346), Hotte Shot (166), GrooveCraft (188) and Airwolf Reborn (451).
Then (2026-11-27, branch `project-icon`) a new store icon, the same picture as the project's
`icon.svg` (which was still the template's placeholder): `screenshots/store_icon.svg` and its
256 px `store_icon.png`, then `store_thumbnail.png` and `store_title.png` taken again. Outside
`addons/`, so neither the `v1.3.0` zip nor the installed copies change. Still to do: the store
submission (`STORE.md`).

**1.4.0, branch `godot-4.8` merged into main (2026-12-16), not released**: Godot 4.8 (decided by the
author that day: the add-ons require 4.8, the fullscreen shortcut is kept and the menu follows
it). The session takes Godot 4.8's fullscreen shortcut over from the engine
(`fullscreen_shortcut`), the *Display* setting follows and saves it, and the shortcut is
remappable; key combinations (`t:4194309:a`) bound and named; keys declared by their label read
(bench: 288 checks, editor bench: 13; a real window checked by hand on macOS with a throwaway
scene: Alt+Enter changes the window and the setting follows). Installing 1.4.0 adds
`ui_toggle_fullscreen` last to each project's action list (its bench's `_check_bindings`). The scenes keep the 4.7 text form, **without UIDs**: the
`.uid` files are each project's own (`install-into.sh` does not copy them), so UIDs written into
the add-on's scenes would point nowhere in another project. `STORE.md` still describes 1.3.0; it
changes with the 1.4.0 release.
Then (2026-12-17, branch `portrait-games`, asked for Nova Cascade, a portrait match-3): window
sizes of a portrait game's own shape, and a *Controls* page that scrolls sideways on a narrow
screen (bench: 296 checks, editor bench: 13), installed into Nova Cascade (its portrait captures
checked by eye). Merged into `main` on 2026-12-17 (bench on `main`: 296 checks), installed into
the template (its own bench: 52 checks; its landscape Controls page checked by eye). Still
1.4.0, not released.

Before it, version **1.2.0** (editor preview) after **1.1.0** (saves) and **1.0.0**, the first: all
merged into `main`, tagged `v1.2.0` with a GitHub release, checked (bench: 220 checks, editor
bench: 13), installed back into the template (its own bench: 52 checks), documentation in
English and French. The repository is public; the store form, field by field, is in
`STORE.md` (the author submits it).
