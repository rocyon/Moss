{ lib, moss, ... }:
let
  inherit (moss) duplicates;

  failures = lib.runTests {
    testEmpty = {
      expr = duplicates [ ];
      expected = [ ];
    };
    testUnique = {
      expr = duplicates [
        1
        2
        3
      ];
      expected = [ ];
    };
    testSingleDuplicate = {
      expr = duplicates [
        1
        2
        1
      ];
      expected = [ 1 ];
    };
    testRepeatedDuplicateReportedOnce = {
      expr = duplicates [
        1
        1
        1
      ];
      expected = [ 1 ];
    };
    testPreservesFirstDuplicateOrder = {
      expr = duplicates [
        "b"
        "a"
        "b"
        "c"
        "a"
      ];
      expected = [
        "b"
        "a"
      ];
    };
    testNonStringValues = {
      expr = duplicates [
        { a = 1; }
        { a = 2; }
        { a = 1; }
      ];
      expected = [ { a = 1; } ];
    };
  };
in
assert failures == [ ] || throw "duplicates tests failed: ${builtins.toJSON failures}";
failures
