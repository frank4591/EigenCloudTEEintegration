// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

import {Script, console} from "forge-std/Script.sol";
import {stdJson} from "forge-std/StdJson.sol";
import {ITEEServiceRegistry} from "@project/interfaces/ITEEServiceRegistry.sol";

contract DeployContracts is Script {
    using stdJson for string;

    struct Output {
        string name;
        address contractAddress;
    }

    function run(string memory environment, string memory _context) public {
        uint256 deployerPrivateKey = uint256(stdJson.readBytes32(_context, ".context.deployer_private_key"));
        
        // TODO: Replace with actual TEEServiceRegistry address once deployed
        address teeServiceRegistryAddress = address(0x1234567890123456789012345678901234567890);
        
        vm.startBroadcast(deployerPrivateKey);
        console.log("Deployer address:", vm.addr(deployerPrivateKey));

        // Call the shared TEEServiceRegistry to register this AVS
        ITEEServiceRegistry registry = ITEEServiceRegistry(teeServiceRegistryAddress);
        
        console.log("Registering AVS with TEEServiceRegistry at:", teeServiceRegistryAddress);
        registry.registerAVS();
        console.log("AVS registered successfully");

        vm.stopBroadcast();

        // Write the registry address to output for reference
        Output[] memory outputs = new Output[](1);
        outputs[0] = Output({name: "TEEServiceRegistry", contractAddress: teeServiceRegistryAddress});
        _writeOutputToJson(environment, outputs);
    }

    function _writeOutputToJson(string memory environment, Output[] memory outputs) internal {
        if (outputs.length == 0) return;

        string memory addresses = "addresses";
        for (uint256 i = 0; i < outputs.length - 1; i++) {
            vm.serializeAddress(addresses, outputs[i].name, outputs[i].contractAddress);
        }
        addresses = vm.serializeAddress(addresses, outputs[outputs.length - 1].name, outputs[outputs.length - 1].contractAddress);

        string memory chainInfo = "chainInfo";
        chainInfo = vm.serializeUint(chainInfo, "chainId", block.chainid);

        string memory finalJson = "final";
        vm.serializeString(finalJson, "addresses", addresses);
        finalJson = vm.serializeString(finalJson, "chainInfo", chainInfo);

        string memory outputFile = string.concat("script/", environment, "/output/deploy_custom_contracts_l1_output.json");
        vm.writeJson(finalJson, outputFile);
        
        console.log("Deployment output written to:", outputFile);
    }
}
