# Headless home server.  sudo nixos-rebuild switch -f . -A nixosConfigurations.server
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

    # Server
    ../modules/auto-upgrade.nix
    ../modules/console.nix
    ../modules/firewall.nix
    ../modules/gc.nix
    ../modules/journald.nix
    ../modules/no-sleep.nix
    ../modules/openssh.nix
    ../modules/packages-server.nix
  ];

  # Only link opencode config; the package is not installed on server.
  home-manager.users.jofre =
    { config, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      xdg.configFile.opencode.source = "${dotfiles}/config/opencode";
    };

  # Static addressing. The box hands out its own services on this address, so it
  # must not move when the router's lease table does. Reserve 192.168.1.138 on
  # the router too, or exclude it from the DHCP pool.
  networking = {
    hostName = "server";
    hostId = "4b1c9a2e";
    useDHCP = false;

    interfaces.enp0s31f6 = {
      useDHCP = false;
      ipv4.addresses = [
        {
          address = "192.168.1.138";
          prefixLength = 24;
        }
      ];
    };

    defaultGateway = {
      address = "192.168.1.1";
      interface = "enp0s31f6";
    };

    # DHCP used to supply these; with DHCP off they have to be declared.
    nameservers = [
      "45.15.139.151"
      "45.15.139.152"
      "1.1.1.1"
    ];
  };

  # Hardware configuration (`nixos-generate-config --show-hardware-config`).
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/66d8d0e2-a0e8-4058-bab1-83c0716b6aa5";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/B9FD-C8EC";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/58865a6b-1cb9-4ef6-89d8-dd23cd9b82ca"; }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
