# Config directories symlinked straight into the repo, so edits take effect
# without a rebuild. Programs such as terminals and browsers link their config
# from their own feature file.
{
  modules.homeManager.base =
    { config, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      xdg.configFile = {
        nvim.source = "${dotfiles}/config/nvim";
        yazi.source = "${dotfiles}/config/yazi";
        herdr-app.source = "${dotfiles}/config/herdr-app";
        opencode.source = "${dotfiles}/config/opencode";
      };
    };
}
