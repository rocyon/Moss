{ lib, moss, ... }:
let
  T = lib.types;

  mkMockDen =
    {
      aspects ? { },
      classes ? {
        nixos = { };
      },
      attributes ? {
        boot = { };
      },
    }:
    {
      inherit aspects classes attributes;
      lib = {
        aspects.fx.keyClassification.isStructuralKey =
          k:
          builtins.elem k [
            "includes"
            "provides"
          ];
        policy = {
          when = pred: body: {
            inherit pred body;
            kind = "when";
          };
          include = aspect: {
            inherit aspect;
            kind = "include";
          };
        };
      };
    };

  withDen =
    denArgs:
    import ../lib {
      inherit lib;
      den = mkMockDen denArgs;
    };

  evalSettings =
    denArgs: optArgs: cfg:
    let
      m = withDen denArgs;
    in
    (lib.evalModules {
      modules = [
        { options.settings = m.denful.settingsOption optArgs; }
        { config.settings = cfg; }
      ];
    }).config.settings;

  failures = lib.runTests {
    testDenfulWithoutDenThrows = {
      expr = (builtins.tryEval moss.denful).success;
      expected = false;
    };

    testSettingsOptionNestedShorthand = {
      expr =
        evalSettings
          {
            aspects = {
              net = {
                dns.settings = {
                  port = moss.mk.default T.int 53;
                  enable = moss.mk.optIn;
                };
              };
            };
          }
          { }
          {
            net.dns.enable = true;
          };
      expected = {
        net.dns = {
          port = 53;
          enable = true;
        };
      };
    };

    testSettingsOptionNormalModuleAndFunction = {
      expr =
        evalSettings
          {
            aspects = {
              app.settings = {
                options.name = moss.mk.str "default";
                config = { };
              };
              fn.settings =
                { ... }:
                {
                  options.count = moss.mk.default T.int 10;
                };
            };
          }
          { }
          {
            app.name = "custom";
          };
      expected = {
        app.name = "custom";
        fn.count = 10;
      };
    };

    testSettingsOptionPureOption = {
      expr =
        evalSettings
          {
            aspects = {
              flag.settings = moss.mk.optOut;
            };
          }
          { }
          { };
      expected = {
        flag = true;
      };
    };

    testSettingsOptionPureWithDescendantThrows = {
      expr =
        (builtins.tryEval (
          evalSettings
            {
              aspects = {
                parent = {
                  settings = moss.mk.optOut;
                  child.settings = {
                    x = moss.mk.default T.int 1;
                  };
                };
              };
            }
            { }
            { }
        )).success;
      expected = false;
    };

    testSettingsOptionRootSettingsThrows = {
      expr =
        (builtins.tryEval (
          evalSettings
            {
              aspects = {
                settings = {
                  x = moss.mk.default T.int 1;
                };
              };
            }
            { }
            { }
        )).success;
      expected = false;
    };

    testSettingsOptionOptionChildCollisionThrows = {
      expr =
        (builtins.tryEval (
          builtins.deepSeq (evalSettings
            {
              aspects = {
                parent = {
                  settings.sub = moss.mk.default T.int 1;
                  sub.settings.other = moss.mk.default T.int 2;
                };
              };
            }
            { }
            { }
          ) true
        )).success;
      expected = false;
    };

    testSettingsOptionReservedCollisionThrows = {
      expr =
        (builtins.tryEval (
          evalSettings
            {
              aspects = {
                parent.nixos.settings.x = moss.mk.default T.int 1;
              };
            }
            { }
            { }
        )).success;
      expected = false;
    };

    testSettingsOptionReservedAtRootAllowed = {
      expr =
        evalSettings
          {
            aspects = {
              boot.settings.timeout = moss.mk.default T.int 5;
            };
          }
          { }
          { };
      expected = {
        boot.timeout = 5;
      };
    };

    testSettingsOptionIgnoresStructuralKeys = {
      expr =
        evalSettings
          {
            aspects = {
              svc = {
                includes = [ ];
                provides = { };
                settings.port = moss.mk.default T.int 8080;
              };
            };
          }
          { }
          { };
      expected = {
        svc.port = 8080;
      };
    };

    testSettingsOptionCustomKey = {
      expr =
        evalSettings
          {
            aspects = {
              svc.cfg.host = moss.mk.str "localhost";
            };
          }
          { key = "cfg"; }
          { };
      expected = {
        svc.host = "localhost";
      };
    };

    testAutoIncludeSingleAndList = {
      expr =
        let
          predA = host: host.a or false;
          predB = host: host.b or false;
          predC = host: host.c or false;
          m = withDen {
            aspects = {
              alpha = {
                autoInclude = predA;
                tag = "alpha";
              };
              group.beta = {
                autoInclude = [
                  predB
                  predC
                ];
                tag = "beta";
              };
            };
          };
          res = m.denful.batteries.autoInclude { };
        in
        {
          count = builtins.length res.includes;
          tags = map (p: (builtins.head (p.body null)).aspect.tag) res.includes;
          alphaMatches = (builtins.elemAt res.includes 0).pred { a = true; };
          alphaMisses = (builtins.elemAt res.includes 0).pred { a = false; };
        };
      expected = {
        count = 3;
        tags = [
          "alpha"
          "beta"
          "beta"
        ];
        alphaMatches = true;
        alphaMisses = false;
      };
    };

    testAutoIncludeCustomKey = {
      expr =
        let
          m = withDen {
            aspects = {
              svc = {
                whenHost = _: true;
                tag = "svc";
              };
            };
          };
          res = m.denful.batteries.autoInclude { key = "whenHost"; };
        in
        builtins.length res.includes;
      expected = 1;
    };

    testAutoIncludeReservedCollisionThrows = {
      expr =
        let
          m = withDen {
            aspects = {
              parent.nixos.autoInclude = _: true;
            };
          };
        in
        (builtins.tryEval (builtins.deepSeq (m.denful.batteries.autoInclude { }) true)).success;
      expected = false;
    };
  };
in
assert failures == [ ] || throw "denful tests failed: ${builtins.toJSON failures}";
failures
