// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/HighValueTrap.sol";

contract HighValueTrapTest is Test {
    HighValueTrap trap;

    function setUp() public {
        trap = new HighValueTrap();
    }

    function testBelowThreshold() public {
        uint256 value = 50; // below MAX_VALUE
        trap.collect(abi.encode(value));

        // Correctly declare a memory bytes array with length 1
        bytes;
        data[0] = abi.encode(value);

        (bool triggered, bytes memory returned) = trap.shouldRespond(data);
        assertEq(
            triggered,
            false,
            "Trap should not trigger for value < MAX_VALUE"
        );
        uint256 returnedValue = abi.decode(returned, (uint256));
        assertEq(returnedValue, value, "Returned value should match input");
    }

    function testAboveThreshold() public {
        uint256 value = 150; // above MAX_VALUE
        trap.collect(abi.encode(value));

        // Correctly declare a memory bytes array with length 1
        bytes;
        data[0] = abi.encode(value);

        (bool triggered, bytes memory returned) = trap.shouldRespond(data);
        assertEq(triggered, true, "Trap should trigger for value > MAX_VALUE");
        uint256 returnedValue = abi.decode(returned, (uint256));
        assertEq(returnedValue, value, "Returned value should match input");
    }
}
