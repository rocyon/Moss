{ lib, moss, ... }:
let
  inherit (moss) ip6;

  failures = lib.runTests {
    testIsValidTrue = {
      expr = map ip6.isValid [
        "::"
        "::1"
        "fe80::1"
        "2001:db8::8a2e:370:7334"
        "2001:0DB8:0000:0000:0000:0000:0000:0001"
      ];
      expected = [
        true
        true
        true
        true
        true
      ];
    };
    testIsValidFalse = {
      expr = map ip6.isValid [
        "2001::db8::1"
        "2001:db8:::1"
        "1:2:3:4:5:6:7:8:9"
        "gggg::1"
        "1:2:3:4:5:6:7:8::"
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
      expr = {
        loopback = ip6.parse "::1";
        doc = ip6.parse "2001:db8::1";
      };
      expected = {
        loopback = [
          0
          0
          0
          0
          0
          0
          0
          1
        ];
        doc = [
          8193
          3512
          0
          0
          0
          0
          0
          1
        ];
      };
    };
    testParseInvalidThrows = {
      expr = (builtins.tryEval (ip6.parse "not-an-ip6")).success;
      expected = false;
    };
    testFormat = {
      expr = ip6.format [
        8193
        3512
        0
        0
        0
        0
        0
        1
      ];
      expected = "2001:db8:0:0:0:0:0:1";
    };
    testNetmask = {
      expr = {
        m0 = ip6.netmask 0;
        m64 = ip6.netmask 64;
        m128 = ip6.netmask 128;
      };
      expected = {
        m0 = [
          0
          0
          0
          0
          0
          0
          0
          0
        ];
        m64 = [
          65535
          65535
          65535
          65535
          0
          0
          0
          0
        ];
        m128 = [
          65535
          65535
          65535
          65535
          65535
          65535
          65535
          65535
        ];
      };
    };
    testWildcard = {
      expr = ip6.wildcard 64;
      expected = [
        0
        0
        0
        0
        65535
        65535
        65535
        65535
      ];
    };
    testNetworkAddress = {
      expr = ip6.networkAddress {
        address = ip6.parse "2001:db8::1234";
        prefix = 64;
      };
      expected = [
        8193
        3512
        0
        0
        0
        0
        0
        0
      ];
    };
    testBroadcastAddress = {
      expr = ip6.broadcastAddress {
        address = ip6.parse "2001:db8::1234";
        prefix = 64;
      };
      expected = [
        8193
        3512
        0
        0
        65535
        65535
        65535
        65535
      ];
    };
    testSplitWithPrefix = {
      expr = ip6.split "2001:db8::1/64";
      expected = {
        address = [
          8193
          3512
          0
          0
          0
          0
          0
          1
        ];
        prefix = 64;
      };
    };
    testSplitWithoutPrefixDefaultsTo128 = {
      expr = ip6.split "2001:db8::1";
      expected = {
        address = [
          8193
          3512
          0
          0
          0
          0
          0
          1
        ];
        prefix = 128;
      };
    };
    testSplitInvalidPrefixThrows = {
      expr = (builtins.tryEval (ip6.split "2001:db8::1/129")).success;
      expected = false;
    };
    testAddOffset = {
      expr = ip6.addOffset [
        0
        0
        0
        0
        0
        0
        0
        65535
      ] 1;
      expected = [
        0
        0
        0
        0
        0
        0
        1
        0
      ];
    };
    testInSubnet = {
      expr = {
        inside = ip6.inSubnet "2001:db8::/32" "2001:db8:abcd::1";
        outside = ip6.inSubnet "2001:db8::/32" "2001:db9::1";
      };
      expected = {
        inside = true;
        outside = false;
      };
    };
    testOverlaps = {
      expr = {
        superSub = ip6.overlaps "2001:db8::/32" "2001:db8:1::/48";
        disjoint = ip6.overlaps "2001:db8::/32" "2001:db9::/32";
      };
      expected = {
        superSub = true;
        disjoint = false;
      };
    };
    testCidrToSubnet = {
      expr = {
        slash64 = ip6.cidrToSubnet "2001:db8::1234/64";
        slash0 = ip6.cidrToSubnet "2001:db8::1234/0";
        slash128 = ip6.cidrToSubnet "2001:db8::1234/128";
      };
      expected = {
        slash64 = "2001:db8:0:0:0:0:0:0/64";
        slash0 = "0:0:0:0:0:0:0:0/0";
        slash128 = "2001:db8:0:0:0:0:0:1234/128";
      };
    };
    testSplitEdgeCasesThrow = {
      expr = {
        extraSlash = (builtins.tryEval (ip6.split "2001:db8::1/64/32")).success;
        negativePrefix = (builtins.tryEval (ip6.split "2001:db8::1/-1")).success;
      };
      expected = {
        extraSlash = false;
        negativePrefix = false;
      };
    };
    testAddOffsetZero = {
      expr = ip6.addOffset [
        8193
        3512
        0
        0
        0
        0
        0
        1
      ] 0;
      expected = [
        8193
        3512
        0
        0
        0
        0
        0
        1
      ];
    };
    testAddOffsetSafe = {
      expr = {
        simple = ip6.addOffsetSafe "2001:db8::1/64" 5;
        carry = ip6.addOffsetSafe "2001:db8::ffff/64" 1;
      };
      expected = {
        simple = [
          8193
          3512
          0
          0
          0
          0
          0
          6
        ];
        carry = [
          8193
          3512
          0
          0
          0
          0
          1
          0
        ];
      };
    };
    testAddOffsetSafeThrows = {
      expr = {
        exitsSubnet = (builtins.tryEval (ip6.addOffsetSafe "2001:db8::ffff/112" 1)).success;
        overflowsSpace =
          (builtins.tryEval (ip6.addOffsetSafe "ffff:ffff:ffff:ffff:ffff:ffff:ffff:ffff/0" 1)).success;
        negative = (builtins.tryEval (ip6.addOffsetSafe "2001:db8::1/64" (-1))).success;
      };
      expected = {
        exitsSubnet = false;
        overflowsSpace = false;
        negative = false;
      };
    };
    testParseTrailingAndAllZero = {
      expr = {
        allZero = ip6.parse "::";
        trailing = ip6.parse "2001:db8::";
      };
      expected = {
        allZero = [
          0
          0
          0
          0
          0
          0
          0
          0
        ];
        trailing = [
          8193
          3512
          0
          0
          0
          0
          0
          0
        ];
      };
    };
  };
in
assert failures == [ ] || throw "ip6 tests failed: ${builtins.toJSON failures}";
failures
