{
  description = "Math assignment LaTeX environment";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        tex = pkgs.texlive.combine {
          inherit (pkgs.texlive) scheme-small latexmk mdframed geometry amsmath mathtools zref needspace listings xcolor;
        };
      in {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            tex
          ];
        };
      }
    );
}
