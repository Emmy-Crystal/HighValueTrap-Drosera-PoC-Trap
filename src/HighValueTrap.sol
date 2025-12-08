// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "drosera-contracts/interfaces/ITrap.sol";

contract HighValueTrap is ITrap {
    uint256 public constant MAX_VALUE = 100;
    uint256 public lastValue;

    // This one MUST override (exists in the interface)
    function collect() external view override returns (bytes memory) {
        return abi.encode(lastValue);
    }

    // This one MAY NOT exist in your interface → DO NOT override
    function collect(bytes calldata data) external {
        uint256 value = abi.decode(data, (uint256));
        lastValue = value;
    }

    // This one MUST override (exists in the interface)
    function shouldRespond(
        bytes[] calldata data
    ) external pure override returns (bool, bytes memory) {
        uint256 value = abi.decode(data[0], (uint256));
        bool triggered = value > MAX_VALUE;

        return (triggered, abi.encode(value));
    }
}
