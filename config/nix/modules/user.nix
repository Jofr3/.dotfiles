# The single user on every machine. Feature files add the groups they need
# (docker, networkmanager, audio, ...) next to the feature itself.
{
  users.users.jofre = {
    isNormalUser = true;
    initialPassword = "1234";
    extraGroups = [ "wheel" ];
  };

  home-manager.users.jofre.home = {
    username = "jofre";
    homeDirectory = "/home/jofre";
  };
}
