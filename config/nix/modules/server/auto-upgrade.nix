# Rebuild from the local checkout on a schedule, against the committed
# .tack/pins.lock.json -- pins are bumped by hand, not by the timer. Requires
# the dotfiles repo to be present at this path; set enable = false to opt out.
{
  modules.nixos.server =
    { config, ... }:
    {
      system.autoUpgrade = {
        enable = true;
        upgrade = false;
        flags = [
          "--file"
          "/home/jofre/.dotfiles/config/nix"
          "--attr"
          "nixosConfigurations.${config.networking.hostName}"
        ];
        dates = "weekly";
        randomizedDelaySec = "45min";
        allowReboot = false;
      };
    };
}
