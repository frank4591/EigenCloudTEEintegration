# TEE Compute AVS Template

Deploy Docker Compose apps as single-operator AVSs in Trusted Execution Environments (TEEs).

## Features

- **Cryptographic attestation** in genuine TEE environments
- **Auto-generated keys** for EVM and Solana chains  
- **Secure secrets** within the TEE
- **Economic security** via operator slashing (coming soon)

## Quick Start

### Prerequisites:
Install Devkit CLI:
```bash
curl -fsSL https://raw.githubusercontent.com/Layr-Labs/devkit-cli/tee-mvp/install-devkit.sh | bash
```

> **⚠️ Note:** Exact version required - use the installation script above.

### 1. Create Project
```bash
devkit avs create --template-url=https://github.com/Layr-Labs/tee-avs-template --template-version=master my-app
```

### 2. Configure
- Edit `docker-compose.yml` to define your app
- Add public vars to `.env.public`
- Add private vars to `.env.private` (encrypted on build)

### 3. Deploy Contract

> **⚠️ Important:** You must populate a deployer private key in `[project]/config/contexts/testnet.yaml` prior to running this step. The deployer should have ETH for gas on the Sepolia testnet.

Creates TEE instance and generates encryption keys:
```bash
devkit avs deploy contracts l1 --context=testnet
```

### 4. Build & Deploy
```bash
# Build your app
devkit avs build --context=testnet

# Deploy to TEE
devkit avs release publish \
  --context=testnet \
  --registry=docker.io/[username]/[app-name]
```

## Local Development

```bash
# Start test environment (OPTIONAL - only needed if you want to run against a forked test environment using anvil)
# If you want to run against devnet, first set this environment variable, which is required for this template:
export SKIP_DEVNET_FUNDING=true
devkit avs devnet start

# Run locally (can be run with or without devnet)
devkit avs run
```

## Managing TEE Instances

Use these commands to monitor and manage your deployed TEE instances:

### View Instance Information
```bash
# Show detailed information about your TEE instance
make instance/describe

# Use a different context (default: testnet)
make instance/describe CONTEXT=mainnet
```

This displays:
- Instance ID, name, and status
- Machine type and zone
- Public IP address
- AVS and admin addresses
- Creation timestamp

### View Instance Logs
```bash
# Stream logs from your running TEE instance
make instance/logs

# Use a different context
make instance/logs CONTEXT=mainnet
```

This fetches real-time logs from your TEE instance's guest agent.

### View Instance Keys
```bash
# Display TEE-generated keys and addresses
make instance/keys

# Use a different context
make instance/keys CONTEXT=mainnet
```

This displays:
- AVS configuration addresses
- TEE-generated EVM and Solana addresses (BIP39 derived)
- AGE public key used to encrypt .env.private variables

### View Attestation Quote
```bash
# Display the TDX attestation quote
make instance/attestation

# Use a different context
make instance/attestation CONTEXT=mainnet
```

This shows the Intel TDX quote that cryptographically attests to:
- TEE-generated addresses
- Encryption keys
- Docker Compose application hash

**Note**: For local development (`CONTEXT=devnet`), these commands show appropriate messages since devnet runs locally without TEE features.

## Architecture

- **Docker Compose Application**: Your existing application
- **TEE Guest Agent**: Handles attestation and secure execution
- **Smart Contracts**: Pre-deployed L1 contracts for AVS registration
- **Intel TDX**: Provides cryptographic proof of execution integrity

## Service Types Supported

Services run internally with no external port exposure:

- **Cron Jobs**: Scheduled tasks and batch processing
- **Background Workers**: Queue processors, event handlers
- **Outbound Services**: Services that make external API calls
- **Internal Services**: Databases, caches, message queues for app use

## Current Limitations

- Only startup is attested (response attestation coming post-MVP)
- No external port exposure
- Economic security/slashing not yet implemented
