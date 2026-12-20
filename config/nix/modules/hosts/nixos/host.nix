# Personal laptop.  sudo nixos-rebuild switch -f . -A nixosConfigurations.nixos
{ config, ... }:
{
  modules.nixos."hosts/nixos" = {
    imports = with config.modules.nixos; [
      desktop
      nvidia
    ];

    networking.hostName = "nixos";
    networking.hostId = "9f0dfe7d";
  };
}
