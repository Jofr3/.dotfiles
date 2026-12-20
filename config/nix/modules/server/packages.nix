# Headless extras on top of ../base/packages.nix.
{
  flake.modules.nixos.server =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # Headless browser for the `chrome` MCP server in config/opencode.
        google-chrome
        htop
        tmux
      ];
    };

  flake.modules.homeManager.server =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        dnsutils
        iotop
        ncdu
        tcpdump
        tree-sitter
      ];
    };
}
