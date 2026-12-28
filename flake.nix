{
  description = "My personal website on Freenet";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    freenet.url = "github:freenet/freenet-core/v1.0.0";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      freenet,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        freenet-bin = freenet.packages.${system}.freenet;

        fdev = freenet-bin.overrideAttrs (old: {
          pname = "fdev";
          cargoBuildFlags = [
            "--package=fdev"
            "--bin=fdev"
          ];
          meta = old.meta // {
            description = "Freenet development tool";
            mainProgram = "fdev";
          };
        });
      in
      {
        packages.fdev = fdev;

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            fdev
            freenet-bin
            vscode-langservers-extracted
          ];
        };
      }
    );
}
