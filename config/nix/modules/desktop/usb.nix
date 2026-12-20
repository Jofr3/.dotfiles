# Removable media: automounting for nautilus & co.
{
  modules.nixos.desktop = {
    services.gvfs.enable = true;
    services.udisks2.enable = true;
    hardware.usb-modeswitch.enable = true;
  };
}
