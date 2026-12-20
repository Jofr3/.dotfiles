{
  virtualisation.docker.enable = false;
  users.users.jofre.extraGroups = [ "docker" ];

  home-manager.users.jofre = { pkgs, ... }: {
    home.packages = [ pkgs.docker-compose ];
  };
}
