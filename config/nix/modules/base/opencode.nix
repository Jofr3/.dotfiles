{
  modules.homeManager.base =
    { config, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      xdg.configFile.opencode.source = "${dotfiles}/config/opencode";
    };

  modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        opencode
      ];
    };
}
