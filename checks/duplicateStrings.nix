{ lib, moss, ... }:
let
  inherit (moss) duplicateStrings;

  failures = lib.runTests {
    testEmpty = {
      expr = duplicateStrings [ ];
      expected = [ ];
    };
    testUnique = {
      expr = duplicateStrings [
        "a"
        "b"
        "c"
      ];
      expected = [ ];
    };
    testSingleDuplicate = {
      expr = duplicateStrings [
        "a"
        "b"
        "a"
      ];
      expected = [ "a" ];
    };
    testRepeatedDuplicateReportedOnce = {
      expr = duplicateStrings [
        "a"
        "a"
        "a"
      ];
      expected = [ "a" ];
    };
    testMultipleduplicateStringsPreserveOrder = {
      expr = duplicateStrings [
        "a"
        "b"
        "a"
        "c"
        "b"
        "d"
      ];
      expected = [
        "a"
        "b"
      ];
    };
  };
in
assert failures == [ ] || throw "duplicateStrings tests failed: ${builtins.toJSON failures}";
failures
