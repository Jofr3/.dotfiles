let
  inputs = import ./.tack;
  inherit (inputs.nixpkgs) lib;
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;

  # Every `hosts/<name>.nix` file (except those prefixed with `_`) becomes
  # `nixosConfigurations.<name>`.
  hostFiles = lib.filterAttrs (
    name: type: type == "regular" && lib.hasSuffix ".nix" name && !lib.hasPrefix "_" name
  ) (builtins.readDir ./hosts);

  nixosConfigurations = lib.mapAttrs' (
    file: _:
    lib.nameValuePair (lib.removeSuffix ".nix" file) (
      lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [ (./hosts + "/${file}") ];
      }
    )
  ) hostFiles;
in
{
  inherit inputs nixosConfigurations;

  # `nix run -f . rebuild [-- <host> [nixos-rebuild args...]]`, also behind the `nr` alias.
  # On a fresh clone it restores the age key from secrets/age-key.age,
  # trying the sudo password first and asking for a separate one if that fails,
  # so a new machine needs nothing but the repo and a password.
  rebuild = pkgs.writeShellApplication {
    name = "rebuild";
    runtimeInputs = [ pkgs.age ];
    text = ''
      host=''${1:-$(uname -n)}
      shift || true
      dir=''${NIX_CONFIG_DIR:-''${FLAKE:-$HOME/.dotfiles/config/nix}}
      key="$HOME/.config/age/key.txt"
      restored=

      decrypt() {
        AGE_PASSPHRASE="$1" age -d -j batchpass ${./secrets/age-key.age} 2>/dev/null
      }

      if [ ! -s "$key" ]; then
        read -rsp "Password: " pw </dev/tty
        echo
        printf '%s\n' "$pw" | sudo -S -p "" -v 2>/dev/null || true
        if ! identity=$(decrypt "$pw"); then
          read -rsp "Secrets password: " pw </dev/tty
          echo
          identity=$(decrypt "$pw") || { echo "wrong secrets password" >&2; exit 1; }
        fi
        unset pw
        mkdir -p "$(dirname "$key")"
        (umask 077 && printf '%s\n' "$identity" >"$key")
        unset identity
        echo "restored $key"
        restored=1
      fi

      sudo nixos-rebuild switch --file "$dir" --attr "nixosConfigurations.$host" "$@"

      # An unchanged generation does not re-run Home Manager activation,
      # so decrypt the secrets with the key that was just restored.
      if [ -n "$restored" ]; then
        sudo systemctl restart "home-manager-$USER.service"
      fi
    '';
  };

  fmt = pkgs.writeShellApplication {
    name = "fmt";
    runtimeInputs = [
      pkgs.fd
      pkgs.nixfmt
    ];
    text = ''
      if [ -f default.nix ] && [ -d modules ]; then
        dir="."
      else
        dir=''${NIX_CONFIG_DIR:-$HOME/.dotfiles/config/nix}
      fi

      mapfile -t files < <(fd -e nix . "$dir/modules" "$dir/hosts")
      exec nixfmt "$@" "$dir/default.nix" "''${files[@]}"
    '';
  };
}
