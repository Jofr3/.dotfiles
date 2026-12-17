# Idle handling for the work laptop: monitors off after 5 minutes, locked
# after 10, and locked before suspend. Any input turns the monitors back on.
# Only nixos-lsw imports this; the other desktops never go idle on their own.
{
  flake.modules.nixos."hosts/nixos-lsw" =
    { lib, pkgs, ... }:
    let
      niri = lib.getExe pkgs.niri;
      lock = "${lib.getExe pkgs.swaylock} -f -c 000000";
    in
    {
      # swaylock authenticates through PAM.
      security.pam.services.swaylock = { };

      home-manager.users.jofre.wayland.windowManager.niri.settings._children = [
        {
          spawn-at-startup._args = [
            (lib.getExe pkgs.swayidle)
            "-w"
            "timeout"
            "300"
            "${niri} msg action power-off-monitors"
            "resume"
            "${niri} msg action power-on-monitors"
            "timeout"
            "600"
            lock
            "before-sleep"
            lock
          ];
        }
      ];
    };
}
