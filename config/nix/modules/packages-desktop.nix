# GUI applications not tied to a feature file, on top of packages-base.nix.
{
  home-manager.users.jofre =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        # editors
        vscode

        # apps
        dbeaver-bin
        gnome-calculator
        # gnome-text-editor
        libreoffice
        nautilus
        thunderbird
        wdisplays
        zathura
        pinta
        bitwarden-desktop
      ];
    };
}
