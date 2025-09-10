// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title MrAlex (ALX) - ERC20 token with minting and burning
 * @author ChatGPT
 * @notice Minimal, audited-by-design ERC20 implementation with owner-controlled mint and public burn.
 *         Designed for straightforward deployment via Remix / Hardhat.
 */

contract MrAlexALX {
    // Token metadata
    string public name;
    string public symbol;
    uint8 public constant decimals = 18;

    // Total supply in smallest units (wei-like)
    uint256 public totalSupply;

    // Balances and allowances
    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;

    // Ownership
    address public owner;

    // Events
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event Mint(address indexed to, uint256 value);
    event Burn(address indexed from, uint256 value);

    // Modifiers
    modifier onlyOwner() {
        require(msg.sender == owner, "MrAlexALX: caller is not the owner");
        _;
    }

    /**
     * @dev Constructor sets name, symbol and optionally mints initial supply to deployer.
     * @param _name Token name (e.g. "MrAlex")
     * @param _symbol Token symbol (e.g. "ALX")
     * @param _initialSupply Initial total supply in whole tokens (not wei). Use 0 to skip minting here.
     */
    constructor(string memory _name, string memory _symbol, uint256 _initialSupply) {
        name = _name;
        symbol = _symbol;
        owner = msg.sender;
        emit OwnershipTransferred(address(0), owner);

        if (_initialSupply > 0) {
            // convert to smallest units
            uint256 init = _initialSupply * (10 ** uint256(decimals));
            _mint(owner, init);
        }
    }

    // ---------- ERC20 standard functions ----------

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function allowance(address tokenOwner, address spender) public view returns (uint256) {
        return _allowances[tokenOwner][spender];
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        _approve(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) public returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= amount, "MrAlexALX: transfer amount exceeds allowance");
        _approve(from, msg.sender, currentAllowance - amount);
        _transfer(from, to, amount);
        return true;
    }

    // increase/decrease allowance helpers
    function increaseAllowance(address spender, uint256 addedValue) public returns (bool) {
        _approve(msg.sender, spender, _allowances[msg.sender][spender] + addedValue);
        return true;
    }

    function decreaseAllowance(address spender, uint256 subtractedValue) public returns (bool) {
        uint256 current = _allowances[msg.sender][spender];
        require(current >= subtractedValue, "MrAlexALX: decreased allowance below zero");
        _approve(msg.sender, spender, current - subtractedValue);
        return true;
    }

    // ---------- Mint & Burn ----------

    /**
     * @notice Mint tokens to a specified address. Only callable by the owner.
     * @param to Recipient address.
     * @param amount Amount in smallest units (wei-like).
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    /**
     * @notice Burn tokens from caller's balance.
     * @param amount Amount in smallest units to burn.
     */
    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }

    /**
     * @notice Burn tokens from an address using allowance (burnFrom pattern).
     * @param from Address to burn from.
     * @param amount Amount in smallest units.
     */
    function burnFrom(address from, uint256 amount) external {
        uint256 currentAllowance = _allowances[from][msg.sender];
        require(currentAllowance >= amount, "MrAlexALX: burn amount exceeds allowance");
        _approve(from, msg.sender, currentAllowance - amount);
        _burn(from, amount);
    }

    // ---------- Internal helpers ----------

    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "MrAlexALX: transfer from the zero address");
        require(to != address(0), "MrAlexALX: transfer to the zero address");
        uint256 fromBal = _balances[from];
        require(fromBal >= amount, "MrAlexALX: transfer amount exceeds balance");
        _balances[from] = fromBal - amount;
        _balances[to] += amount;
        emit Transfer(from, to, amount);
    }

    function _mint(address account, uint256 amount) internal {
        require(account != address(0), "MrAlexALX: mint to the zero address");
        totalSupply += amount;
        _balances[account] += amount;
        emit Mint(account, amount);
        emit Transfer(address(0), account, amount);
    }

    function _burn(address account, uint256 amount) internal {
        require(account != address(0), "MrAlexALX: burn from the zero address");
        uint256 acctBal = _balances[account];
        require(acctBal >= amount, "MrAlexALX: burn amount exceeds balance");
        _balances[account] = acctBal - amount;
        totalSupply -= amount;
        emit Burn(account, amount);
        emit Transfer(account, address(0), amount);
    }

    function _approve(address tokenOwner, address spender, uint256 amount) internal {
        require(tokenOwner != address(0), "MrAlexALX: approve from the zero address");
        require(spender != address(0), "MrAlexALX: approve to the zero address");
        _allowances[tokenOwner][spender] = amount;
        emit Approval(tokenOwner, spender, amount);
    }

    // ---------- Ownership controls ----------

    function transferOwnership(address newOwner) external onlyOwner {
        require(newOwner != address(0), "MrAlexALX: new owner is the zero address");
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }

    // Convenience: recover ERC20 tokens accidentally sent to this contract
    function recoverERC20(address tokenAddress, uint256 tokenAmount) external onlyOwner returns (bool) {
        // Note: this contract does not call other tokens, but allow owner to recover stray tokens
        (bool success, bytes memory data) = tokenAddress.call(abi.encodeWithSignature("transfer(address,uint256)", owner, tokenAmount));
        return success && (data.length == 0 || abi.decode(data, (bool)));
    }
}
