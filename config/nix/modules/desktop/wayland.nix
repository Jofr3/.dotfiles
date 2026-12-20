# Wayland session plumbing shared by any compositor.
{
  modules.nixos.desktop = {
    environment.sessionVariables.NIXOS_OZONE_WL = "1";
    users.users.jofre.extraGroups = [
      "video"
      "input"
      "render"
    ];
  };

  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        cliphist
        wl-clipboard
        wl-color-picker
        wtype
      ];
    };
}
