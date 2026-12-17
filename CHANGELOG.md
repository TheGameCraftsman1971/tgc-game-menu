# Changelog

## 1.4.0 — unreleased

- **Requires Godot 4.8.** The project and the documentation move to 4.8-stable.
- **Godot 4.8's fullscreen shortcut is kept in step** (`fullscreen_shortcut`, on by default):
  Alt+Enter, and Ctrl+Cmd+F on macOS, used to change the window behind the menu's back — the
  *Display* page then showed a wrong mode, and the mode was not saved. The session now takes
  the shortcut over from the engine (`Window.fullscreen_shortcut_enabled`), switches the
  *Display* setting (fullscreen, then back to the mode it came from), which applies and saves
  as any change. The shortcut is remappable on the *Controls* page, after the game's actions
  (*Fullscreen*, in the four languages). A project that turns the shortcut off keeps it off.
- **Key combinations**: a key can be bound with the modifiers held with it (Alt+Enter,
  Ctrl+Shift+S), and is named so ("Option+Enter" on a Mac). In the file, `t:4194309:a`; the
  letters `a` Alt, `c` Ctrl, `m` Meta, `s` Shift. Files written by 1.3 read back unchanged.
  On the *Controls* page, a modifier pressed first waits: released alone, it is bound alone.
  One limit, Godot's: an action bound to `W` alone also fires when Shift is held, so a game
  that binds both `W` and `Shift+W` gets both actions on `Shift+W`.
- The session **takes the shortcut over; it does not watch the window**: a mode changed by the
  system (the title bar's buttons, a double click) is still unseen by the *Display* page, as in
  1.3.
- **Keys declared by their label** (as the engine declares its own actions) are read as the
  key at that place on a US keyboard, instead of being dropped.
- **Portrait games** (a declared viewport taller than wide, a phone game played on a
  computer): the *Display* page offers window sizes of the game's own shape, as tall as the
  screen allows, instead of the screen's landscape shape, which left the game a strip in the
  middle. A portrait window may be narrower than 640 pixels. Landscape games are offered
  exactly what they were.
- **The *Controls* page fits a narrow screen**: when its table is wider than the screen, it
  takes the width there is and scrolls sideways, header and rows together, following the
  focus. It used to run off both edges.

## 1.3.0 — 2026-11-25

- **Printable keys named by their character**: the Controls page and a game's help said
  "AsciiCircum" and "Dollar" for the ^ and $ of a French keyboard (`OS.get_keycode_string`'s
  English names); they now say "^" and "$" — any key that prints, as it is engraved.
- **A pause menu for applications**, not only games: `pause_title` gives the pause menu a
  title of its own (the application's name, for a menu behind a button), `show_new_game`
  and `show_main_menu_button` hide *New game* and *Main menu*. With `start_on_main_menu`
  off, a metronome, a tool or an editor opens straight on its screen, and its menu keeps
  only *Resume*, *Settings* and *Quit*. `wording` set to `APPLICATION` makes *Quit game*
  say *Quit*, and its question *Quit?*, in the four languages.
- **A drop-down menu**: `presentation` set to `DROP_DOWN` hangs the menu under a button of
  the game (`TgcGameMenu.drop_from()`), unrolls it from it and rolls it back into it
  (`drop_down_seconds`), over a lighter veil a click on which closes the menu. Each level —
  the root, *Settings*, a page — takes the place of the one before and morphs from its
  shape, going down as going up. `TgcMenuSession.toggle_menu()` is a menu button's gesture: open, or close whatever
  the menu shows. The defaults change nothing.
- **The menu where the game wants it**: `horizontal_placement` (left, centre, right) and
  `vertical_placement` (top, centre, bottom) stand the root, *Settings* and the pages
  anywhere on the screen, `screen_margin` from the edges they touch, leaving the rest to the
  scene the game shows behind its menu. A confirmation stays in the middle. The
  `presentation` that was `CENTRED` is now called `ON_SCREEN` (same value: saved configs
  are unchanged), its placement in the middle by default.
- **No stray first picture**: the session applies the window's settings once the menu is
  built and open. Maximising or resizing the window draws a frame at once, which showed the
  game without its main menu (the game's scene, not yet set up for it) on macOS.
- **The veil's darkness is the game's**: `veil_opacity` (0.62 by default, as before). A
  drop-down menu lays half of it (0.31, was 0.3).

## 1.2.0 — 2026-10-13

- **A live preview of the menu in the editor**: `TgcMenuPreview`, with a config, a theme to
  try, a screen (main menu, pause menu, Settings, a page, Save, Load, a confirmation, a
  notification), a language, made-up saves and a background. A theme edit shows at once; a
  config edit redraws it. It touches nothing: no file, no input action, no language but its
  own translation domain. The page and the language are picked from lists (the config's
  pages, the languages the add-on or the game speaks); the page shows only for the screen
  that needs it. A redraw never takes the focus from the editor's field being typed in.
- The documentation in French: `README.fr.md`, beside each `README.md`.
- Every script of the add-on is a tool script, and does nothing in the editor unless a preview
  drives it. A game's page is drawn live if its script is a tool, as its scene draws it
  otherwise.

## 1.1.0 — 2026-10-13

- Saving and loading, off by default (`enable_saves`): **Save** and **Load** pages at the
  root, a number of regular and quick slots, quick save and quick load on remappable
  shortcuts (F5, F9, added to the Controls page), optional **Delete** (`allow_delete_saves`),
  a short message on screen after a shortcut. The game does the saving through a
  `TgcSaveProvider` it hands to the session; the menu never knows how.
- Loading over a game at risk — from the Load page or with the quick load —, overwriting a
  save and deleting one ask first. The quick load's question freezes the game under the modal
  alone; "Cancel" lets it go on.
- `progress_at_risk` is kept by the session: false after a save or a load, true again as
  soon as the game runs.

## 1.0.0 — 2026-10-13

First version, extracted from the TheGameCraftsman Godot project template, where the menu,
the settings and the remappable controls had been written and checked first.

- `TgcMenuSession`: the pause, the main menu and the pause menu, the player's settings.
- `TgcMenuConfig`: everything a game decides, in one resource.
- A Settings sub-menu with the pages: General (language), Display, Sound (one slider per
  bus), Controls (keyboard and mouse, gamepad), and the game's own pages (`TgcMenuPage`).
  Going back climbs one level at a time and gives the focus back to the button left.
- Confirmations before "New game", "Main menu" and "Quit" abandon a game in progress: a
  modal with the focus on "Cancel", trapped there; `confirm_progress_loss` in the config,
  `progress_at_risk` on the session for a game that has just saved. "Quit" asks from the
  main menu too (`confirm_quit`), without the line about what would be lost.
- Catalogue in English, French, German and Spanish; the languages offered are the game's.
