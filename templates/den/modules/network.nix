{ lib, moss, ... }:
let
  T = lib.types;
  inherit (moss)
    duplicateStrings
    ip4
    mk
    singleOr
    ;
in
{
  den.aspects.network = {
    autoInclude = host: host.settings.network.enable;

    settings = {
      enable = mk.optIn "Enable managed host networking";
      subnet = mk.str "10.0.0.0/24" "Primary IPv4 CIDR subnet";
      gateways = mk.emptyListOf T.str "Optional single gateway IPv4 address";
      extraHosts = mk.emptyListOf T.str "Additional host IPv4 addresses";
    };

    nixos =
      { host, ... }:
      let
        cfg = host.settings.network;
        gateway = singleOr "network.gateways" (ip4.format (ip4.addOffset (ip4.split cfg.subnet).address 1)) cfg.gateways;
        dups = duplicateStrings cfg.extraHosts;
      in
      {
        assertions = [
          {
            assertion = ip4.inSubnet cfg.subnet gateway;
            message = "network.gateways (${gateway}) must be inside ${cfg.subnet}";
          }
          {
            assertion = dups == [ ];
            message = "network.extraHosts contains duplicates: ${lib.concatStringsSep ", " dups}";
          }
        ];
      };
  };
}
