# The two roles a machine can have. Both build on `base`; a host imports
# exactly one of them (never `base` directly, so nothing is imported twice).
{ config, ... }:
{
  modules.nixos.desktop.imports = [ config.modules.nixos.base ];
  modules.nixos.server.imports = [ config.modules.nixos.base ];
}
