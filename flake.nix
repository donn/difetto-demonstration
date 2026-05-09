{
  inputs = {
    librelane.url = "github:librelane/librelane/3.0.2";
    difetto.url = "github:donn/difetto";
    difetto.inputs.librelane.follows = "librelane";
  };

  outputs =
    {
      self,
      librelane,
      difetto,
      ...
    }:
    let
      nix-eda = librelane.inputs.nix-eda;
      devshell = librelane.inputs.devshell;
      nixpkgs = nix-eda.inputs.nixpkgs;
      lib = nixpkgs.lib;
    in
    {
      # Outputs
      legacyPackages = nix-eda.forAllSystems (
        system:
        import nixpkgs {
          inherit system;
          overlays = [
            nix-eda.overlays.default
            devshell.overlays.default
            librelane.overlays.default
            difetto.overlays.default
          ];
        }
      );

      packages = nix-eda.forAllSystems (system: {
        inherit (self.legacyPackages.${system}.python3.pkgs) ;
      });

      devShells = nix-eda.forAllSystems (
        system:
        let
          pkgs = (self.legacyPackages.${system});
          callPackage = lib.callPackageWith pkgs;
        in
        {
          default = pkgs.librelane-shell.override ({
            extra-packages = with pkgs; [
              quaigh python3.pkgs.nl2bench

              # Utilities
              gnumake
              gnugrep
              gawk

              # Simulation
              iverilog
              verilator

              # Waveform viewing
              gtkwave
              surfer
            ];

            extra-python-packages =
              ps: with ps; [
                # Verification
                cocotb

                # For KLayout Python DRC runner
                docopt

                # For logo generation
                pillow
              ];

            librelane-plugins = ps: with ps; [librelane-plugin-difetto];
            librelane-extra-python-interpreter-packages = ps: with ps; [bitarray marshmallow-dataclass];
          });
        }
      );
    };
}
