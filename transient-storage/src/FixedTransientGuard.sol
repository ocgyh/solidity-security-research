// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface ICallbackFixed {
    function onAction(address caller, uint256 amount) external;
}

contract FixedTransientGuard {
    // keccak256("transient.guard.lock") & ~bytes32(uint256(0xff))
    bytes32 private constant LOCK_SLOT =
        0x9f2df0fed2c77648de5860a4cc508cd0818c85b8b8a1ab4ceeef8d981c895600;

    uint256 public totalClaimed;

    error Reentrancy();
    error InsufficientCredit();

    modifier nonReentrantT() {
        uint256 locked;
        assembly {
            locked := tload(LOCK_SLOT)
        }
        if (locked != 0) revert Reentrancy();

        assembly {
            tstore(LOCK_SLOT, 1)
        }
        _;
        assembly {
            tstore(LOCK_SLOT, 0)
        }
    }

    function _creditSlot(address user) private pure returns (bytes32) {
        return keccak256(abi.encode("transient.credit", user));
    }

    function executeWithCallback(uint256 amount, address target) external nonReentrantT {
        bytes32 slot = _creditSlot(msg.sender);

        // Effects before interaction
        assembly {
            tstore(slot, amount)
        }

        if (target != address(0)) {
            ICallbackFixed(target).onAction(msg.sender, amount);
        }

        // Clear remaining transient credit at end of action
        assembly {
            tstore(slot, 0)
        }
    }

    function claimCredit(uint256 amount) external {
        bytes32 slot = _creditSlot(msg.sender);
        uint256 credit;
        assembly {
            credit := tload(slot)
        }
        if (credit < amount) revert InsufficientCredit();

        // CEI: clear/decrement before state accounting
        assembly {
            tstore(slot, sub(credit, amount))
        }
        totalClaimed += amount;
    }
}