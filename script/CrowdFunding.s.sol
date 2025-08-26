// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import "forge-std/Script.sol";
import "../src/CrowdFunding.sol";

contract DeployCrowdFunding is Script {
    function run() external {
        // Load private key from environment
        //uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        // Start broadcasting transactions
        vm.startBroadcast();

        // Deploy the CrowdFunding contract
        CrowdFunding crowdFunding = new CrowdFunding();

        vm.stopBroadcast();
    }
}
