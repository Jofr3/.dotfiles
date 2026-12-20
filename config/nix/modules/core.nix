# Top-level dendritic module wiring. Everything else under modules/ writes into
# modules.<class>.<name> (currently nixos and homeManager) or top-level outputs
# such as nixosConfigurations (see ./hosts.nix) and rebuild (see ./rebuild.nix).
{ inputs, lib, ... }:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;

  addModuleInfo =
    class: name: module:
    if class == "generic" then
      module
    else
      # Function wrapper ensures submodules with shorthandOnlyDefinesConfig = true
      # (such as home-manager.users.<name>) accept this as a full module.
      { ... }:
      {
        _class = class;
        _file = "${toString ../default.nix}#modules.${lib.strings.escapeNixIdentifier class}.${lib.strings.escapeNixIdentifier name}";
        imports = [ module ];
      };
in
{
  options = {
    modules = lib.mkOption {
      type = lib.types.lazyAttrsOf (lib.types.lazyAttrsOf lib.types.deferredModule);
      default = { };
      apply = lib.mapAttrs (class: lib.mapAttrs (addModuleInfo class));
    };

    nixosConfigurations = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.raw;
      default = { };
    };

    rebuild = lib.mkOption {
      type = lib.types.package;
    };

    fmt = lib.mkOption {
      type = lib.types.package;
    };
  };

  config.fmt = pkgs.writeShellApplication {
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

      mapfile -t files < <(fd -e nix . "$dir/modules")
      exec nixfmt "$@" "$dir/default.nix" "''${files[@]}"
    '';
  };
}
