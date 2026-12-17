# Config directories symlinked straight into the repo, so edits take effect
# without a rebuild. Programs such as terminals and browsers link their config
# from their own feature file.
{
  flake.modules.homeManager.base =
    { config, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      xdg.configFile = {
        nvim.source = "${dotfiles}/config/nvim";
        tmux.source = "${dotfiles}/config/tmux";
        btop.source = "${dotfiles}/config/btop";
        helix.source = "${dotfiles}/config/helix";
        yazi.source = "${dotfiles}/config/yazi";
        herdr.source = "${dotfiles}/config/herdr";
        herdr-app.source = "${dotfiles}/config/herdr-app";
        opencode.source = "${dotfiles}/config/opencode";
      };

      home.file.".claude" = {
        source = "${dotfiles}/config/claude";
        recursive = true;
      };
    };
}
