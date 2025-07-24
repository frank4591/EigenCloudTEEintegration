// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.27;

import { Test, console } from "forge-std/Test.sol";

import { HelloWorldL1 } from "@project/l1-contracts/HelloWorldL1.sol";

contract HelloWorldL1Test is Test {
    HelloWorldL1 public helloWorldL1;
    address public teeWorker;

    function setUp() public {
        teeWorker = makeAddr("teeWorker");
        helloWorldL1 = new HelloWorldL1(teeWorker);
    }

    function testSubmitTask() public {
        bytes memory taskData = abi.encode("test");
        uint256 taskId = helloWorldL1.submitTask(taskData);
        assertEq(taskId, 0);
    }

    function testCompleteTask() public {
        vm.prank(teeWorker);
        helloWorldL1.completeTask(0, abi.encode("result"));
    }
}
