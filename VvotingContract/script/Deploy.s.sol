// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../src/VotingContract.sol";

contract DeployScript is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        
        VotingContract votingContract = new VotingContract();
        
        console.log("VotingContract deployed at:", address(votingContract));
        
        vm.stopBroadcast();
    }
}
