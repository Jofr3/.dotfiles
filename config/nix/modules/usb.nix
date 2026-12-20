# Removable media: automounting for nautilus & co.
{
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  hardware.usb-modeswitch.enable = true;
}
