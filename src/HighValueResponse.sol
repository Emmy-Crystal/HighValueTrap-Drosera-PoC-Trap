// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract HighValueResponse {
    event HighValueDetected(uint256 value);

    function respondHighValue(uint256 value) external {
        emit HighValueDetected(value);
    }
}
