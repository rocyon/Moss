{ lib, moss, ... }:
let
  betaResult = moss.collect ./beta { greeting = "hello"; };

  failures = lib.runTests {
    alpha = {
      expr = moss.collect ./alpha { };
      expected = {
        a = "z";
        b.c = "y";
        d = "x";
        e.f = "w";
        g.h.i = "v";
      };
    };
    betaSkipsAndAppliesArgs = {
      expr = {
        keys = builtins.attrNames betaResult;
        fn = betaResult.fn;
        noMatchIsFn = builtins.isFunction betaResult.noMatchFn;
        noMatchApplied = betaResult.noMatchFn { unmatched = 42; };
      };
      expected = {
        keys = [
          "fn"
          "noMatchFn"
        ];
        fn = "hello world";
        noMatchIsFn = true;
        noMatchApplied = 42;
      };
    };
  };
in
assert failures == [ ] || throw "collect tests failed: ${builtins.toJSON failures}";
failures
