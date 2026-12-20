{
  home-manager.users.jofre =
    { config, pkgs, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      home.packages = [ pkgs.yazi ];

      xdg.configFile.yazi.source = "${dotfiles}/config/yazi";
    };
}
