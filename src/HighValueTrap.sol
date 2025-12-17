// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "drosera-contracts/interfaces/ITrap.sol";

contract HighValueTrap is ITrap {
    uint256 public constant MAX_VALUE = 100;

    // Stateless: Drosera just samples, probe provides the value
    function collect() external pure override returns (bytes memory) {
        return "";
    }

    function shouldRespond(
        bytes[] calldata data
    ) external pure override returns (bool, bytes memory) {
        // Planner-safety guards
        if (data.length == 0 || data[0].length == 0) {
            return (false, "");
        }

        uint256 value = abi.decode(data[0], (uint256));
        bool triggered = value > MAX_VALUE;

        return (triggered, abi.encode(value));
    }
}
