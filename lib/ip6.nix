{ shim, ... }:
let
  isHextet = h: shim.match "^[0-9a-fA-F]{1,4}$" h != null;
  parseHalf = s: if s == "" then [ ] else shim.splitString ":" s;
in
import ./_/networking.nix { inherit shim; } {
  segments = 16;
  totalBits = 128;
  separator = ":";
  toInt = shim.fromHexString;
  fromInt = i: shim.toLower (shim.toHexString i);
  matchAddress =
    address:
    let
      halves = shim.splitString "::" address;
      len = shim.length halves;
      left = parseHalf (shim.elemAt halves 0);
    in
    if len == 1 then
      if shim.length left == 8 && shim.all isHextet left then left else null
    else
      let
        right = parseHalf (shim.elemAt halves 1);
        missing = 8 - shim.length left - shim.length right;
      in
      if len == 2 && missing >= 1 && shim.all isHextet left && shim.all isHextet right then
        left ++ shim.genList (_: "0") missing ++ right
      else
        null;
}
