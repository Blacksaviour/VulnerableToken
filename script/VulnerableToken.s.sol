// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import "forge-std/Script.sol";
import "../src/VulnerableToken.sol";

contract DeployVulnerableToken is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        
        new VulnerableToken(1000000, msg.sender); // Initial supply of 1M
        
        vm.stopBroadcast();
    }
}
