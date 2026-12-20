# Headless home server.  sudo nixos-rebuild switch -f . -A nixosConfigurations.nixos-remote
{ config, ... }:
{
  modules.nixos."hosts/nixos-remote" = {
    imports = with config.modules.nixos; [ server ];

    networking.hostName = "nixos-remote";
    networking.hostId = "4b1c9a2e";
  };
}
