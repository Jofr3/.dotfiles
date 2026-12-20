{ inputs, ... }:
{
  modules.nixos.base =
    { pkgs, ... }:
    {
      programs.tack = {
        enable = true;
        package = inputs.tack.packages.${pkgs.stdenv.hostPlatform.system}.tack;
      };

      nix.settings = {
        extra-substituters = [ "https://cache.manic.systems" ];
        extra-trusted-public-keys = [
          "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
        ];
      };
    };
}
