// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import "./LiquidityPoolMock.sol";

contract ResponseContract {
    address public admin;

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "only admin");
        _;
    }

    // Response action (e.g., pause router or freeze LP)
    function execute(address poolAddr, bool freeze) external onlyAdmin {
        if (freeze) {
            LiquidityPoolMock(poolAddr).triggerCooldown();
        }
    }

    // Admin handover
    function transferAdmin(address newAdmin) external onlyAdmin {
        admin = newAdmin;
    }
}
