{
  description = "Standalone flake using moss.lib";

  inputs = {

    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    moss = {
      url = "https://github.com/rocyon/moss/archive/refs/heads/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, moss, ... }:
    let
      inherit (nixpkgs) lib;
      modules = moss.lib.collect ./modules {
        inherit lib;
        moss = moss.lib;
      };
    in
    {
      inherit modules;

      evalExample = lib.evalModules {
        modules = [
          modules.network
          {
            network = {
              subnet4 = "10.10.0.1/24";
              subnet6 = "2001:db8::1/64";
              peers = [
                "10.10.0.10"
                "10.10.0.11"
              ];
            };
          }
        ];
      };
    };
}
