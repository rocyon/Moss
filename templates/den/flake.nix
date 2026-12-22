{
  description = "Den-based flake lined with moss";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    flake-parts.url = "github:hercules-ci/flake-parts";
    den.url = "github:denful/den";
    moss = {
      url = "https://github.com/rocyon/moss/archive/refs/heads/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.den.follows = "den";
    };
  };

  outputs =
    inputs@{
      flake-parts,
      den,
      moss,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      imports = [
        den.flakeModule
        moss.flakeModules.default
        ./modules/schema.nix
        ./modules/network.nix
      ];
    };
}
