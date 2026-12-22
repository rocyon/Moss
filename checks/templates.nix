{ lib, moss, ... }:
let
  libTemplateModules = moss.collect ../templates/lib/modules {
    inherit lib moss;
  };

  evaluated = lib.evalModules {
    modules = [
      libTemplateModules.network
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

  failures = lib.runTests {
    testLibTemplateNetworkModule = {
      expr = {
        inherit (evaluated.config.network)
          normalizedSubnet4
          normalizedSubnet6
          resolvedPrimaryPeer
          duplicatePeers
          ;
      };
      expected = {
        normalizedSubnet4 = "10.10.0.0/24";
        normalizedSubnet6 = "2001:db8:0:0:0:0:0:0/64";
        resolvedPrimaryPeer = "10.10.0.2";
        duplicatePeers = [ ];
      };
    };
  };
in
assert failures == [ ] || throw "templates tests failed: ${builtins.toJSON failures}";
failures
