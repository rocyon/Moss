{ lib, moss, ... }:
let
  inherit (moss) mk;
  T = lib.types;

  evalOpt =
    opt: config:
    (lib.evalModules {
      modules = [
        { options.val = opt; }
        { inherit config; }
      ];
    }).config.val;

  failures = lib.runTests {
    testDef = {
      expr = evalOpt (mk.default T.int 7) { };
      expected = 7;
    };
    testDefOverride = {
      expr = evalOpt (mk.default T.int 7) { val = 9; };
      expected = 9;
    };
    testFunctorDescription = {
      expr = (mk.str "hi" "a greeting").description;
      expected = "a greeting";
    };
    testFunctorAttrs = {
      expr =
        let
          opt = mk.str "hi" {
            description = "a greeting";
            internal = true;
          };
        in
        {
          inherit (opt) default description internal;
        };
      expected = {
        default = "hi";
        description = "a greeting";
        internal = true;
      };
    };
    testFunctorInvalidArgThrows = {
      expr = (builtins.tryEval (mk.str "hi" 123)).success;
      expected = false;
    };
    testNullOr = {
      expr = evalOpt (mk.nullOr T.str null) { };
      expected = null;
    };
    testNullOrValue = {
      expr = evalOpt (mk.nullOr T.str null) { val = "ok"; };
      expected = "ok";
    };
    testAttrsOf = {
      expr = evalOpt (mk.attrsOf T.int { a = 1; }) { };
      expected = {
        a = 1;
      };
    };
    testListOf = {
      expr = evalOpt (mk.listOf T.str [ "a" ]) { };
      expected = [ "a" ];
    };
    testStr = {
      expr = evalOpt (mk.str "hello") { };
      expected = "hello";
    };
    testEnum = {
      expr = evalOpt (mk.enum [ "a" "b" ] "c") { };
      expected = "c";
    };
    testEnumOtherValue = {
      expr = evalOpt (mk.enum [ "a" "b" ] "c") { val = "a"; };
      expected = "a";
    };
    testConst = {
      expr =
        let
          opt = mk.const T.int 42;
        in
        {
          inherit (opt) default readOnly;
        };
      expected = {
        default = 42;
        readOnly = true;
      };
    };
    testEmpty = {
      expr = evalOpt (mk.empty (T.listOf T.int)) { };
      expected = [ ];
    };
    testEmptyThrowsWithoutEmptyValue = {
      expr = (builtins.tryEval (mk.empty T.int).default).success;
      expected = false;
    };
    testEmptyAttrsOf = {
      expr = evalOpt (mk.emptyAttrsOf T.str) { };
      expected = { };
    };
    testEmptyAttrsOfSubmodule = {
      expr = evalOpt (mk.emptyAttrsOfSubmodule { options.x = mk.default T.int 1; }) {
        val.foo = { };
      };
      expected = {
        foo.x = 1;
      };
    };
    testEmptyListOf = {
      expr = evalOpt (mk.emptyListOf T.int) { };
      expected = [ ];
    };
    testEmptySubmodule = {
      expr = evalOpt (mk.emptySubmodule { options.x = mk.default T.int 5; }) { };
      expected = {
        x = 5;
      };
    };
    testReqHasNoDefault = {
      expr = (mk.req T.int) ? default;
      expected = false;
    };
    testReqEval = {
      expr = evalOpt (mk.req T.int) { val = 3; };
      expected = 3;
    };
    testReqString = {
      expr = evalOpt mk.reqString { val = "abc"; };
      expected = "abc";
    };
    testReqConst = {
      expr =
        let
          opt = mk.reqConst T.str;
        in
        {
          hasDefault = opt ? default;
          inherit (opt) readOnly;
        };
      expected = {
        hasDefault = false;
        readOnly = true;
      };
    };
    testOptIn = {
      expr = evalOpt mk.optIn { };
      expected = false;
    };
    testOptInOverride = {
      expr = evalOpt mk.optIn { val = true; };
      expected = true;
    };
    testOptOut = {
      expr = evalOpt mk.optOut { };
      expected = true;
    };
    testOptOutOverride = {
      expr = evalOpt mk.optOut { val = false; };
      expected = false;
    };
    testMkDirectFunctor = {
      expr = evalOpt (mk T.int 42) { };
      expected = 42;
    };
    testInvalidTypeThrows = {
      expr = (builtins.tryEval (mk.default "not-a-type" 1)).success;
      expected = false;
    };
    testConstOverrideFails = {
      expr = (builtins.tryEval (evalOpt (mk.const T.int 42) { val = 99; })).success;
      expected = false;
    };
    testReqMissingValueFails = {
      expr = (builtins.tryEval (evalOpt (mk.req T.int) { })).success;
      expected = false;
    };
    testEnumInvalidValueFails = {
      expr = (builtins.tryEval (evalOpt (mk.enum [ "a" "b" ] "c") { val = "z"; })).success;
      expected = false;
    };
  };
in
assert failures == [ ] || throw "mk tests failed: ${builtins.toJSON failures}";
failures
