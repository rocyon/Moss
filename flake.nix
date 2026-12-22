{
  outputs =
    { nixpkgs, self, ... }:
    let
      inherit (nixpkgs) lib;
      forAllSystems =
        f: lib.genAttrs lib.systems.flakeExposed (system: f { pkgs = nixpkgs.legacyPackages.${system}; });

      moss = self.lib;
    in
    {
      flakeModules.default =
        {
          lib,
          den ? null,
          ...
        }:
        {
          _module.args.moss = (import ./lib { inherit lib den; });
        };

      lib = import ./lib { inherit lib; };

      formatter = forAllSystems ({ pkgs, ... }: pkgs.nixfmt-tree);

      templates = {
        den = {
          path = ./templates/den;
          description = "Den-based flake example using moss's flakeModule";
        };
        lib = {
          path = ./templates/lib;
          description = "Standalone flake example using moss.lib functions";
        };
      };

      checks = forAllSystems (
        { pkgs, ... }:
        lib.mapAttrs (_: check: builtins.seq check pkgs.emptyFile) (import ./checks { inherit lib moss; })
      );
    };

  inputs = {
    den.url = "github:denful/den";
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
  };
}
