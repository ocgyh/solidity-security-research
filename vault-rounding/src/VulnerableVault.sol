// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC20Minimal {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract VulnerableVault {
    IERC20Minimal public immutable asset;
    uint256 public totalShares;
    mapping(address => uint256) public shares;

    constructor(IERC20Minimal _asset) {
        asset = _asset;
    }

    function totalAssets() public view returns (uint256) {
        return asset.balanceOf(address(this));
    }

    function deposit(uint256 assets) external returns (uint256 mintedShares) {
        uint256 supply = totalShares;
        uint256 pool = totalAssets();

        if (supply == 0 || pool == 0) {
            mintedShares = assets;
        } else {
            mintedShares = (assets * supply) / pool;
        }

        require(asset.transferFrom(msg.sender, address(this), assets), "transferFrom failed");
        totalShares += mintedShares;
        shares[msg.sender] += mintedShares;
    }

    function redeem(uint256 shareAmount) external returns (uint256 assetsOut) {
        require(shares[msg.sender] >= shareAmount, "insufficient shares");
        assetsOut = (shareAmount * totalAssets()) / totalShares;

        shares[msg.sender] -= shareAmount;
        totalShares -= shareAmount;
        require(asset.transfer(msg.sender, assetsOut), "transfer failed");
    }
}

contract FixedVault {
    IERC20Minimal public immutable asset;
    uint256 public totalShares;
    mapping(address => uint256) public shares;

    uint256 private constant VIRTUAL_SHARES = 1e3;
    uint256 private constant VIRTUAL_ASSETS = 1;

    constructor(IERC20Minimal _asset) {
        asset = _asset;
    }

    function totalAssets() public view returns (uint256) {
        return asset.balanceOf(address(this));
    }

    function deposit(uint256 assets) external returns (uint256 mintedShares) {
        uint256 supply = totalShares + VIRTUAL_SHARES;
        uint256 pool = totalAssets() + VIRTUAL_ASSETS;

        mintedShares = (assets * supply) / pool;
        require(mintedShares > 0, "zero shares");

        require(asset.transferFrom(msg.sender, address(this), assets), "transferFrom failed");
        totalShares += mintedShares;
        shares[msg.sender] += mintedShares;
    }

    function redeem(uint256 shareAmount) external returns (uint256 assetsOut) {
        require(shares[msg.sender] >= shareAmount, "insufficient shares");
        assetsOut = (shareAmount * (totalAssets() + VIRTUAL_ASSETS)) / (totalShares + VIRTUAL_SHARES);

        shares[msg.sender] -= shareAmount;
        totalShares -= shareAmount;
        require(asset.transfer(msg.sender, assetsOut), "transfer failed");
    }
}