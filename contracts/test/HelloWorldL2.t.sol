// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.27;

import { Test, console } from "forge-std/Test.sol";

import { HelloWorldL2 } from "@project/l2-contracts/HelloWorldL2.sol";

contract HelloWorldL2Test is Test {
    HelloWorldL2 public helloWorldL2;
    address public teeWorker;

    function setUp() public {
        teeWorker = makeAddr("teeWorker");
        helloWorldL2 = new HelloWorldL2(teeWorker);
    }

    function testSubmitTask() public {
        bytes memory taskData = abi.encode("test");
        uint256 taskId = helloWorldL2.submitTask(taskData);
        assertEq(taskId, 0);
    }

    function testCompleteTask() public {
        vm.prank(teeWorker);
        helloWorldL2.completeTask(0, abi.encode("result"));
    }
}
