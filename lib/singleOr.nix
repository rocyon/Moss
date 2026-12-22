# extract a single element from a list, defaulting when zero, throwing when >=2
name: default: xs:
let
  len = builtins.length xs;
in
if len == 0 then
  default
else if len == 1 then
  builtins.head xs
else
  throw "${name}: expected at most one collapsed entry, got ${toString len}"
