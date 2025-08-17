// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/VulnerableToken.sol";

contract VulnerableTokenTest is Test {
    VulnerableToken token;
    address public owner = address(0x1);
    address public user1 = address(0x2);
    address public user2 = address(0x3);
    address public feeReceiver = address(0x4);
    uint256 public constant INITIAL_SUPPLY = 1000 ether;

    function setUp() public {
        vm.prank(owner);
        token = new VulnerableToken(INITIAL_SUPPLY, feeReceiver);
    }

    // Test 1: Verify constructor vulnerabilities (typos)
    function testConstructorVulnerabilities() public {
        // Test misspelled owner variable (vulnerability 8)
        assertEq(token.oWner(), owner); // Should be 'owner' not 'oWner'
        assertEq(token.getOwner(), owner); // Returns misspelled variable (vulnerability 8)
        
        // Test feeReceiver typo in constructor (vulnerability 5)
        assertEq(token.feeReceiver(), feeReceiver);
    }

    // Test 2: Missing access control in mint() (vulnerability 1)
    function testMintNoAccessControl() public {
        uint256 mintAmount = 100 ether;
        
        // User1 (not owner) can mint tokens
        vm.prank(user1);
        token.mint(user1, mintAmount);
        
        assertEq(token.balances(user1), mintAmount);
        assertEq(token.totalSupply(), INITIAL_SUPPLY + mintAmount);
    }

    // Test 3: Approve without balance check (vulnerability 2)
    function testApproveWithoutBalanceCheck() public {
        uint256 approveAmount = 500 ether;
        
        // User1 approves more than they have
        vm.prank(user1);
        token.approve(user2, approveAmount);
        
        assertEq(token.allowances(user1, user2), approveAmount);
    }

    // Test 4: Approval frontrunning vulnerability (vulnerability 3)
    function testAllowanceFrontrunning() public {
        uint256 initialAllowance = 100 ether;
        uint256 increaseAmount = 50 ether;
        
        // Set initial allowance
        vm.prank(user1);
        token.approve(user2, initialAllowance);
        
        // Increase allowance
        vm.prank(user1);
        token.increaseAllowance(user2, increaseAmount);
        
        assertEq(token.allowances(user1, user2), initialAllowance + increaseAmount);
    }

    // Test 5: Check-effect inconsistency in transfer (vulnerability 4)
    function testTransferOrderInconsistency() public {
        uint256 transferAmount = 100 ether;
        
        // Give user1 some balance first
        vm.prank(owner);
        token.transfer(user1, transferAmount);
        
        // Test transfer with wrong order
        vm.prank(user1);
        token.transfer(user2, transferAmount / 2);
        
        assertEq(token.balances(user1), transferAmount / 2);
        assertEq(token.balances(user2), transferAmount / 2);
    }

    // Test 6: Fake burn doesn't reduce totalSupply (vulnerability 6)
    function testFakeBurn() public {
        uint256 burnAmount = 100 ether;
        
        // Give user1 some balance first
        vm.prank(owner);
        token.transfer(user1, burnAmount);
        
        uint256 currentSupply = token.totalSupply();
        
        // Burn tokens
        vm.prank(user1);
        token.burn(burnAmount);
        
        // Balance decreased but totalSupply didn't
        assertEq(token.balances(user1), 0);
        assertEq(token.totalSupply(), currentSupply); // Should decrease but doesn't
    }

    // Test 7: Free token exploit (vulnerability 7)
    function testFreeTokenExploit() public {
        uint256 initialUserBalance = token.balances(user1);
        uint256 currentSupply = token.totalSupply();
        
        // Anyone can get free tokens
        vm.prank(user1);
        token.getFreeTokens();
        
        assertEq(token.balances(user1), initialUserBalance + 100);
        assertEq(token.totalSupply(), currentSupply + 100);
    }

    // Additional test to verify initial setup
    function testInitialState() public {
        assertEq(token.oWner(), owner);
        assertEq(token.balances(owner), INITIAL_SUPPLY);
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
        assertEq(token.feeReceiver(), feeReceiver);
    }
}