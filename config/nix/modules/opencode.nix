{
  home-manager.users.jofre =
    { config, pkgs, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      home.packages = with pkgs; [
        opencode
      ];

      xdg.configFile.opencode.source = "${dotfiles}/config/opencode";
    };
}
