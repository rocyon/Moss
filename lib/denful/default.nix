# A short gate to prevent usage of denful without den.
# Because of `lib.collect`, all files under `lib/denful/` must pass via `default.nix`
args@{
  den,
  lib,
  moss,
  shim,
}:
if isNull den then throw "moss.lib: Denful cannot be used without den" else moss.collect ./. args
