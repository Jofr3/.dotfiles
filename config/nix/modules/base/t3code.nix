# t3code, pinned ahead of nixpkgs (which is still on 0.1.8). Bump `version`
# and the hashes together; drop the override once nixpkgs catches up.
{
  flake.modules.homeManager.base =
    { pkgs, lib, ... }:
    let
      version = "0.1.16";
      # 0.1.15+ lockfiles need pnpm >= 12.26; nixpkgs ships 12.9.
      pnpm =
        (pkgs.pnpm_12.override {
          version = "12.26.0";
          srcHash = "sha256-2tfLwn9otsByuIEozksOVV9f7jcPhIkVveMd6CfkQdc=";
          cargoHash = "sha256-VIwECY9es+86zTHN6nI+E8AakBn+1aB1+U0jbcV2H88=";
          cargoPatches = [ ];
        }).overrideAttrs
          (old: {
            buildInputs = old.buildInputs ++ [ pkgs.zstd ];
          });
      unwrapped = (pkgs.t3code.unwrapped.override { pnpm_12 = pnpm; }).overrideAttrs (
        finalAttrs: old: {
          inherit version;
          src = old.src.override {
            tag = "v${version}";
            hash = "sha256-g7iwYrCBnxcIZ/oOC7JmHyY3Z32dVq6R5j0+1MJtw8M=";
          };
          # Upstream now defaults the dev host to 127.0.0.1 itself, so only the
          # SPDX half of the nixpkgs postPatch is still needed.
          postPatch = ''
            mkdir -p .generated/third-party-licenses/spdx/v3.28.0
            cp ${pkgs.spdx-license-list-data.json}/json/details/*.json \
              .generated/third-party-licenses/spdx/v3.28.0
          '';
          pnpmDeps = old.pnpmDeps.overrideAttrs {
            inherit (finalAttrs) src;
            name = "t3code-unwrapped-${version}-pnpm-deps";
            outputHash = "sha256-knQiHSpNtu9qI3Ac52SGrejLsU7AXlQuZpyKH/a18Yg=";
          };
        }
      );
      resourceMonitor = pkgs.t3code.resourceMonitor.overrideAttrs {
        inherit version;
        inherit (unwrapped) src;
        cargoHash = "sha256-QartZALjE2BxgfKcV3CJjtG6oSNE/Vcbz2ESx1UrRbk=";
      };
    in
    {
      home.packages = [
        (pkgs.t3code.override {
          t3code-unwrapped = unwrapped;
          t3code-resource-monitor = resourceMonitor;
        })
      ];
    };
}
