{
  lib,
  den ? null,
  ...
}:
let
  shim = import ./_/shim.nix;
  collect = import ./collect.nix { inherit shim; };
  moss = collect ./. {
    inherit
      den
      lib
      moss
      shim
      ;
  };
in
moss
