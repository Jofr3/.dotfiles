# Work laptop.  sudo nixos-rebuild switch -f . -A nixosConfigurations.work
{
  config,
  lib,
  pkgs,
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
    ../modules/idle.nix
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

    # Hardware
    ../modules/intel-graphics.nix
  ];

  networking.hostName = "work";
  networking.hostId = "27e15669";

  # 8 GB of RAM: limit parallel local builds so a rebuild doesn't push the
  # desktop into swap (default is 8 jobs x all cores).
  nix.settings = {
    max-jobs = 2;
    cores = 4;
  };

  # Hardware configuration (`nixos-generate-config --show-hardware-config`,
  # plus hand-written swap, audio and firmware bits).
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "nvme"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  # ES8336 codec - use legacy HDA driver instead of SOF (workaround for Huawei laptops)
  boot.kernelParams = [ "snd_intel_dspcfg.dsp_driver=1" ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/065acd1d-16a3-486f-85ce-521e4f777e90";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/5F70-9D3B";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  # 8 GiB swap file — prevents OOM crashes during memory-heavy Android/Gradle
  # builds on this 8 GB laptop. NixOS creates and enables /swapfile on rebuild.
  swapDevices = [
    {
      device = "/swapfile";
      size = 8 * 1024; # MiB = 8 GiB
    }
  ];

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # Intel SOF firmware for Tiger Lake audio
  hardware.firmware = [ pkgs.sof-firmware ];
}
