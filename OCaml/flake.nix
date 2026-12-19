{
  description = "OCaml project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
      in {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            ocaml
            ocamlPackages.ocaml-lsp
            opam
            dune_3
            ocamlPackages.findlib
            ocamlPackages.ocamlformat
            ocamlPackages.utop
          ];
        };
      });
}