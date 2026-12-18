# Fonts on every machine, headless ones included, so screenshots taken by
# agent-browser / headless Chromium render system font stacks (serif, sans,
# monospace, emoji) the way a real device would. Without them fontconfig
# falls back to a single sans for everything.
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      fonts.packages = with pkgs; [
        noto-fonts
        noto-fonts-color-emoji
        liberation_ttf
        dejavu_fonts
      ];
      fonts.fontconfig.defaultFonts = {
        serif = [ "Noto Serif" ];
        sansSerif = [ "Noto Sans" ];
        monospace = [ "DejaVu Sans Mono" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
}
