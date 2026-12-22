{ lib, moss, ... }:
let
  inherit (moss) singleOr;

  failures = lib.runTests {
    testEmptyReturnsDefault = {
      expr = singleOr "ctx" "fallback" [ ];
      expected = "fallback";
    };
    testSingleReturnsElement = {
      expr = singleOr "ctx" "fallback" [ 42 ];
      expected = 42;
    };
    testTwoThrows = {
      expr =
        (builtins.tryEval (
          singleOr "ctx" "fallback" [
            1
            2
          ]
        )).success;
      expected = false;
    };
    testThreeThrows = {
      expr =
        (builtins.tryEval (
          singleOr "ctx" "fallback" [
            1
            2
            3
          ]
        )).success;
      expected = false;
    };
  };
in
assert failures == [ ] || throw "singleOr tests failed: ${builtins.toJSON failures}";
failures
