{
  modules.homeManager.desktop =
    { config, pkgs, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      home.packages = [ pkgs.herdr-desktop ];

      xdg.configFile.herdr-app.source = "${dotfiles}/config/herdr-app";
    };
}
