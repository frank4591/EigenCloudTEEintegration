// SPDX-License-Identifier: MIT
pragma solidity ^0.8.27;

interface ITEEServiceRegistry {
    /**
     * @dev Register an AVS with the TEE Service Registry
     * This will handle all the necessary EigenLayer registration and setup
     */
    function registerAVS() external;
}
