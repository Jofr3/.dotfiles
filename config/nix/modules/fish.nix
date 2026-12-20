{
  config,
  lib,
  pkgs,
  ...
}:
let
  hasStylix = config.stylix.enable or false;
in
{
  programs.fish.enable = true;
  users.users.jofre.shell = pkgs.fish;

  home-manager.users.jofre =
    { config, lib, ... }:
    {
      home.sessionVariables = {
        EDITOR = "nvim";
        SHELL = lib.getExe config.programs.fish.package;
        XDG_CONFIG_HOME = config.xdg.configHome;
        SSH_AUTH_SOCK = "/home/jofre/.bitwarden-ssh-agent.sock";
      };
      home.sessionPath = [ "${config.home.homeDirectory}/.cargo/bin" ];

      programs.fish = {
        enable = true;
        shellInit = lib.mkMerge [
          ''
            set -g fish_greeting
            set -g fish_prompt_pwd_dir_length 0
            set -g fish_history_ignore exit ls history clear ff nvim nr hr cc cd
            set -g fish_autosuggestion_enabled 0
          ''
          # Headless hosts do not load Stylix; keep the existing Fish syntax colors.
          (lib.mkIf (!hasStylix) ''
            set -g fish_color_autosuggestion 6e6a86
            set -g fish_color_cancel -r
            set -g fish_color_command green
            set -g fish_color_comment 6e6a86
            set -g fish_color_cwd green
            set -g fish_color_cwd_root red
            set -g fish_color_end brblack
            set -g fish_color_error red
            set -g fish_color_escape yellow
            set -g fish_color_history_current --bold
            set -g fish_color_host normal
            set -g fish_color_match --background=brblue
            set -g fish_color_normal normal
            set -g fish_color_operator blue
            set -g fish_color_param 908caa
            set -g fish_color_quote yellow
            set -g fish_color_redirection cyan
            set -g fish_color_search_match bryellow --background=393552
            set -g fish_color_selection white --bold --background=393552
            set -g fish_color_status red
            set -g fish_color_user brgreen
            set -g fish_color_valid_path --underline
            set -g fish_pager_color_completion normal
            set -g fish_pager_color_description yellow --dim
            set -g fish_pager_color_prefix white --bold
            set -g fish_pager_color_progress brwhite --background=cyan
          '')
        ];

        shellAliases = {
          n = "nvim";
          ff = "fastfetch";
          gg = "onefetch --no-title --no-color-palette";
          co = "npx -y @anthropic-ai/claude-code --chrome";
          cc = "npx -y @anthropic-ai/claude-code";
          op = "opencode";
          sd = "shutdown now";
          rb = "sudo reboot now";
          p = "sudo lsof -i -P -n";
          nr = "nix run -f ${config.home.homeDirectory}/.dotfiles/config/nix rebuild";
          ls = "exa --icons --group-directories-first";
          lt = "exa --tree --level=4 --icons --group-directories-first";
          grep = "grep --color='auto'";
        };

        functions = {
          fish_prompt = ''
            echo "" (set_color cyan)(prompt_pwd) (set_color green)'* '
          '';
          fish_mode_prompt = "";
          fish_user_key_bindings = ''
            bind \ef super-cd
          '';
          super-cd = ''
            set -l selected_dir (
              begin
                fd --type d --max-depth 1 --min-depth 1 . ~/lsw/ ~/projects/ ~/.dotfiles/config/
                printf "%s\n" \
                  "~/.config" \
                  "~/.dotfiles" \
                  "~/.dotfiles/scripts" \
                  "~/notes/"
              end | string replace -- "$HOME" "~" | fzf
            )

            test -n "$selected_dir" && cd (string replace '~' "$HOME" "$selected_dir") && commandline -f repaint
          '';
        };
      };
    };
}
