---
name: herdr-app
description: Drive the person's Herdr window (spaces, tabs, panes, layouts, mods) with the herdr-app CLI, and manage the project's dev services (the Services panel, services.json). Use whenever the person asks to run, start, stop, restart, kill, check, view logs of, expose on Tailscale, edit, add or remove a project command that keeps running or takes a while: dev servers, running/installing an app on a device or emulator, watchers, package.json scripts, the dev environment, or any saved service (e.g. "start the dev server", "start the app on my android device", "stop the google ping", "restart dev", "turn on tailscale for the api", "change the dev command"). Also before running such a command in the background or killing a process that might be a Herdr service. Also for showing, opening or customizing something in Herdr.
---

# herdr-app: drive the person's window

Herdr shows spaces, tabs and panes. herdr-core (`hc`) runs their terminals
and keeps them alive when the window closes. Use `herdr-app` only to change
what the person sees. For starting, reading, messaging, waiting on or cleaning
up agents and programs, read `hc --skill` and use hc.
Your terminal address is `$HC_TERMINAL_ID`; it is not a pane ID.

## Inspect before acting

```sh
herdr-app ls          # spaces > tabs > terminals, including pane IDs
herdr-app status      # current layout, focus, overlays, zoom and file/mod errors
herdr-app commands    # available commands, arguments and descriptions
```

`ls` and `status` talk to the running window, not a new app. `commands`
prints the built-in command list even without an open window. Do not launch bare
`herdr-app` to inspect it: that opens or raises the window. Do not stop,
signal or restart the person's app or core. A window closing does not kill
its terminals.

`app.check_updates` checks for newer releases. Settings reports "Up to date"
only after a successful check; on failure, check the connection and retry.

## Show something when asked

New spaces and tabs are shown immediately: only create them when asked.
Pick an explicit, useful name for every new space and tab; don't rely on
default names. Use IDs from `ls` rather than guessing or acting on the wrong
focused pane.

```sh
herdr-app do space.new --name api --folder /path/to/api
herdr-app do tab.new --name "fix login" --argv '["claude"]' --task "Look at the login bug"
herdr-app do pane.split --direction right --pane p12
herdr-app do agent.focus --terminal t7
```

For a remote space:

```sh
herdr-app do space.new --name "remote api" --machine vps --folder /srv/api
```

The folder is on that machine; tabs and splits in the space stay there.
New-space keys and clicks follow the focused space's machine. Script commands
without `--machine` still use this computer; `--machine ''` explicitly chooses it.
The agent menu checks and starts agents in the remote Unix user's
login/interactive shell (sh, bash, zsh, dash, ksh or fish), including its
configured PATH. Other shells keep the sh launcher.
`terminal.open --folder /path --place down` starts the split in that folder,
including when `--argv` supplies a program. Without `--folder`, it follows the
focused terminal's folder.
`hc machine ls` lists machines. Use `hc run --on vps ...`, `hc exec --on vps ...`
and `hc file ... --on vps ...` for remote work, not your local file tools.

`do` accepts `--key value` arguments (JSON for arrays/objects) or one JSON
object. Unknown argument names fail and list valid names. Target IDs (`id`,
`pane`, `space`, `terminal`) must be strings; other non-null types fail before
the current-target default can apply. Null keeps its omitted-argument meaning.
Use `commands` to confirm the command's exact shape:

```sh
herdr-app do pane.split '{"direction":"right","pane":"p12"}'
```

`terminal.search` opens a find bar in the focused terminal. It searches that
terminal's screen and scrollback; Enter and Shift-Enter move between matches,
Escape closes the bar while its find field has focus, and each terminal keeps its own query (reopening selects it, so typing replaces it).
Clicking the terminal while the bar is open puts typing, including Escape, back in the program; the bar and its matches stay.

It prints the created IDs (for example `{ "pane": "...", "terminal": "..." }`)
or `{ "error": "..." }` and exits 1. Read the result, then inspect `ls` or
`status` to confirm. Commands invoked by an agent never open a missing-argument
dialog: supply all required arguments. A successful launch reply means the
terminal was created, not that its program started correctly. If it exits
with a nonzero code within two seconds, the window shows an error toast with
the exit code and last output lines.

A terminal started with hc opts into the window with `herdr.space=<id>`.
`herdr.tab=<id>` chooses its tab; without it, Herdr creates a tab in that space.
Unlabeled workers stay hidden. Do not add labels just to run a background
worker. Use app commands when the
user wants to see a new tab or split, hc for orchestration that need not change
the screen.

## Dev environment and services

The person's dev servers and long-running commands are **services**: the
ones in the Services panel. There are two kinds. **Saved services** are
stored in `~/.config/herdr-app/services.json`, keyed by project. **package.json
scripts** (id `pkg:<script>`, run as `npm run <script>`) the panel also
lists and runs without saving. Running any project command that keeps going
or takes a while counts: a dev server, `npm run <app>:android` to a device,
a watcher, an emulator. So does anything you would otherwise start with
`run_in_background` or watch with Monitor. Anything the person asks about one
goes through the `svc` helper. That includes start, stop, restart, status, logs, showing it,
Tailscale on/off, editing its command/name/port/nix setting, and adding or
removing one. "Start the dev environment", "stop the google ping", "restart
dev with --host", "expose the api on tailscale", "change the dev command to
bun run dev" and "is it running?" all mean this. A request about a running
server or long command (a ping, a watcher, a server) is most likely about
one of these, so run `$SVC status` before touching any process.

**First check that you are running inside the Herdr app window:**

```sh
SVC=~/.config/herdr-app/mods/services/svc
$SVC check     # exit 0: in Herdr (prints the space); exit 2: not in Herdr
```

Being inside a herdr-core terminal (`$HC_TERMINAL_ID` is set) is not enough.
`check` passes only when this terminal is shown in one of the app's spaces.
Trust `check` over your own guesses. **On a remote machine** (a remote space,
such as `remote`), `herdr-app` is not installed and `herdr-app ls` fails;
that does *not* mean you are outside Herdr. `svc check` handles that case:
it reads this terminal's `herdr.space` label and the config the services
panel mirrors to that machine. There, `svc` works the same (runs services on
that machine, sends edits back to the window). Only `show` and `dock` need
the window's own computer.

- **Not in Herdr** (`check` exits 2, or `svc` itself is missing): run the command the way you normally would, as a
  background shell command in the project folder. Use the Bash tool with
  `run_in_background`, which lets you read its output and stop or restart it.
  Get the command from `$SVC ls` if it works (it reads services.json for the
  current folder even outside Herdr). Otherwise use the project's usual dev
  script. If the project has a `flake.nix` and you aren't already in a nix
  shell, wrap it as `nix develop -c <command>`, as the panel does. Don't use
  `svc start`, `hc run` or `herdr-app do` in this case. Saved-config edits
  (`svc add/edit/rm`, `svc tailscale NAME on|off`) still work and are fine to
  use if the person asks to change the saved service.
- **In Herdr** (`check` exits 0): use `svc` for everything below. Don't run
  `npm run dev` or similar yourself, and don't use `herdr-app do tab.new` or a
  plain `hc run` for this.

```sh
# running services
$SVC status [NAME ...]             # state, exit code, terminal, port, URLs, tailscale
$SVC start [NAME ...]              # start (no names: all saved); already running → restarted
$SVC start NAME --args 'A B'       # with extra arguments for this run (npm scripts get `--`)
$SVC restart [NAME ...]            # restart (no names: the running ones; --args too)
$SVC stop [NAME ...]               # stop and close their terminals (no names: all)
$SVC logs NAME [--lines N]         # last N lines of output (default 80)
$SVC show NAME                     # peek its terminal over the tab in the window
$SVC dock NAME                     # keep its terminal as a tab in the window
$SVC tailscale NAME on|off         # expose/unexpose now and save it (--no-save: only now)

# saved services (services.json)
$SVC ls [--all]                    # saved services + package.json script names (--all: every project)
$SVC add --command CMD [--name N] [FIELDS]
$SVC edit NAME [--name NEW] [--command CMD] [FIELDS] [--restart]
$SVC rm NAME                       # stops it if running, then deletes it
# FIELDS: --nix auto|on|off  --port N  --ts-port N  --tailscale on|off   ('' clears a port)
```

NAME is a service's name (case-insensitive) or id. Output is JSON. Commands
that fail print `{"error": …}` and exit 1, and commands that need the window
exit 2 outside it. Read the result and report what matters: state, port, URL,
or the error.

**Never manage a service's process directly.** Don't `kill` or `pkill` it,
`hc interrupt` it, send it Ctrl-C, or edit its `hc` labels. Stopping the
program leaves its terminal open at "exited 143 · Enter closes", and the
panel keeps showing it as an active, failed service. `svc stop` removes the
whole terminal, along with its `tailscale serve`. A service found in the
`exited` state is cleaned up by `svc stop` too. Edit `services.json` only
through `svc add/edit/rm`.

How `svc` works: it does exactly what the panel's controls do. Services run
as `hc` terminals with the panel's `svc.*` labels and the panel's own run and
Tailscale scripts, and edits go to the same services.json. The panel
therefore shows everything right away, detects ports, and kills a space's
services when it closes.

- **Which project**: defaults to the space holding `$HC_TERMINAL_ID` and the
  git root of your current folder. If you are working on a different project
  than your cwd, pass `--space <id>` (from `herdr-app ls`; remote ids look
  like `remote/sp…`) and/or `--folder <path on that machine>`, or
  `--project <services.json key>` (`/path` locally, `machine:/path` remote).
- **Which command**: match the request against `$SVC ls`, both saved services
  and `package_json_scripts`. "Mercat del clot on android" is the
  `mercatdelclot:android` script. Look at the script's body or the project's
  helper scripts if you need to know which arguments it takes. Pass per-run
  arguments (a device id, a flag) with `--args`. Don't save them into the
  service unless the person wants them every time. Run prerequisite checks
  (e.g. `adb devices` to find the device) normally first. `svc` already wraps
  the command in `nix develop` when the project has a `flake.nix`, so don't
  add it yourself.
- **Which services**: if the project has one saved service, or the person
  said "everything", act on them all. If it has several and the request doesn't
  make clear which (for example `dev` vs `dev:android`), pick the obvious main
  dev one(s) and mention the others, or ask when it's truly ambiguous.
- **Edits**: `edit` saves right away. A running service keeps its old settings
  until restarted (the result says so in `note`). When the person changes the
  command, nix mode or port of a running service, pass `--restart` unless they
  said not to restart it. Changing only the name doesn't need a restart.
- **Tailscale**: `svc tailscale NAME on` exposes the service's port with
  `tailscale serve` (HTTPS on the same port, or `--ts-port`) and saves
  `tailscale: true`, so it is exposed automatically on every start. It needs
  a port: a fixed `--port` or one detected from the output. If the service
  isn't running, it is only saved. On failure, the result carries
  tailscale's error. For example, "Access denied" on a machine where the user
  isn't the Tailscale operator means the person must run
  `sudo tailscale set --operator=$USER` once. Pass that on; don't run sudo
  yourself. The status/start result gives the `https://…ts.net` URL.
- **A command that is neither saved nor a package.json script**: if it is
  clearly what the person asked for (they gave the command, or the project's
  docs name it), save it with `svc add --name <short name> --command '…'`,
  start it, and tell them it is now a saved service (`svc rm` removes it).
  If you would have to guess the command, ask first.
- **package.json scripts**: start, stop, restart, status, logs, show and dock
  work on them directly. `edit` or `tailscale` on one first saves it as a
  service (the result shows `saved_as_service`). `rm` only removes saved
  services.
- **Start results**: `start`/`restart` watch for up to 8 s (`--wait N` to
  change that) and print each service's state and detected port. They exit 1
  if one quit with an error. In that case, look at `$SVC logs NAME` and
  report it. Give the person the URL when there is one.

## Customize layouts, keys, or mods

First read `~/.config/herdr-app/AGENTS.md` (or `$HERDR_APP_HOME/AGENTS.md` if
set). It is the installed guide to settings, layouts, commands and mods.
Read the generated `.d.ts` files beside it for full API details; do not edit
those files or the generated guide. The app rewrites them on start.

- Home defaults to `~/.config/herdr-app`; `HERDR_APP_HOME` selects another.
- Mods live in `mods/<name>/` with `main.js` and optional `mod.json`.
  They are trusted JavaScript with command and network access.
  `"focusable": true` in `mod.json` lets `pane.go` move onto a copy; it receives
  `"focus"` from `nextCommand()` and focuses its own keyboard handle.
- Shipped mods belong to Herdr: duplicate with `mod.clone` before editing.
  Shipped layouts likewise use `layout.clone` for a personal copy.
  Discover required arguments with `herdr-app commands`.
- Save to reload. A broken save keeps the old version running and reports
  an error in `status`; a still-working screen is not proof the edit worked.
- Make only the requested change. Don't touch unrelated mods or settings.
- Use theme colors. Do not retain a mod's `cx` across callbacks; each
  callback receives its own. Native animations, not redraw timers, keep
  the window cheap to run. Root `on_size_change((size, cx) => …)` reports
  logical pixels after layout, including resizes without pointer movement.
  Optional `View.close(cx)` gets one bounded final call; start cleanup there,
  not in an earlier task. The installed guide explains its 250 ms quit budget
  and which cleanup commands go out before shutdown.

After every mod change:

```sh
herdr-app check ~/.config/herdr-app/mods/<name>
herdr-app status
herdr-app shot /tmp/mod.png   # then look at the picture
```

`check` loads the mod and renders it once. It exits nonzero with the exact
error. Never call a mod done without a passing check. Then confirm it is
shown correctly in the running window with `shot`; don't claim a visual
check you haven't made.

`herdr-app shot [file.png]` saves the window's last frame and prints its
absolute path (default: `herdr-shot.png` in your current folder). It is the
app's own rendering at full pixel size: terminals, images, overlays and
floats included, even when the window is covered or minimized. No screen
capture or permissions. It needs a running window that has drawn a frame;
`HERDR_APP_HOME` selects the window, as for `status`.

## Problems and safety

If Herdr misbehaves, `herdr-app feedback "<what happened>"` drafts a report.
The person reviews and sends it; it does not silently send feedback.

Never experiment with pointer/key automation on the person's real display.
When developing the app on Linux, its `scripts/sandbox` provides an isolated
home, core and display: `up`, `do`, `status`, `shot`, then `down` when done.
Never stop a server or session you didn't start.
