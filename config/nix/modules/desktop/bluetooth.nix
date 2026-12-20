{
  modules.nixos.desktop.hardware.bluetooth.enable = true;

  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.overskride ];
    };
}
