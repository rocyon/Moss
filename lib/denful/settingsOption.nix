{
  den,
  lib,
  moss,
  shim,
}:
{
  key ? "settings",
  root ? den.aspects or { },
}:
let

  inherit (builtins)
    any
    attrNames
    attrValues
    head
    isAttrs
    isFunction
    mapAttrs
    ;

  isNormal = attrs: attrs ? config || attrs ? imports || attrs ? options;
  normalize = attrs: if isNormal attrs then attrs else { options = attrs; };

  isPure =
    key: node:
    attrNames node == [ key ] || throw "Cannot combine \"${key}\" options with descendant \"${key}\"";

  keyOption =
    key: node:
    let
      this = node.${key} or { };
    in
    if shim.isOption this && isPure key node then this else moss.mk.emptySubmodule (collect key node);

  collect =
    key: node:
    let
      this = node.${key} or { };

      attrs = lib.optionalAttrs (isAttrs this && !lib.isOption this) (normalize this);
      function = lib.optional (isFunction this) this;

      children = removeAttrs node [ key ];
      childrenOptions = mapAttrs (_: keyOption key) children;

      optionNames = (attrNames (attrs.options or { })) ++ (attrNames childrenOptions);
      nonUnique = moss.duplicateStrings optionNames;

      collisionMsg = "Collision while merging ${key} options: ${head nonUnique}";
    in
    if nonUnique != [ ] then
      throw collisionMsg
    else
      {
        config = attrs.config or { };
        imports = (attrs.imports or [ ]) ++ function;
        options = childrenOptions // (attrs.options or { });
      };

  hasOptions = v: isAttrs v && (shim.isOption v || any hasOptions (attrValues v));
  filteredRoot = import ./_/filterAspectsForKey.nix { inherit den shim; } {
    inherit key;
    isCollisionValue = v: isFunction v || hasOptions v;
  } root;

in
moss.mk.emptySubmodule (
  _: lib.throwIf (root ? ${key}) "root.${key} is not supported" (collect key filteredRoot)
)
