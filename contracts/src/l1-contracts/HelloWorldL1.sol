// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

contract HelloWorldL1 {
    // Event that TEE workers can listen to on L1
    event TaskSubmitted(uint256 indexed taskId, address indexed submitter, bytes data);
    event TaskCompleted(uint256 indexed taskId, bytes result);

    address public immutable teeWorker;
    uint256 public nextTaskId;

    constructor(address _teeWorker) {
        teeWorker = _teeWorker;
    }

    // Submit a task - emits event for TEE to process
    function submitTask(bytes memory data) external returns (uint256 taskId) {
        taskId = nextTaskId++;
        emit TaskSubmitted(taskId, msg.sender, data);
    }

    // Complete a task - called by TEE worker
    function completeTask(uint256 taskId, bytes memory result) external {
        require(msg.sender == teeWorker, "Only TEE worker");
        emit TaskCompleted(taskId, result);
    }
}
