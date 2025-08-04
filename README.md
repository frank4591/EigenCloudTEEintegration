# TEE Compute AVS Template

Deploy containerized applications in Trusted Execution Environments (TEEs) with the censorship resistance and governance guarantees of building onchain. Your Docker Compose configurations define the containers that will run securely within the TEE. 

TEEs provide cryptographic proof that your code is running unmodified in a secure, isolated environment, while liveness guarantees ensure your application cannot be censored or otherwise taken down. [Learn more about TEE security guarantees →](https://a16zcrypto.com/posts/article/trusted-execution-environments-tees-primer/)

## Features

- **Cryptographic attestation** in genuine TEE environments
- **Auto-generated keys** for EVM and Solana chains  
- **Secure secrets** within the TEE
- **Liveness guarantees** via operator slashing (coming soon)

## Quick Start - Run the Randomness Beacon app

We'll deploy a randomness beacon - a service that continuously generates and publishes verifiable random numbers onchain. The term "beacon" refers to its role as a reliable, always-available source of randomness that other contracts can reference.

### Prerequisites

Before starting, ensure you have the following:

**Required:**
- **Sepolia ETH** (minimum 0.05 ETH recommended) for gas fees and funding your TEE address
  - Get testnet ETH from [Google Cloud Sepolia Faucet](https://cloud.google.com/application/web3/faucet/ethereum/sepolia) or [Alchemy Sepolia Faucet](https://sepoliafaucet.com/)
- **Docker** with a Docker Hub account for publishing images
  - [Install Docker](https://docs.docker.com/get-docker/) and create a [Docker Hub account](https://hub.docker.com/)
  - Run `docker login` before deployment
- **[Devkit CLI](https://github.com/Layr-Labs/devkit-cli)** - Install with:
  ```bash
  curl -fsSL https://raw.githubusercontent.com/Layr-Labs/devkit-cli/tee-mvp/install-devkit.sh | bash
  ```
  > **⚠️ Note:** Exact version required - use the installation script above. If `devkit` command is not found after installation, add `$HOME/bin` to your PATH:
  > ```bash
  > export PATH="$HOME/bin:$PATH"
  > echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc  # or ~/.zshrc for zsh
  > ```

**Optional (but recommended):**
- **Etherscan API Key** for contract verification - [Get API key](https://etherscan.io/apis)
- **Alchemy API Key** for reliable RPC access - [Get API key](https://dashboard.alchemy.com/)

### 1. Create project
```bash
# Create a TEE-based AVS project with TypeScript template
# --arch tee: Specifies Trusted Execution Environment architecture
# --lang ts: Uses TypeScript language template (go, python, etc. coming soon)
devkit avs create --arch tee --lang ts my-app
```

### 2. Create instances

Add your deployer private key to `config/contexts/testnet.yaml`. The deployer needs Sepolia ETH for gas.

> **ℹ️ TEE Instance Details:** Your application will run in a Google Cloud TEE (Trusted Execution Environment) instance, providing hardware-level security guarantees and cryptographic attestation of code execution.
```bash
# Deploy TEE instance and generate secure keys
devkit avs deploy contracts l1 --context=testnet

# View your instance details
make instance/describe

# Get your TEE-generated addresses
make instance/keys
```

Your TEE now has its own address that only it can control:
```
TEE-Generated Addresses (BIP39):
EVM Address: 0xa67578ec38d9d97c6d6e181a51bb2ad49a6b2f38
```

> **ℹ️ Note:** The mnemonic which can be used to derive EVM or SVM addresses is provided as `MNEMONIC` environment variable to your docker compose file.

### 3. Deploy Smart Contract

Fund your TEE's address:
```bash
cast send --private-key <DEPLOYER_PRIVATE_KEY> --rpc-url <SEPOLIA_RPC> <TEE_EVM_ADDRESS>  --value=0.1ether
```
Deploy the RandomnessBeacon contract:
```bash
cd contracts
forge script --rpc-url <SEPOLIA_RPC> --private-key <DEPLOYER_PRIVATE_KEY> --verify --etherscan-api-key <ETHERSCAN_API_KEY> script/RandomnessBeacon.s.sol --broadcast --sig "run(address)" <TEE_EVM_ADDRESS>
```
You can drop `--verify --etherscan-api-key <ETHERSCAN_API_KEY>` if you don't have an etherscan api key, your contract will just not be verified.

Copy the contract address from `contracts/outputs/testnet/deploy_randomness_beacon_output.json` and set it as `RANDOMNESS_BEACON_ADDRESS` in `.env.public`.

```bash
cd .. # Return to root directory
```

> **ℹ️ Note:** Environment variables in `.env.public` viewable publicly in plaintext, environment variables in `.env.private` are encrypted with the TEE's own public key so that only the TEE can decrypt them


### 4. Deploy Your App

> **⚠️ Note:** Make sure you are logged into docker before proceeding via `docker login`

Add your `ALCHEMY_API_KEY` to `.env.private`.
```bash
# Build your app (compose + env files)
devkit avs build --context=testnet

# Deploy to TEE by publishing artifacts to your docker registry
devkit avs release publish \
--context=testnet \
--registry=docker.io/[your_username]/randomness-beacon
```

Watch it work:
```bash
make instance/logs
```

**View startup attestations:**
```bash
# Get the TDX attestation quote proving your code is running in a genuine TEE
make instance/attestation
```

> **ℹ️ Note:** The TEE runs the Docker image built from your `/app` directory with cryptographic attestation of code integrity.

Example output:
```
═══════════════════════════════════════════════════════════════════
  TEE AVS Instance Logs - Context: testnet
═══════════════════════════════════════════════════════════════════

Instance: tee-avs-e051942c-747692
Public IP: 35.185.78.186
AVS Address: 0xE051942ccf46a393591C3045c6d72d68E8385266

Fetching logs...
═══════════════════════════════════════════════════════════════════
randomness-beacon-1  | 
randomness-beacon-1  | > mnemonic-signer@1.0.0 start
randomness-beacon-1  | > node dist/index.js
randomness-beacon-1  | 
randomness-beacon-1  | Initializing mnemonic signer...
randomness-beacon-1  | RandomnessBeacon address: 0x24d2f370dBcE302a8C633454A11Bc8976e13BE92
randomness-beacon-1  | RPC URL: https://eth-sepolia.g.alchemy.com/v2/qb5CXm9pB1ivADYAg54cPIK843IkNpPd
randomness-beacon-1  | Account address: 0xa67578EC38d9d97c6d6E181a51bB2aD49a6B2F38
randomness-beacon-1  | Starting random number generation and posting to chain...
randomness-beacon-1  | 
randomness-beacon-1  | ---
randomness-beacon-1  | Timestamp: 2025-07-29T01:48:07.282Z
randomness-beacon-1  | Random uint128: 279295855842373562695642789128392329709
randomness-beacon-1  | Random uint128 (hex): 0xd21e6cdaa0f0ad4811925e4d100ac9ed
randomness-beacon-1  | Posting to RandomnessBeacon at 0x24d2f370dBcE302a8C633454A11Bc8976e13BE92...
randomness-beacon-1  | Transaction hash: 0x1a0a6523ac749caa96622e4eb5f607a36e15f497b53147c12b11814e966fbb93
```

Navigate to the txhash in a Sepolia block explorer and see that your instance is generating random numbers and constantly seeding the RandomnessBeacon contract with it.

### 5. TEE Metadata & Management

**View detailed instance information:**
```bash
# Get comprehensive instance metadata including security details
make instance/describe
```

This shows TEE security attestation details, instance configuration, and operational status.

### 6. Iterate

To build an application view [developing an app](./docs/developing_an_app.md).

## Current Limitations

- Only startup is attested (response attestation coming soon)
- No external port exposure
- Economic security/slashing not yet implemented
