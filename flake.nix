{
  description = "Build T3 for Pebble (Emery)";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      tools = with pkgs; [ nodejs_24 python313 uv gcc gnumake coreutils gnutar ];
      builder = pkgs.writeShellApplication {
        name = "build-t3-pebble";
        runtimeInputs = tools;
        text = ''
          out="$PWD/build"
          work=$(mktemp -d)
          trap 'rm -rf "$work"' EXIT
          mkdir "$work/t3-pebble"
          cp -R ${self}/. "$work/t3-pebble/"
          chmod -R u+w "$work/t3-pebble"
          cd "$work/t3-pebble"

          export HOME="''${XDG_CACHE_HOME:-$HOME/.cache}/t3-pebble"
          export XDG_DATA_HOME="$HOME/data"
          mkdir -p "$HOME"
          uv venv --python ${pkgs.python313}/bin/python3 "$work/venv"
          export PATH="$work/venv/bin:$PATH"
          uv pip install --python "$work/venv/bin/python" pebble-tool==5.1.2
          if [[ ! -d "$XDG_DATA_HOME/pebble-sdk/SDKs/4.44" ]]; then
            pebble sdk install 4.44
          fi
          pebble sdk activate 4.44
          npm ci --no-audit --no-fund
          npm run check
          npm run release
          mkdir -p "$out"
          cp build/t3-pebble-v*.pbw build/SHA256SUMS "$out/"
          cd "$out"
          sha256sum -c SHA256SUMS
        '';
      };
    in {
      packages.${system}.default = builder;
      devShells.${system}.default = pkgs.mkShell { packages = tools ++ [ builder ]; };
    };
}
