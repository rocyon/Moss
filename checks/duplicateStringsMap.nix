{ lib, moss, ... }:
let
  inherit (moss) duplicateStringsMap;

  failures = lib.runTests {
    testEmpty = {
      expr = duplicateStringsMap (x: x.name) [ ];
      expected = [ ];
    };
    testUnique = {
      expr = duplicateStringsMap (x: x.name) [
        { name = "a"; }
        { name = "b"; }
        { name = "c"; }
      ];
      expected = [ ];
    };
    testSingleDuplicate = {
      expr = duplicateStringsMap (x: x.name) [
        {
          name = "a";
          id = 1;
        }
        {
          name = "b";
          id = 2;
        }
        {
          name = "a";
          id = 3;
        }
      ];
      expected = [ "a" ];
    };
    testRepeatedDuplicateReportedOnce = {
      expr = duplicateStringsMap (x: x.name) [
        { name = "a"; }
        { name = "a"; }
        { name = "a"; }
      ];
      expected = [ "a" ];
    };
    testMultipleDuplicatesSorted = {
      expr = duplicateStringsMap (x: x.name) [
        { name = "b"; }
        { name = "a"; }
        { name = "b"; }
        { name = "c"; }
        { name = "a"; }
      ];
      expected = [
        "a"
        "b"
      ];
    };
  };
in
assert failures == [ ] || throw "duplicateStringsMap tests failed: ${builtins.toJSON failures}";
failures
