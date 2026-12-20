# Bump both together, and only on a fresh install.
{
  modules.nixos.base.system.stateVersion = "25.11";
  modules.homeManager.base.home.stateVersion = "25.11";
}
