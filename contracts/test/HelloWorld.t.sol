// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.27;

import { Test, console } from "forge-std/Test.sol";

import { HelloWorld } from "@project/HelloWorld.sol";

contract HelloWorldTest is Test {
    HelloWorld public helloWorld;
    address public teeWorker;

    function setUp() public {
        teeWorker = makeAddr("teeWorker");
        helloWorld = new HelloWorld(teeWorker);
    }

    function testSubmitTask() public {
        bytes memory taskData = abi.encode("test");
        uint256 taskId = helloWorld.submitTask(taskData);
        assertEq(taskId, 0);
    }

    function testCompleteTask() public {
        vm.prank(teeWorker);
        helloWorld.completeTask(0, abi.encode("result"));
    }
}
