# Contracts Directory (Optional)

This directory contains optional smart contracts for your TEE application. 

## Do I need to use this?

**Most likely not!** If you just want to run your Docker Compose application inside a TEE, you can completely ignore this contracts directory.

## When would I use this?

You only need smart contracts if your TEE worker needs to:
- Listen to blockchain events (like user task submissions)
- Write results back to the blockchain
- Verify proofs or attestations on-chain
- Interact with other smart contracts

## What's included?

We provide simple example contracts:
- `HelloWorldL1.sol` - Example L1 contract that emits events and accepts TEE results
- `HelloWorldL2.sol` - Example L2 contract with the same functionality

These are just examples to show the pattern. You would replace them with your own contracts.

## How to deploy contracts

If you decide you need contracts:

1. Set the TEE worker address as an environment variable:
   ```bash
   export TEE_WORKER_ADDRESS=0x... # Your TEE worker address
   ```

2. Deploy your contracts:
   ```bash
   # Deploy to L1
   forge script script/DeployMyL1Contracts.s.sol --rpc-url $L1_RPC_URL --broadcast

   # Deploy to L2
   forge script script/DeployMyL2Contracts.s.sol --rpc-url $L2_RPC_URL --broadcast
   ```

3. Use the deployed contract addresses in your TEE application

## For most users

If you're just running a regular application in a TEE and don't need blockchain interaction, you can:
- Delete this entire contracts directory
- Focus on your Docker Compose setup
- Skip all contract deployment steps

The TEE infrastructure will work perfectly fine without any custom contracts!
