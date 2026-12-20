# Desktop tower.  sudo nixos-rebuild switch -f . -A nixosConfigurations.desktop
{
  config,
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")

    # Core / CLI
    ../modules/antigravity.nix
    ../modules/bash.nix
    ../modules/boot.nix
    ../modules/codex.nix
    ../modules/docker.nix
    ../modules/fish.nix
    ../modules/fonts.nix
    ../modules/fzf.nix
    ../modules/git.nix
    ../modules/home-manager.nix
    ../modules/locale.nix
    ../modules/nix-ld.nix
    ../modules/nix.nix
    ../modules/nvim.nix
    ../modules/oomd.nix
    ../modules/opencode.nix
    ../modules/packages-base.nix
    ../modules/secrets.nix
    ../modules/sftp.nix
    ../modules/ssh.nix
    ../modules/state-version.nix
    ../modules/tack.nix
    ../modules/tailscale.nix
    ../modules/user.nix
    ../modules/yazi.nix
    ../modules/zram.nix

    # Desktop
    ../modules/app-launcher.nix
    ../modules/audio.nix
    ../modules/bluetooth.nix
    ../modules/browsers.nix
    ../modules/command-launcher.nix
    ../modules/display-manager.nix
    ../modules/dot.nix
    ../modules/emacs.nix
    ../modules/fonts-desktop.nix
    ../modules/herdr-app.nix
    ../modules/mime.nix
    ../modules/networkmanager.nix
    ../modules/niri.nix
    ../modules/noctalia.nix
    ../modules/packages-desktop.nix
    ../modules/playwright.nix
    ../modules/screenshot-satty.nix
    ../modules/serial.nix
    ../modules/stylix.nix
    ../modules/terminals.nix
    ../modules/time-tracker.nix
    ../modules/usb.nix
    ../modules/vpn.nix
    ../modules/wayland.nix
    ../modules/website-usage-limiter.nix
    ../modules/wlsunset.nix
    ../modules/wooting.nix
    ../modules/ydotool.nix

    # Gaming
    ../modules/i3.nix
    ../modules/steam.nix

    # Hardware
    ../modules/amdgpu.nix
  ];

  networking.hostName = "desktop";
  networking.hostId = "6707fc68";

  # Hardware configuration (`nixos-generate-config --show-hardware-config`).
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "ahci"
    "usb_storage"
    "usbhid"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/07e40abd-e2d1-4440-8892-f80222e11a93";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/9693-850B";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/3036f1a9-7ece-49af-9a6f-f73d15e6d4d1"; }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
