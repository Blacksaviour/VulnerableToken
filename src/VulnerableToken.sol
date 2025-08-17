
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract VulnerableToken {
    // 5) constructor-mistyping & 8) constructor-naming-error
    address public oWner; // Typo in variable name (should be 'owner')
    mapping(address => uint256) public balances;
    mapping(address => mapping(address => uint256)) public allowances;
    uint256 public totalSupply;
    address public feeReceiver;

    // 5) constructor-mistyping - Wrong parameter name (reciever vs receiver)
    constructor(uint256 initialSupply, address feeReciever) {
        oWner = msg.sender; // 8) Misspelled variable assignment
        balances[msg.sender] = initialSupply;
        totalSupply = initialSupply;
        feeReceiver = feeReciever; // 5) Typo in parameter name
    }

    // 1) allowAnyone - Missing access control
    function mint(address to, uint256 amount) external {
        // BUG: No owner check
        balances[to] += amount;
        totalSupply += amount;
    }

    // 2) approve-with-balance-verify - Approve without balance check
    function approve(address spender, uint256 amount) external returns (bool) {
        // BUG: Doesn't verify caller has sufficient balance
        allowances[msg.sender][spender] = amount;
        return true;
    }

    // 3) re-approve - Approval frontrunning vulnerability
    function increaseAllowance(address spender, uint256 addedValue) external returns (bool) {
        // BUG: No protection against frontrunning
        allowances[msg.sender][spender] += addedValue;
        return true;
    }

    // 4) check-effect-inconsistency - Wrong order of operations
    function transfer(address to, uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        
        balances[to] += amount; // BUG: Effects before checks
        balances[msg.sender] -= amount; // Should come first
    }

    // 6) fake-burn - Burn doesn't actually reduce totalSupply
    function burn(uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        balances[msg.sender] -= amount;
        // BUG: Missing totalSupply reduction
    }

    // 7) getToken-anyone - Free token exploit
    function getFreeTokens() external {
        // BUG: No limits or access control
        balances[msg.sender] += 100;
        totalSupply += 100; // This actually makes inflation worse
    }

    // Helper function showing 8) constructor-naming-error
    function getOwner() external view returns (address) {
        return oWner; // BUG: Returns misspelled variable
    }
}