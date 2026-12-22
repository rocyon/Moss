{ shim, ... }:
let
  octet = "(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])";
in
import ./_/networking.nix { inherit shim; } {
  segments = 8;
  totalBits = 32;
  separator = ".";
  inherit (shim) toInt;
  fromInt = toString;
  matchAddress = builtins.match "${octet}[.]${octet}[.]${octet}[.]${octet}";
}
