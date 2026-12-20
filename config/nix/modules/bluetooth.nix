{
  hardware.bluetooth.enable = true;

  home-manager.users.jofre =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.overskride ];
    };
}
