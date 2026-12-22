{ lib, moss, ... }:
let
  T = lib.types;
  inherit (moss)
    duplicateStrings
    ip4
    ip6
    mk
    singleOr
    ;
in
{ config, ... }:
let
  cfg = config.network;
  dups = duplicateStrings cfg.peers;
  primaryPeer = singleOr "network.primaryPeers" (ip4.format (ip4.addOffset (ip4.split cfg.subnet4).address 1)) cfg.primaryPeers;
in
{
  options.network = {
    subnet4 = mk.str "10.0.0.0/24" "IPv4 CIDR subnet";
    subnet6 = mk.str "2001:db8::/64" "IPv6 CIDR subnet";
    peers = mk.emptyListOf T.str "IPv4 peer addresses";
    primaryPeers = mk.emptyListOf T.str "Optional single primary peer IPv4 address";

    normalizedSubnet4 = mk.const T.str (ip4.cidrToSubnet cfg.subnet4);
    normalizedSubnet6 = mk.const T.str (ip6.cidrToSubnet cfg.subnet6);
    resolvedPrimaryPeer = mk.const T.str primaryPeer;
    duplicatePeers = mk.const (T.listOf T.str) dups;
  };
}
