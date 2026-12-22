# Note: *much* more expensive then duplicateStrings(Map). Use those **whenever possible**
{ shim, ... }:
xs:
(builtins.foldl'
  (
    { seen, dups }:
    e:
    if shim.elem e seen then
      {
        inherit seen;
        dups = if shim.elem e dups then dups else dups ++ [ e ];
      }
    else
      {
        inherit dups;
        seen = seen ++ [ e ];
      }
  )
  {
    seen = [ ];
    dups = [ ];
  }
  xs
).dups
