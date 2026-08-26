# gnome-docker-manager

GNOME Shell extension written in GJS, targeting GNOME 45-50.

## Commands

- `make test` — unit tests (`node --test`, they cover `src/containerUtils.js` only)
- `make install` — symlink the repo into `~/.local/share/gnome-shell/extensions/`
- `make schemas` — recompile `schemas/gschemas.compiled` (gitignored, required at runtime)

## Running a change in the live shell

The session is Wayland, so `Alt+F2 r` does not exist and logging out is the only
plain way to reload extension code. `gnome-shell --nested` was removed in 50, and
launching `gnome-shell --wayland` from a terminal tries to take over the session
instead of nesting.

`Main.extensionManager.reloadExtension()` does **not** pick up edited code: ESM
modules stay in the import cache, so disable/enable alone keeps running the old
module.

To reload without logging out:

1. Ask the user to open Looking Glass (`Alt+F2` -> `lg`) and run
   `global.context.unsafe_mode = true` in the Evaluator — `Eval` is refused
   otherwise, and only the user can enable it.
2. Drive the shell with
   `gdbus call --session --dest org.gnome.Shell --object-path /org/gnome/Shell --method org.gnome.Shell.Eval "<js>"`.
3. Import the edited module with a cache-busting query
   (`import('file:///abs/path/src/menu.js?v=' + Date.now())`), copy its prototype
   properties onto the live class, then call `disableExtension` + `enableExtension`.
   The disable/enable is mandatory: without it the signal handlers connected by
   the previous build stay alive and keep running the old logic, which makes the
   patched code look broken.
4. Restore `global.context.unsafe_mode = false` when finished.

Extension output goes to the journal: `journalctl --user -b -o cat | grep -i docker`.

## GNOME 50 API notes

- `event.get_source()` returns `null` inside `button-press-event` handlers.
  Use `global.stage.get_event_actor(event)` to find the actor that was pressed.
