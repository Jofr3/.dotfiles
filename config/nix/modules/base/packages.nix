# Packages not tied to a feature file. GUI applications live in
# ../desktop/packages.nix, headless extras in ../server/packages.nix.
{
  # Minimal system-wide set; everything user-facing goes through Home Manager.
  modules.nixos.base =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.vim ];
    };

  modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        # cli tools
        claude-code
        direnv
        eza
        fastfetch
        fd
        jq
        lsof
        ripgrep
        rsync
        tmux
        unzip
        wget
        jujutsu
        yazi
        onefetch

        # editors
        neovim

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
