// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract LiquidityPoolMock {
    address public token0;
    address public token1;
    uint256 public reserve0;
    uint256 public reserve1;
    uint256 public _totalSupply;
    bool public cooldown;
    address public owner;

    event Swap(address indexed who, uint256 in0, uint256 in1, uint256 out0, uint256 out1);
    event Burn(address indexed who, uint256 lpBurned);
    event CooldownSet(bool on);

    constructor(address _t0, address _t1, uint256 r0, uint256 r1) {
        token0 = _t0;
        token1 = _t1;
        reserve0 = r0;
        reserve1 = r1;
        _totalSupply = 1_000_000 ether; // arbitrary LP supply
        owner = msg.sender;
    }

    function getReserves() external view returns (uint256, uint256) {
        return (reserve0, reserve1);
    }

    function totalSupply() external view returns (uint256) {
        return _totalSupply;
    }

    // Simulate large burn (liquidity remove) by owner or anyone with LP tokens
    function burn(uint256 lpAmount) external returns (bool) {
        require(lpAmount <= _totalSupply, "too much");
        uint256 prevTotal = _totalSupply;
        // calculate outs proportional to previous total supply
        uint256 out0 = (reserve0 * lpAmount) / prevTotal;
        uint256 out1 = (reserve1 * lpAmount) / prevTotal;

        // reduce reserves and total supply
        reserve0 -= out0;
        reserve1 -= out1;
        _totalSupply = prevTotal - lpAmount;

        emit Burn(msg.sender, lpAmount);
        return true;
    }

    // Admin-only toggle that ResponseContract would call
    function setCooldown(bool on) external {
        require(msg.sender == owner, "only owner");
        cooldown = on;
        emit CooldownSet(on);
    }

    // Allow ownership transfer for tests
    function transferOwnership(address newOwner) external {
        require(msg.sender == owner, "only owner");
        owner = newOwner;
    }
}
