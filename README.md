# Moss
Line your [Den](https://den.denful.dev) with [Moss](https://github.com/rocyon/Moss)

While intended for use with den, it is possible to use Moss standalone, without den.

### Structure
Because the way `moss.lib.collect` recurses and collects files,
the file structure is directly reflective of the output attrs structure.

e.g:
- `lib/collect.nix` -> `inputs.moss.lib.collect`
- `lib/denful/batteries/autoInclude.nix` -> `inputs.moss.lib.denful.batteries.autoInclude`[^1]

[^1]: Misleading for sake of brevity; `moss.lib.denful` is gated at `lib/denful/default.nix`,
restricting `lib.denful` from being accessed without being imported via flakeModules or self-rolled eval over lib.
Actually attempting to access this attr from inputs would throw.

This is done with the intent of the repo being easily navigable,
to remove documentation drift,
and to encourage looking at the source itself.

### Usage
```nix 
# flake.nix
{
  inputs = {
    moss = {
      # This repo is sha256, not sha1. https://github.com/NixOS/nix/pull/16997
      url = "https://github.com/rocyon/moss/archive/refs/heads/main.tar.gz";
      # url = "github:rocyon/moss"; # can't be used until sha256 support lands

      inputs.nixpkgs.follows = "nixpkgs"; # Moss only needs lib from nixpkgs
      inputs.den.follows = "den"; # add if you import/use den
    };
  };
}
```

#### With den: 

```nix
{
  flake-file.inputs.moss.url = "github:rocyon/moss";
  imports = [inputs.moss.flakeModules.default];
}
```
`inputs.moss.flakeModules.default` adds `moss` to `_module.args`

Via the `flakeModule`, `moss.lib` is flattened into just `moss` for ergonomics.
(e.g. `moss.duplicateStrings` vs `inputs.moss.lib.duplicateStrings`)

Moss is explicitly not added to class args since I don't care for it there.

#### As standalone

```nix
{inputs, lib, ...}: let
  moss = inputs.moss.lib;
in 
  moss.duplicateStringsMap (e: e.name) {
    foo.name = "foo";
    bar.name = "bar";
    foobar.name = "foo";
  }
# -> [ "foo" ]
```

