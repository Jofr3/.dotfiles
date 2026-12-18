{
  flake.modules.homeManager.base =
    { config, pkgs, ... }:
    let
      dotfiles = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles";
      # The Chrome agent-browser downloads for itself can't run on NixOS
      # (missing shared libraries), so default it to nixpkgs' Chromium.
      # --set-default keeps an explicit AGENT_BROWSER_EXECUTABLE_PATH.
      agent-browser = pkgs.symlinkJoin {
        name = "agent-browser";
        paths = [ pkgs.agent-browser ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/agent-browser \
            --set-default AGENT_BROWSER_EXECUTABLE_PATH ${pkgs.chromium}/bin/chromium
        '';
      };
    in
    {
      home.packages = [
        pkgs.codex
        agent-browser
      ];

      programs.uv = {
        enable = true;
        tool = {
          packages = [ "sqlit-tui[mssql,mysql,postgres,d1]" ];
          prune = true;
        };
      };

      home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];
      home.sessionVariables.CODEX_HOME = "${config.xdg.configHome}/codex";

      # Keep Codex state in CODEX_HOME and editable config in the repo.
      xdg.configFile."codex/config.toml".source = "${dotfiles}/config/codex/config.toml";
    };
}
