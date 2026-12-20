# Personal laptop.  sudo nixos-rebuild switch -f . -A nixosConfigurations.laptop
{
  config,
  lib,
  modulesPath,
  ...
}:
let
  ts = lib.getExe config.services.tailscale.package;
in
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

    # Hardware
    ../modules/nvidia.nix
  ];

  networking.hostName = "laptop";
  networking.hostId = "9f0dfe7d";

  # Makes chrome-jofre's DevTools port (127.0.0.1:9222, see modules/browsers.nix)
  # reachable at <laptop-tailnet-ip>:9222 over the tailnet only, so agents on
  # other machines (the `chrome-laptop` MCP server in config/opencode) can drive
  # the everyday browser. tailscaled forwards the traffic itself, so no firewall
  # port is opened.
  #
  # The port has no auth: any device on the tailnet gets full control of the
  # logged-in browser. Laptop only, for that reason.
  #
  # Tailscale persists serve settings itself; ExecStop clears the forward when
  # the unit stops or this service is removed.
  systemd.services.tailscale-serve-chrome-debug = {
    description = "Expose Chrome DevTools port 9222 on the tailnet";
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${ts} serve --bg --tcp 9222 tcp://127.0.0.1:9222";
      ExecStop = "${ts} serve --tcp 9222 off";
    };
  };

  # Hardware configuration (`nixos-generate-config --show-hardware-config`).
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usb_storage"
    "sd_mod"
    "sdhci_pci"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/7332f437-cfe0-4532-ab9b-faf048cdfa8a";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/D2E0-2FC6";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [ ];

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
