{ den, shim }:
{
  key,
  isCollisionValue ? (_: true),
}:
let
  inherit (builtins) isAttrs;
  inherit (den.lib.aspects.fx.keyClassification) isStructuralKey;
  classes = den.classes or { };
  attributes = den.attributes or { };

  reserved = k: classes ? ${k} || attributes ? ${k};
  reservedKind = k: if attributes ? ${k} then "attribute" else "class";

  step =
    path: node:
    let
      isRoot = path == [ ];
    in
    if !isAttrs node || shim.isOption node then
      { }
    else
      (shim.pipe node [
        (builtins.mapAttrs (
          name: child:
          if name == key || isStructuralKey name then
            { }
          else if !reserved name || isRoot then
            step (path ++ [ name ]) child
          else if isAttrs child && child ? ${key} && isCollisionValue child.${key} then
            let
              kind = reservedKind name;
              source = builtins.concatStringsSep "." (path ++ [ name ]);
            in
            throw ''
              Den ${key}: Aspect `${source}` declares ${key} but `${name}` is a registered ${kind}.
              Den reads it as that ${name} ${kind} and its ${key} would be dropped.

              Recommended Solution: Rename the aspect (`${source}`) or the ${name} ${kind}.
            ''
          else
            { }
        ))
        (shim.filterAttrs (_: child: child != { }))
      ])
      // (if node ? ${key} then { ${key} = node.${key}; } else { });
in
step [ ]
