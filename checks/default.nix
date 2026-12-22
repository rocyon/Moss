args@{
  lib,
  moss ? import ../lib { inherit lib; },
  ...
}:
moss.collect ./. (args // { inherit moss; })
