# Vite+ (`vp`, `vpr`, `vpx`), the unified web toolchain from VoidZero.
# Not in nixpkgs, so it is built from the npm release pinned in
# ./_vite-plus/package-lock.json. To update: bump the version in
# ./_vite-plus/package.json, then in that directory run
# `nix shell nixpkgs#nodejs_22 -c npm install --package-lock-only --ignore-scripts`.
{
  flake.modules.homeManager.base =
    { lib, pkgs, ... }:
    let
      npmRoot = ./_vite-plus;
      version = (builtins.fromJSON (builtins.readFile (npmRoot + "/package.json"))).dependencies.vite-plus;

      vitePlus = pkgs.stdenv.mkDerivation {
        pname = "vite-plus";
        inherit version;
        src = npmRoot;

        npmDeps = pkgs.importNpmLock { inherit npmRoot; };
        npmRebuildFlags = [ "--ignore-scripts" ];

        nativeBuildInputs = [
          pkgs.nodejs_22
          pkgs.importNpmLock.npmConfigHook
          pkgs.makeWrapper
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.autoPatchelfHook ];

        buildInputs = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.stdenv.cc.cc.lib ];

        # The musl variants of the native addons are installed alongside the
        # glibc ones and cannot be linked here; they are never loaded.
        autoPatchelfIgnoreMissingDeps = [ "libc.musl-*.so.1" ];

        dontBuild = true;

        installPhase = ''
          runHook preInstall
          mkdir -p "$out/lib/vite-plus" "$out/bin"
          cp -R node_modules "$out/lib/vite-plus/"
          for bin in vp vpr vpx; do
            makeWrapper ${pkgs.nodejs_22}/bin/node "$out/bin/$bin" \
              --add-flags "$out/lib/vite-plus/node_modules/vite-plus/bin/$bin" \
              --prefix PATH : ${lib.makeBinPath [ pkgs.nodejs_22 ]}
          done
          runHook postInstall
        '';

        dontStrip = true;

        doInstallCheck = true;
        installCheckPhase = ''
          runHook preInstallCheck
          HOME=$TMPDIR $out/bin/vp --version
          runHook postInstallCheck
        '';

        meta = {
          description = "Unified toolchain for the web: dev, build, test, lint, format";
          homepage = "https://viteplus.dev";
          license = lib.licenses.mit;
          mainProgram = "vp";
          platforms = lib.platforms.unix;
        };
      };
    in
    {
      home.packages = [ vitePlus ];
    };
}
