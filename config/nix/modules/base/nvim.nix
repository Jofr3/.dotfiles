{
  modules.homeManager.base =
    { config, pkgs, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      home.packages = [ pkgs.neovim ];

      xdg.configFile.nvim.source = "${dotfiles}/config/nvim";
    };
}
