// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

/// @title LabToken
/// @notice SAMPLE / SELF-BUILT LAB. Minimal ERC-20-like token for local testing only.
contract LabToken {
    string public name = "Lab Token";
    string public symbol = "LAB";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    function mint(address to, uint256 amount) external {
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 allowed = allowance[from][msg.sender];
        require(allowed >= amount, "allowance");
        if (allowed != type(uint256).max) allowance[from][msg.sender] = allowed - amount;
        _transfer(from, to, amount);
        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(balanceOf[from] >= amount, "balance");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}

/// @title LabVault
/// @notice SAMPLE / SELF-BUILT LAB. Intentionally vulnerable share vault.
/// @dev Written only to demonstrate audit method in a local portfolio sample.
///      It is not production code, has no client, and was never deployed to a network.
contract LabVault {
    LabToken public immutable asset;
    address public owner;
    uint256 public totalShares;
    mapping(address => uint256) public sharesOf;

    event Deposit(address indexed user, uint256 assets, uint256 shares);
    event Redeem(address indexed user, uint256 shares, uint256 assets);

    constructor(LabToken asset_) {
        asset = asset_;
        owner = msg.sender;
    }

    function totalAssets() public view returns (uint256) {
        // Live balance: direct transfers (donations) change the share price.
        return asset.balanceOf(address(this));
    }

    function deposit(uint256 amount) external returns (uint256 shares) {
        require(amount > 0, "zero amount");
        uint256 assetsBefore = totalAssets();
        shares = totalShares == 0 ? amount : (amount * totalShares) / assetsBefore;
        // Deliberate lab flaw SC-01: no check that shares > 0.
        require(asset.transferFrom(msg.sender, address(this), amount), "transfer failed");
        totalShares += shares;
        sharesOf[msg.sender] += shares;
        emit Deposit(msg.sender, amount, shares);
    }

    function redeem(uint256 shares) external returns (uint256 amount) {
        require(shares > 0 && sharesOf[msg.sender] >= shares, "shares");
        amount = (shares * totalAssets()) / totalShares;
        sharesOf[msg.sender] -= shares;
        totalShares -= shares;
        require(asset.transfer(msg.sender, amount), "transfer failed");
        emit Redeem(msg.sender, shares, amount);
    }

    /// @notice Intended as an owner recovery path.
    /// @dev Deliberate lab flaw SC-02: the owner check is missing.
    function rescueAssets(address to, uint256 amount) external {
        require(asset.transfer(to, amount), "transfer failed");
    }
}
