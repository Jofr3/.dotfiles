# Packages not tied to a feature file. GUI applications live in
# packages-desktop.nix, headless extras in packages-server.nix.
{ pkgs, ... }:
{
  # Minimal system-wide set; everything user-facing goes through Home Manager.
  environment.systemPackages = [ pkgs.vim ];

  home-manager.users.jofre =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        # cli tools
        claude-code
        eza
        fastfetch
        fd
        jq
        lsof
        ripgrep
        rsync
        unzip
        wget
        onefetch

        # development tools
        bun
        gcc
        gnumake
        ninja
        sshpass

        # languages & runtimes
        go
        lua
        luajitPackages.luarocks
        sqlcmd
        mysql84
        nodejs_22
        rustup
        sqlite
        zig
        php
        python315
      ];
    };
}
