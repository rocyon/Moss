{ shim, ... }:
let
  inherit (builtins) length;
in
f: xs: builtins.attrNames (shim.filterAttrs (_: v: length v > 1) (builtins.groupBy f xs))
