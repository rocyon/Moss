# Recursively collects a directory, preserving structure via an attrset
# Skips `default.nix` in the initial directory, but imports subdir `default.nix`
#   instead of recursing
# Will skip any name where the first character is a `_`
{ shim, ... }:
let
  inherit (builtins) pathExists stringLength substring;

  firstChar = substring 0 1;
  popNixSuffix = s: substring 0 ((stringLength s) - (stringLength ".nix")) s;

  read =
    dir:
    args@{ ... }:
    shim.pipe (builtins.readDir dir) [
      shim.attrsToList

      (builtins.filter (
        { name, value }:
        name != "default.nix"
        && firstChar name != "_"
        && (value == "directory" || (value == "regular" && shim.strings.hasSuffix ".nix" name))
      ))

      (map (
        { name, value }: {
          name = if value == "regular" then popNixSuffix name else name;
          value =
            if value == "regular" || pathExists (dir + "/${name}/default.nix") then
              shim.custom.applyFunctionArgs (import (dir + "/${name}")) args
            else
              read (dir + "/${name}") args;
        }
      ))

      builtins.listToAttrs
    ];
in
read
