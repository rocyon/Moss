{
  den,
  shim,
}:
{
  key ? "autoInclude",
  root ? den.aspects or { },
}:
let
  inherit (builtins)
    all
    isFunction
    isList
    concatMap
    attrNames
    ;
  inherit (den.lib) policy;

  filterAspectsForKey = import ../_/filterAspectsForKey.nix { inherit den shim; } {
    inherit key;
    isCollisionValue = v: isFunction v || (isList v && all isFunction v);
  };

  step =
    raw: node:
    let
      this = shim.toList (node.${key} or [ ]);
      children = removeAttrs node [ key ];
      predicateToPolicy = f: policy.when f (_: [ (policy.include raw) ]);
    in
    concatMap (n: step raw.${n} node.${n}) (attrNames children) ++ map predicateToPolicy this;
in
{
  includes = step root (filterAspectsForKey root);
}
