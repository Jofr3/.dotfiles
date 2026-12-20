# Desktop tower.  sudo nixos-rebuild switch -f . -A nixosConfigurations.nixos-pc
{ config, ... }:
{
  modules.nixos."hosts/nixos-pc" = {
    imports = with config.modules.nixos; [
      desktop
      amdgpu
      gaming
    ];

    networking.hostName = "nixos-pc";
    networking.hostId = "6707fc68";
  };
}
