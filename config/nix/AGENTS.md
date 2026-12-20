# config/nix — NixOS + Home Manager

Configuration for four machines: `laptop` (personal laptop, nvidia), `work`
(work laptop, intel), `desktop` (desktop, amdgpu) and `server` (headless
home server). Inputs are pinned with [tack](https://docs.manic.systems/tack)
(no flakes). Read this before editing.

Rebuild: `nix run -f . rebuild -- <host>` (see `default.nix`; on a fresh clone
it restores the age key first), `nr` (fish alias), or
`sudo nixos-rebuild switch -f . -A nixosConfigurations.<host>`.

## Rules

1. **All feature and hardware modules live flat in `modules/`.** Each file is a
   plain NixOS module owning one feature (fish, tailscale, niri, nvidia, ...).
   Because Home Manager runs as a NixOS module (`modules/home-manager.nix`), a
   feature file can configure both NixOS options and `home-manager.users.jofre`
   in the same file.

2. **One file per machine in `hosts/`.** Each `hosts/<hostname>.nix` explicitly
   imports the modules that machine uses, and holds that machine's hostname,
   `hostId`, hardware configuration (`nixos-generate-config`), and any
   single-host settings.

3. **Auto-discovered hosts.** `default.nix` turns every `hosts/<name>.nix` file
   (except files prefixed with `_`) into `nixosConfigurations.<name>`. Nothing
   else needs to be registered anywhere.

## Layout

```
.tack/
  pins.toml                 declarative input pins (replaces flake inputs)
  pins.lock.json            locked revisions and hashes
  default.nix               tack-managed resolver (`import ./.tack`)
default.nix                 loads ./.tack, builds `nixosConfigurations.<host>` from `hosts/*.nix`, provides `rebuild` and `fmt`
hosts/
  laptop.nix                personal laptop (desktop + nvidia + tailscale chrome debug)
  work.nix                  work laptop (desktop + intel-graphics + idle + low-RAM build limits)
  desktop.nix               desktop tower (desktop + amdgpu + i3/steam gaming)
  server.nix                headless home server (CLI + server modules + static networking)
modules/                    flat directory of plain NixOS modules (one feature per file)
theme/  secrets/  other/
```

## Managing pins with tack

Inputs live in `.tack/pins.toml` and are locked in `.tack/pins.lock.json`.
Upstream flake repos (such as `home-manager`, `stylix`) are
evaluated natively by `.tack/default.nix`.

- `tack look` / `tack look -v nixpkgs` — inspect available updates and commit logs
- `tack update [pin]` — update all pins (skipping `frozen` ones) or a single pin
- `tack undo` / `tack redo` — step backward/forward through pin history
- `tack tree` — inspect locked pins and their transitive inputs
- `tack dedup` — find duplicate transitive inputs across pins

## Recipes

**Add a package.** If a feature file exists for it, put it there
(`docker-compose` lives in `modules/docker.nix`). Otherwise
`modules/packages-base.nix` for every machine, `modules/packages-desktop.nix`
for GUI apps, `modules/packages-server.nix` for headless extras.

**Add a feature.** Create `modules/<feature>.nix` and add `../modules/<feature>.nix`
to `imports` in each machine file under `hosts/` that should enable it. Template:

```nix
{ inputs, pkgs, ... }:           # only request the arguments you use
{
  programs.foo.enable = true;

  home-manager.users.jofre =
    { config, pkgs, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      home.packages = [ pkgs.foo-cli ];
      xdg.configFile.foo.source = "${dotfiles}/config/foo";   # live symlink into the repo
    };
}
```

Both halves are optional; a file can be NixOS-only or Home Manager-only.
Tack inputs are passed via `specialArgs` in `default.nix`.

**Add a host.** Create `hosts/<hostname>.nix` importing the modules you want
from `../modules/`, setting `networking.hostName` and `networking.hostId`, and
inlining the body of `nixos-generate-config --show-hardware-config` (including
`(modulesPath + "/installer/scan/not-detected.nix")` in `imports`).

**Link a config directory from the repo.** Put the symlink in the program's
own feature file (for example `modules/nvim.nix`, `modules/yazi.nix`,
`modules/opencode.nix`, `modules/herdr-app.nix`), using
`config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles"`.

**Secrets.** `modules/secrets.nix`, plain age, no sops. One file per secret,
`secrets/<NAME>.age`, encrypted to the age key in `~/.config/age/key.txt`.
That key is committed passphrase-encrypted as `secrets/age-key.age` and
restored by `nix run -f . rebuild` (the sudo password is tried first, then a
separate prompt). Home Manager activation decrypts every secret to
`~/.local/state/secrets/<NAME>`. Add or change one with `secret-edit NAME`,
then `git add` it; list it in `environmentSecrets` to export it in fish.
After changing the passphrase, re-run
`age -p -o secrets/age-key.age ~/.config/age/key.txt`.

## Before rebuilding

1. Evaluate every host, not just the one you are on:
   ```
   for h in laptop work desktop server; do
     nix eval --raw -f . nixosConfigurations.$h.config.system.build.toplevel.drvPath && echo
   done
   ```
2. Format Nix files: `nix run -f . fmt`.
3. `git add` any new files (including `.tack/` changes) before committing.

For a refactor that should change nothing, record the drvPaths from step 1
before starting and compare afterwards. If they differ, `nix run -f .
inputs.nixpkgs.legacyPackages.x86_64-linux.nix-diff -- old.drv new.drv` shows
why. Package lists are concatenated in import order, so reordering imports
reorders `environment.systemPackages` and `home.packages`; that rehashes the
buildEnv derivations but does not change their content. Building both toplevels
and running `nix store diff-closures old new` (or `nvd diff`) is the definitive
check.

## Gaming profile

`hosts/desktop.nix` imports `../modules/i3.nix` and `../modules/steam.nix` in
addition to the desktop modules and `../modules/amdgpu.nix`. Rebuild with
`nix run -f . rebuild -- desktop`, then log out and select the i3 X11 session
(`none+i3`) in Ly. Niri remains available. This is a login session, not a
separate host or boot specialisation.

The profile installs Steam, enables its required 32-bit graphics support,
and uses i3 without Picom. AMD X11 TearFree buffering is explicitly disabled;
tearing is an intentional tradeoff. It does not change the kernel, force a
Proton version, or set game-specific environment variables.

Keybindings use Super: Return opens an X terminal, D opens dmenu, S opens
Steam, O launches Overwatch (Steam app 2357570), F toggles fullscreen,
Shift+Q closes the focused window, and 1–5 switch workspaces (add Shift to
move a window). Shift+X locks; Shift+E asks before logging out.

Install Overwatch in Steam and use Steam Play/Proton. Start with fullscreen,
VSync off, and low graphics settings; tune the game's FPS cap against actual
frame times and GPU load. These game settings are manual. No refresh rate
is hard-coded: run `xrandr` in i3 to list the connected outputs and supported
modes, then select a mode with `xrandr --output <output> --mode <resolution>
--rate <reported-rate>`. Verify 540 Hz is actually offered before selecting
it. The monitor/GPU combination still determines the available modes.

## Gotchas

- Untracked `.nix` files under `hosts/` are immediately picked up by
  `default.nix`; remember to `git add` them before committing, or prefix
  work-in-progress host files with `_` to skip them.
- Modules under `modules/` are only evaluated if a host imports them.
- Do not edit `.tack/default.nix` (it is managed by tack and updated
  automatically); `nix run -f . fmt` intentionally skips `.tack/`.
- Tailscale enrolment (`sudo tailscale up`) and the initial user password are
  manual, once per machine; see the comments in `modules/tailscale.nix` and
  `modules/user.nix`.
