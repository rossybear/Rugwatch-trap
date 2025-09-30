// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import "forge-std/Test.sol";
import "../contracts/LiquidityPoolMock.sol";
import "../contracts/RugwatchTrap.sol";
import "../contracts/ResponseContract.sol";

contract RugwatchTest is Test {
    LiquidityPoolMock pool;
    RugwatchTrap trap;
    ResponseContract resp;

    // Define actors
    address deployer = address(0x1234567890123456789012345678901234567890);
    address attacker = address(0x9999999999999999999999999999999999999999);

    function setUp() public {
        vm.startPrank(deployer);
        pool = new LiquidityPoolMock(address(0), address(0), 1_000_000 ether, 1_000_000 ether);
        trap = new RugwatchTrap(address(pool), 1500); // 15% threshold
        resp = new ResponseContract();
        vm.stopPrank();
    }

    function test_noTrigger_smallBurn() public {
        uint256 tsBefore = pool.totalSupply();
        vm.prank(deployer);
        pool.burn(tsBefore / 100); // 1% burn

        (bool triggered, string memory reason, uint256 bp) = trap.shouldRespond();
        assertFalse(triggered, reason);
    }

    function test_trigger_largeBurn_and_response() public {
        uint256 tsBefore = pool.totalSupply();
        uint256 burnAmt = (tsBefore * 20) / 100; // 20% burn
        vm.prank(deployer);
        pool.burn(burnAmt);

        (bool triggered, string memory reason, uint256 bp) = trap.shouldRespond();
        assertTrue(triggered, "should trigger on large liquidity removal");

        // ✅ Use deployer (the actual owner)
        vm.prank(deployer);
        resp.execute(address(pool), true);

        assertTrue(pool.cooldown(), "pool should be in cooldown after response");
    }
}
