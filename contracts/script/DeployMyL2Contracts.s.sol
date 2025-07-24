// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.27;

import { Script, console } from "forge-std/Script.sol";
import { stdJson } from "forge-std/StdJson.sol";

import { HelloWorldL2 } from "@project/l2-contracts/HelloWorldL2.sol";

contract DeployMyL2Contracts is Script {
    using stdJson for string;

    struct Context {
        address avs;
        uint256 deployerPrivateKey;
        address teeWorker;
    }

    struct Output {
        string name;
        address contractAddress;
    }

    function run(string memory environment, string memory _context) public {
        // Read the context
        Context memory context = _readContext(_context);

        vm.startBroadcast(context.deployerPrivateKey);
        console.log("Deployer address:", vm.addr(context.deployerPrivateKey));

        // Deploy HelloWorldL2 with TEE worker from environment variable
        HelloWorldL2 helloWorldL2 = new HelloWorldL2(context.teeWorker);
        console.log("HelloWorldL2 deployed to:", address(helloWorldL2));
        console.log("TEE Worker address:", context.teeWorker);

        vm.stopBroadcast();

        // Write to output file
        Output[] memory outputs = new Output[](1);
        outputs[0] = Output({ name: "HelloWorldL2", contractAddress: address(helloWorldL2) });
        _writeOutputToJson(environment, outputs);
    }

    function _readContext(string memory _context) internal view returns (Context memory) {
        // Parse the context
        Context memory context;
        context.avs = stdJson.readAddress(_context, ".context.avs.address");
        context.deployerPrivateKey =
            uint256(stdJson.readBytes32(_context, ".context.deployer_private_key"));
        // Read TEE worker address from environment variable
        context.teeWorker = vm.envAddress("TEE_WORKER_ADDRESS");

        return context;
    }

    function _writeOutputToJson(string memory environment, Output[] memory outputs) internal {
        uint256 length = outputs.length;

        if (length > 0) {
            // Add the addresses object
            string memory addresses = "addresses";

            for (uint256 i = 0; i < outputs.length - 1; i++) {
                vm.serializeAddress(addresses, outputs[i].name, outputs[i].contractAddress);
            }
            addresses = vm.serializeAddress(
                addresses, outputs[length - 1].name, outputs[length - 1].contractAddress
            );

            // Add the chainInfo object
            string memory chainInfo = "chainInfo";
            chainInfo = vm.serializeUint(chainInfo, "chainId", block.chainid);

            // Finalize the JSON
            string memory finalJson = "final";
            vm.serializeString(finalJson, "addresses", addresses);
            finalJson = vm.serializeString(finalJson, "chainInfo", chainInfo);

            // Write to output file
            string memory outputFile = string.concat(
                "script/", environment, "/output/deploy_custom_contracts_l2_output.json"
            );
            vm.writeJson(finalJson, outputFile);
        }
    }
}
