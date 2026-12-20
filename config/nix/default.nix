let
  inputs = import ./.tack;
  eval = inputs.nixpkgs.lib.evalModules {
    specialArgs = { inherit inputs; };
    modules = [ ((import inputs.import-tree) ./modules) ];
  };
in
{
  inherit inputs;
  inherit (eval.config)
    modules
    nixosConfigurations
    rebuild
    fmt
    ;
}
