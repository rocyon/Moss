let
  inherit (builtins)
    attrNames
    attrValues
    concatStringsSep
    div
    elemAt
    filter
    foldl'
    fromJSON
    functionArgs
    genList
    head
    intersectAttrs
    isFunction
    isInt
    isList
    isString
    length
    mapAttrs
    match
    replaceStrings
    split
    stringLength
    substring
    toJSON
    ;

  escape = list: replaceStrings list (map (c: "\\${c}") list);
  escapeDollars = escape [ "$" ];
  matchStripInput = match "[[:space:]]*(-?[[:digit:]]+)[[:space:]]*";
  matchLeadingZero = match "0[[:digit:]]+";
in
builtins
// rec {
  attrsToList = attrs: attrValues (mapAttrs nameValuePair attrs);
  custom = {
    applyFunctionArgs =
      maybeFunc: args:
      let
        matching = intersectAttrs (functionArgs maybeFunc) args;
      in
      if isFunction maybeFunc && (attrNames matching) != [ ] then maybeFunc matching else maybeFunc;
  };
  filterAttrs = f: attrs: removeAttrs attrs (filter (n: !f n attrs.${n}) (attrNames attrs));
  isOptionType = x: x._type or null == "option-type";
  isOption = x: x._type or null == "option";
  nameValuePair = name: value: { inherit name value; };
  pipe = foldl' (x: f: f x);
  strings = {
    hasSuffix =
      suffix: content:
      let
        lenSuffix = stringLength suffix;
        lenContent = stringLength content;
      in
      lenContent >= lenSuffix && substring (lenContent - lenSuffix) lenContent content == suffix;
  };
  singleton = x: [ x ];
  toList = x: if isList x then x else [ x ];

  mod = base: int: base - (int * (div base int));
  zipListsWith =
    f: fst: snd:
    genList (n: f (elemAt fst n) (elemAt snd n)) (min (length fst) (length snd));
  min = x: y: if x < y then x else y;
  escapeNixString = s: escapeDollars (toJSON s);
  stringToCharacters = s: genList (p: substring p 1 s) (stringLength s);
  escapeRegex = escape (stringToCharacters "\\[{()^$?*+|.");
  toInt =
    str:
    let
      strippedInput = matchStripInput str;
      isLeadingZero = matchLeadingZero (head strippedInput) == [ ];
      parsedInput = fromJSON (head strippedInput);
      generalError = "toInt: Could not convert ${escapeNixString str} to int.";
    in
    if strippedInput == null then
      throw generalError
    else if isLeadingZero then
      throw "toInt: Ambiguity in interpretation of ${escapeNixString str} between octal and zero padded integer."
    else if !isInt parsedInput then
      throw generalError
    else
      parsedInput;
  splitString = sep: s: filter isString (split (escapeRegex (toString sep)) (toString s));
  concatStrings = concatStringsSep "";
  concatMapStrings = f: list: concatStringsSep "" (map f list);
  concatMapStringsSep =
    sep: f: list:
    concatStringsSep sep (map f list);
  lowerChars = stringToCharacters "abcdefghijklmnopqrstuvwxyz";
  upperChars = stringToCharacters "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  toLower = replaceStrings upperChars lowerChars;
  toHexString =
    let
      hexDigits = {
        "10" = "A";
        "11" = "B";
        "12" = "C";
        "13" = "D";
        "14" = "E";
        "15" = "F";
      };
      toHexDigit = d: if d < 10 then toString d else hexDigits.${toString d};
    in
    i: concatMapStrings toHexDigit (toBaseDigits 16 i);
  toBaseDigits =
    base: i:
    let
      go =
        i:
        if i < base then
          [ i ]
        else
          let
            r = i - ((i / base) * base);
            q = (i - r) / base;
          in
          go q ++ [ r ];
    in
    assert (isInt base);
    assert (isInt i);
    assert (base >= 2);
    assert (i >= 0);
    go i;
  fromHexString =
    str:
    let
      match = builtins.match "(0x)?([0-7]?[0-9A-Fa-f]{1,15})" str;
    in
    if match != null then
      (fromTOML "v=0x${builtins.elemAt match 1}").v
    else
      throw "fromHexString: ${str} is not a valid input";
  optionalAttrs = cond: attrs: if cond then attrs else { };
  mapAttrsToList = f: attrs: attrValues (mapAttrs f attrs);
  foldr =
    op: nul: list:
    let
      len = length list;
      fold' = n: if n == len then nul else op (elemAt list n) (fold' (n + 1));
    in
    fold' 0;
}
