# Turn every module named "hosts/<name>" into nixosConfigurations.<name>.
# A host lives in ./hosts/<name>/ and imports one layer (desktop or server)
# plus whatever hardware modules apply. Tack inputs are passed via specialArgs
# to the top-level module evaluation and reached by closure from each file.
{
  config,
  inputs,
  lib,
  ...
}:
{
  nixosConfigurations = lib.pipe config.modules.nixos [
    (lib.filterAttrs (name: _: lib.hasPrefix "hosts/" name))
    (lib.mapAttrs' (
      name: module:
      lib.nameValuePair (lib.removePrefix "hosts/" name) (
        inputs.nixpkgs.lib.nixosSystem { modules = [ module ]; }
      )
    ))
  ];
}
