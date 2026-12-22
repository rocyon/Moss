{ lib, moss, ... }:
let
  inherit (moss) ip4;

  failures = lib.runTests {
    testIsValidTrue = {
      expr = map ip4.isValid [
        "0.0.0.0"
        "192.168.1.1"
        "255.255.255.255"
      ];
      expected = [
        true
        true
        true
      ];
    };
    testIsValidFalse = {
      expr = map ip4.isValid [
        "256.0.0.1"
        "1.2.3"
        "1.2.3.4.5"
        "01.2.3.4"
        "abc"
        ""
      ];
      expected = [
        false
        false
        false
        false
        false
        false
      ];
    };
    testParse = {
      expr = ip4.parse "192.168.1.42";
      expected = [
        192
        168
        1
        42
      ];
    };
    testParseInvalidThrows = {
      expr = (builtins.tryEval (ip4.parse "999.0.0.1")).success;
      expected = false;
    };
    testFormat = {
      expr = ip4.format [
        192
        168
        1
        42
      ];
      expected = "192.168.1.42";
    };
    testNetmask = {
      expr = {
        m0 = ip4.netmask 0;
        m8 = ip4.netmask 8;
        m24 = ip4.netmask 24;
        m30 = ip4.netmask 30;
        m32 = ip4.netmask 32;
      };
      expected = {
        m0 = [
          0
          0
          0
          0
        ];
        m8 = [
          255
          0
          0
          0
        ];
        m24 = [
          255
          255
          255
          0
        ];
        m30 = [
          255
          255
          255
          252
        ];
        m32 = [
          255
          255
          255
          255
        ];
      };
    };
    testWildcard = {
      expr = ip4.wildcard 24;
      expected = [
        0
        0
        0
        255
      ];
    };
    testNetworkAddress = {
      expr = ip4.networkAddress {
        address = [
          192
          168
          1
          42
        ];
        prefix = 24;
      };
      expected = [
        192
        168
        1
        0
      ];
    };
    testBroadcastAddress = {
      expr = ip4.broadcastAddress {
        address = [
          192
          168
          1
          42
        ];
        prefix = 24;
      };
      expected = [
        192
        168
        1
        255
      ];
    };
    testSplitWithPrefix = {
      expr = ip4.split "10.0.0.5/24";
      expected = {
        address = [
          10
          0
          0
          5
        ];
        prefix = 24;
      };
    };
    testSplitWithoutPrefixDefaultsTo32 = {
      expr = ip4.split "10.0.0.5";
      expected = {
        address = [
          10
          0
          0
          5
        ];
        prefix = 32;
      };
    };
    testSplitInvalidPrefixThrows = {
      expr = (builtins.tryEval (ip4.split "10.0.0.5/33")).success;
      expected = false;
    };
    testAddOffset = {
      expr = {
        simple = ip4.addOffset [ 192 168 1 254 ] 1;
        carry = ip4.addOffset [ 192 168 1 255 ] 1;
        multiCarry = ip4.addOffset [ 10 0 0 0 ] 256;
      };
      expected = {
        simple = [
          192
          168
          1
          255
        ];
        carry = [
          192
          168
          2
          0
        ];
        multiCarry = [
          10
          0
          1
          0
        ];
      };
    };
    testInSubnet = {
      expr = {
        inside = ip4.inSubnet "192.168.1.0/24" "192.168.1.42";
        outside = ip4.inSubnet "192.168.1.0/24" "192.168.2.1";
        slash0 = ip4.inSubnet "0.0.0.0/0" "1.2.3.4";
        slash32Match = ip4.inSubnet "10.0.0.1/32" "10.0.0.1";
        slash32Miss = ip4.inSubnet "10.0.0.1/32" "10.0.0.2";
      };
      expected = {
        inside = true;
        outside = false;
        slash0 = true;
        slash32Match = true;
        slash32Miss = false;
      };
    };
    testOverlaps = {
      expr = {
        superSub = ip4.overlaps "10.0.0.0/16" "10.0.1.0/24";
        subSuper = ip4.overlaps "10.0.1.0/24" "10.0.0.0/16";
        disjoint = ip4.overlaps "10.0.0.0/16" "10.1.0.0/16";
      };
      expected = {
        superSub = true;
        subSuper = true;
        disjoint = false;
      };
    };
    testCidrToSubnet = {
      expr = {
        slash24 = ip4.cidrToSubnet "192.168.1.42/24";
        slash0 = ip4.cidrToSubnet "192.168.1.42/0";
        slash32 = ip4.cidrToSubnet "192.168.1.42/32";
      };
      expected = {
        slash24 = "192.168.1.0/24";
        slash0 = "0.0.0.0/0";
        slash32 = "192.168.1.42/32";
      };
    };
    testSplitEdgeCasesThrow = {
      expr = {
        extraSlash = (builtins.tryEval (ip4.split "10.0.0.5/24/8")).success;
        negativePrefix = (builtins.tryEval (ip4.split "10.0.0.5/-1")).success;
      };
      expected = {
        extraSlash = false;
        negativePrefix = false;
      };
    };
    testAddOffsetZero = {
      expr = ip4.addOffset [ 192 168 1 42 ] 0;
      expected = [
        192
        168
        1
        42
      ];
    };
    testAddOffsetSafe = {
      expr = {
        simple = ip4.addOffsetSafe "192.168.1.10/24" 5;
        boundary = ip4.addOffsetSafe "192.168.1.254/24" 1;
        zero = ip4.addOffsetSafe "192.168.1.10/24" 0;
      };
      expected = {
        simple = [
          192
          168
          1
          15
        ];
        boundary = [
          192
          168
          1
          255
        ];
        zero = [
          192
          168
          1
          10
        ];
      };
    };
    testAddOffsetSafeThrows = {
      expr = {
        exitsSubnet = (builtins.tryEval (ip4.addOffsetSafe "192.168.1.255/24" 1)).success;
        overflowsSpace = (builtins.tryEval (ip4.addOffsetSafe "255.255.255.255/0" 1)).success;
        negative = (builtins.tryEval (ip4.addOffsetSafe "192.168.1.10/24" (-1))).success;
      };
      expected = {
        exitsSubnet = false;
        overflowsSpace = false;
        negative = false;
      };
    };
  };
in
assert failures == [ ] || throw "ip4 tests failed: ${builtins.toJSON failures}";
failures
