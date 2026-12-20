# Wayland session plumbing shared by any compositor.
{
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  users.users.jofre.extraGroups = [
    "video"
    "input"
    "render"
  ];

  home-manager.users.jofre =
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
