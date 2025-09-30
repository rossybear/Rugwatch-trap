// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface ILP {
    function getReserves() external view returns (uint256, uint256);
    function totalSupply() external view returns (uint256);
}

contract RugwatchTrap {
    address public owner; // trap operator
    address public pool;  // monitored LP
    uint256 public baselineTotalSupply;
    uint256 public liquidityRemoveThresholdBp; // basis points, default 1500 = 15%
    uint256 public lastCheckedAt;
    uint256 public lastTotalSupply;

    event Collected(uint256 totalSupply, uint256 r0, uint256 r1, uint256 at);
    event Triggered(uint256 removedBp, string reason, uint256 at);

    constructor(address _pool, uint256 _thresholdBp) {
        owner = msg.sender;
        pool = _pool;
        liquidityRemoveThresholdBp = _thresholdBp;
        uint256 ts = ILP(pool).totalSupply();
        baselineTotalSupply = ts;
        lastTotalSupply = ts;
        lastCheckedAt = block.timestamp;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    // read-only snapshot for off-chain keepers
    function collect() external view returns (uint256 totalSupply, uint256 r0, uint256 r1, uint256 ts) {
        (r0, r1) = ILP(pool).getReserves();
        totalSupply = ILP(pool).totalSupply();
        ts = block.timestamp;
    }

    // Determines whether we should respond based on LP totalSupply drops
    // Note: This is view so keepers can call it off-chain without gas.
    function shouldRespond() external view returns (bool triggered, string memory reason, uint256 removedBp) {
        uint256 current = ILP(pool).totalSupply();
        if (current >= lastTotalSupply) {
            return (false, "no decrease", 0);
        }
        uint256 removed = lastTotalSupply - current;
        // removedBp relative to lastTotalSupply
        removedBp = (removed * 10000) / lastTotalSupply;
        if (removedBp >= liquidityRemoveThresholdBp) {
            return (true, "liquidity removed exceeds threshold", removedBp);
        }
        return (false, "below threshold", removedBp);
    }

    // Admin updates baseline manually after review or after response handled
    function setBaseline(uint256 _newBaseline) external onlyOwner {
        baselineTotalSupply = _newBaseline;
        lastTotalSupply = _newBaseline;
        lastCheckedAt = block.timestamp;
    }

    // Update lastTotalSupply (keeper will call this after collect to keep rolling window)
    function updateLastTotalSupply(uint256 _val) external onlyOwner {
        lastTotalSupply = _val;
        lastCheckedAt = block.timestamp;
    }

    function setThreshold(uint256 bp) external onlyOwner {
        liquidityRemoveThresholdBp = bp;
    }
}
