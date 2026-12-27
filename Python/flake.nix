{
  description = "Python Template";

  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";

    poetry2nix = {
      url = "github:nix-community/poetry2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, flake-utils, poetry2nix }:
    flake-utils.lib.eachSystem
      [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ]
      (system:
        let
          pkgs = import nixpkgs {
            inherit system;
          };
        in {
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              python312
              poetry
              stdenv.cc.cc.lib
              ruff
              pyright
              postgresql
              redis
              nodejs_22
              pnpm
              docker-compose
            ];

            shellHook = ''
              export PYTHONPATH="$PWD:$PYTHONPATH"
              export POETRY_VIRTUALENVS_IN_PROJECT=true
              export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]}:$LD_LIBRARY_PATH"
            '';
          };
        });
}
