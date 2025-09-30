// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract LiquidityPoolMock {
    address public token0;
    address public token1;
    uint256 public reserve0;
    uint256 public reserve1;
    uint256 public _totalSupply;
    bool public cooldown;

    constructor(
        address _token0,
        address _token1,
        uint256 _reserve0,
        uint256 _reserve1
    ) {
        token0 = _token0;
        token1 = _token1;
        reserve0 = _reserve0;
        reserve1 = _reserve1;
        _totalSupply = _reserve0 + _reserve1;
        cooldown = false;
    }

    function getReserves() external view returns (uint256, uint256) {
        return (reserve0, reserve1);
    }

    function totalSupply() external view returns (uint256) {
        return _totalSupply;
    }

    // Burn = simulate liquidity removal
    function burn(uint256 amount) external {
        require(amount <= _totalSupply, "burn > supply");
        _totalSupply -= amount;

        // reduce reserves proportionally (simplified model)
        reserve0 = (reserve0 * _totalSupply) / (reserve0 + reserve1 + amount);
        reserve1 = (reserve1 * _totalSupply) / (reserve0 + reserve1 + amount);
    }

    // Cooldown toggle (simulates freezing LP after a rug detected)
    function triggerCooldown() external {
        cooldown = true;
    }
}
