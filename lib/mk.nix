{ lib, shim, ... }:
let
  T = lib.types;

  mkRaw =
    let
      fail = msg: throw "mk: ${msg}";
    in
    attrs@{
      type ? fail "Type must be passed.",
      ...
    }:
    assert shim.isOptionType type || fail "Type is not a type.";
    lib.mkOption attrs
    // {
      __functionArgs = shim.functionArgs lib.mkOption;
      __functor =
        old: new:
        if shim.isString new then
          old // { description = new; }
        else if shim.isAttrs new then
          old // new
        else
          fail "Type of functor argument isn't string or attrs.";
    };

  mkDef = type: default: mkRaw { inherit type default; };
  mkReq = type: mkRaw { inherit type; };

  empty = type: if type ? emptyValue.value then type.emptyValue.value else throw "no empty value";

  mkEmpty = type: mkDef type (empty type);
  mkDefNullOr = type: mkDef (T.nullOr type);
  mkDefAttrsOf = type: mkDef (T.attrsOf type);
in
{
  __functor = mk: mk.default;

  # def(ault)
  default = mkDef;
  nullOr = mkDefNullOr;

  attrsOf = mkDefAttrsOf;
  listOf = type: mkDef (T.listOf type);

  str = mkDef T.str;
  enum = xs: default: mkDef (T.enum (xs ++ [ default ])) default;

  ## def(ault) + const
  const = type: default: mkDef type default { readOnly = true; };

  # empty
  empty = mkEmpty;

  emptyAttrsOf = type: mkEmpty (T.attrsOf type);
  emptyAttrsOfSubmodule = submodule: mkEmpty (T.attrsOf (T.submodule submodule));
  emptyListOf = type: mkEmpty (T.listOf type);
  emptySubmodule = submodule: mkDef (T.submodule submodule) { };

  # required
  req = mkReq;
  reqString = mkReq T.str;

  ## required + const
  reqConst = type: mkReq type { readOnly = true; };

  # misc
  optIn = mkDef T.bool false;
  optOut = mkDef T.bool true;
}
