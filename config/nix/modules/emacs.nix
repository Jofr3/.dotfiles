{
  home-manager.users.jofre =
    { pkgs, ... }:
    {
      programs.emacs = {
        enable = false;
        package = pkgs.emacs-pgtk;
      };
      services.emacs.enable = false;
    };
}
