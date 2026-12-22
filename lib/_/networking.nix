{ shim, ... }:
let
  assertNotPred =
    f: msg: x:
    if f x then throw msg else x;
in
{
  segments,
  totalBits,
  separator,
  toInt,
  fromInt,
  matchAddress,
}:
assert segments < 63 || throw "segments overflows nix's i64 integer size.";
assert shim.mod totalBits segments == 0 || throw "segments not divisible by totalBits.";
let
  base = shim.foldl' (acc: _: acc * 2) 1 (shim.genList (_: null) segments);

  bitsPerSegment = shim.div totalBits segments;
  boolmask = prefix: i: shim.genList (x: x + i < prefix) segments;
  forSpan = f: shim.genList (i: f (i * segments)) bitsPerSegment;

  addOffsetWithCarry =
    addr: n:
    let
      step = x: { carry, result }: {
        carry = shim.div (x + carry) base;
        result = [ (shim.mod (x + carry) base) ] ++ result;
      };
    in
    shim.foldr step {
      carry = n;
      result = [ ];
    } addr;
in
rec {
  inherit matchAddress;
  isValid = address: matchAddress address != null;

  # Generate the netmask/wildcard list<int> for given prefix
  netmask = p: forSpan (i: shim.foldl' (acc: b: acc * 2 + (if b then 1 else 0)) 0 (boolmask p i));
  wildcard = p: forSpan (i: shim.foldl' (acc: b: acc * 2 + (if b then 0 else 1)) 0 (boolmask p i));

  # Calculate the broadcast/network address for a given address (list<int>) and prefix
  broadcastAddress = { address, prefix }: shim.zipListsWith shim.bitOr (wildcard prefix) address;
  networkAddress = { address, prefix }: shim.zipListsWith shim.bitAnd (netmask prefix) address;

  # Parse address into parts
  parse = addr: map toInt (assertNotPred isNull "invalid ${addr}" (matchAddress addr));

  format = shim.concatMapStringsSep separator fromInt;

  # split a cidr address into components
  split =
    cidr:
    let
      parts = shim.splitString "/" cidr;
      len = shim.length parts;
      prefix = if len == 1 then totalBits else shim.toInt (shim.elemAt parts 1);
    in
    assert len <= 2 || throw ''"${cidr}" is not valid CIDR'';
    assert (0 <= prefix && prefix <= totalBits) || throw "prefix outside [0,${toString totalBits}]";
    {
      inherit prefix;
      address = parse (shim.elemAt parts 0);
    };

  addOffsetUnsafe = addr: n: (addOffsetWithCarry addr n).result;

  addOffset =
    cidr: n:
    let
      inherit (split cidr) address;
      inherit (addOffsetWithCarry address n) carry result;
    in
    if carry == 0 && inSubnet cidr address then
      result
    else
      throw "moss.lib.ip@addOffsetSafe: result `${format result}` with offset `${toString n}` exited network bounds of `${cidr}` in operation.";

  inSubnet =
    cidr: addr:
    let
      inherit (split cidr) address prefix;
    in
    networkAddress {
      inherit prefix;
      address = parse addr;
    } == networkAddress { inherit prefix address; };

  overlaps =
    cidrA: cidrB:
    let
      partsA = split cidrA;
      partsB = split cidrB;
      prefix = shim.min partsA.prefix partsB.prefix;
    in
    networkAddress {
      inherit prefix;
      address = partsA.address;
    } == networkAddress {
      inherit prefix;
      address = partsB.address;
    };

  cidrToSubnet =
    cidr:
    let
      inherit (split cidr) address prefix;
    in
    "${
      format (networkAddress {
        inherit prefix address;
      })
    }/${toString prefix}";
}
