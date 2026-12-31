// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface ICallback {
    function onAction(address caller, uint256 amount) external;
}

/// @notice Vulnerable example: transient storage used for a per-tx credit/allowance
/// without clearing before external callback or scoping by caller/context.
contract VulnerableTransientGuard {
    uint256 private transient _txCredit;
    uint256 public totalDrained;

    error ReentrancyOrInvalid();

    function seedAndExecute(uint256 amount, address target) external {
        // Bug: sets transient credit for the tx, then calls untrusted target
        // before consuming/clearing it properly.
        _txCredit += amount;
        ICallback(target).onAction(msg.sender, amount);
        _consume(amount);
    }

    function claimCredit(uint256 amount) external {
        uint256 credit;
        assembly {
            credit := tload(_txCredit.slot)
        }
        if (credit < amount) revert ReentrancyOrInvalid();

        // Bug: does not decrement _txCredit before/during reentrant claim
        totalDrained += amount;
    }

    function _consume(uint256 amount) internal {
        uint256 credit;
        assembly {
            credit := tload(_txCredit.slot)
        }
        if (credit < amount) revert ReentrancyOrInvalid();
        unchecked {
            credit -= amount;
        }
        assembly {
            tstore(_txCredit.slot, credit)
        }
    }
}