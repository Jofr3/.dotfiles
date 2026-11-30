# Antigravity CLI (Gemini). ~/.gemini is mostly runtime state (conversations,
# caches, OAuth token, downloaded binaries); only the editable config files
# are linked from the repo.
{
  flake.modules.homeManager.base =
    { config, pkgs, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
    in
    {
      home.packages = [ pkgs.antigravity-cli ];

      home.file = {
        # The CLI saves settings by replacing the file, which breaks the symlink.
        # force relinks it on rebuild instead of failing on the leftover backup;
        # copy anything the CLI added (e.g. trustedWorkspaces) into the repo first.
        ".gemini/antigravity-cli/settings.json" = {
          source = "${dotfiles}/config/antigravity/settings.json";
          force = true;
        };
        ".gemini/config/config.json".source = "${dotfiles}/config/antigravity/config.json";
        ".gemini/config/mcp_config.json".source = "${dotfiles}/config/antigravity/mcp_config.json";
      };
    };
}
