{
  description = "Custom Maple Mono v7 NF-CN fonts (MapleMonoBZ)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      sources = builtins.fromJSON (builtins.readFile ./sources.json);
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      mkFont =
        pkgs: name: asset:
        pkgs.stdenvNoCC.mkDerivation {
          pname = "maple-mono-bz-${name}";
          version = pkgs.lib.removePrefix "v" sources.tag;

          src = pkgs.fetchurl {
            url = "https://github.com/${sources.repo}/releases/download/${sources.tag}/${asset.file}";
            hash = asset.hash;
          };

          nativeBuildInputs = [ pkgs.unzip ];
          dontConfigure = true;
          dontBuild = true;

          unpackPhase = ''
            runHook preUnpack
            unzip -q "$src" -d unpacked
            runHook postUnpack
          '';

          installPhase = ''
            runHook preInstall
            mkdir -p "$out/share/fonts/truetype"
            find unpacked -type f -name '*.ttf' -exec install -m644 -t "$out/share/fonts/truetype" {} +
            if [ -z "$(ls -A "$out/share/fonts/truetype")" ]; then
              echo "error: no .ttf files found in $src" >&2
              exit 1
            fi
            runHook postInstall
          '';

          meta = {
            description = "Custom Maple Mono v7 NF-CN build (${asset.description})";
            homepage = "https://github.com/${sources.repo}";
            license = pkgs.lib.licenses.ofl;
            platforms = pkgs.lib.platforms.all;
          };
        };

      mkPackages = pkgs: builtins.mapAttrs (mkFont pkgs) sources.assets;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          fonts = mkPackages pkgs;
        in
        fonts // { default = fonts.nr; }
      );

      overlays.default = final: _prev: {
        maple-mono-bz = mkPackages final;
      };
    };
}
