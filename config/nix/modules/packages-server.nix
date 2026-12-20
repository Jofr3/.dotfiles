# Headless extras on top of packages-base.nix.
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Headless browser for the `chrome` MCP server in config/opencode.
    google-chrome
    htop
    tmux
  ];

  home-manager.users.jofre =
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
