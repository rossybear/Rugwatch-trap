// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IPool {
    function setCooldown(bool on) external;
}

contract ResponseContract {
    address public admin;

    event ResponseExecuted(address indexed who, address pool, bool cooldown);

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "only admin");
        _;
    }

    // Execute response: flip cooldown on target pool
    function execute(address pool, bool cooldown) external onlyAdmin {
        IPool(pool).setCooldown(cooldown);
        emit ResponseExecuted(msg.sender, pool, cooldown);
    }

    // Allow admin change for tests / ops
    function setAdmin(address newAdmin) external onlyAdmin {
        admin = newAdmin;
    }
}
