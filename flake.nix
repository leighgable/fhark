{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs";
    flake-utils.url = "github:numtide/flake-utils";
    # Pull Futhark directly from GitHub master branch
    futhark-nightly.url = "github:diku-dk/futhark";
  };

  outputs = { self, nixpkgs, flake-utils, futhark-nightly }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        # Use the package defined in the Futhark flake
        futhark = futhark-nightly.packages.${system}.default;

        rocmEnv = pkgs.symlinkJoin {
          name = "rocm-combined";
          paths = with pkgs.rocmPackages; [
            rocblas
            hipblas
            clr # Contains hipcc and the HIP runtime
          ];
        };
      in {
        devShells.default = pkgs.mkShell.override { stdenv = pkgs.clangStdenv; } {
          buildInputs = [
            pkgs.chibi
            futhark
            rocmEnv
            pkgs.clinfo # Useful for verifying GPU detection
          ];

          shellHook = ''
            # Ensure HIP can find the ROCm path if you use the HIP backend
            export HIP_PATH=${pkgs.rocmPackages.clr}
          '';
        };
      });
}