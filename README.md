# TEE Compute AVS Template

Deploy Docker Compose applications as a single-operator AVSs running in Trusted Execution Environments (TEEs) with liveness guarantees.

## Overview

TEE Compute enables developers to deploy existing Docker Compose applications as AVSs without writing any custom service code. Simply provide your `docker-compose.yml` file and the system handles:

- **Cryptographic attestation** of execution in genuine TEE environments
- **Automatic key generation** for EVM and Solana chains  
- **Secure secret management** within the TEE
- **Economic security** through operator slashing for liveness failures

## Quick Start

### For New Projects

```bash
# Create a new TEE service project
devkit avs create MyTEEApp --template-url https://github.com/Layr-Labs/tee-avs-template

# Publish your compose file
devkit avs publish --context=testnet

# Deploy your compose file to TEE
devkit avs deploy --context=testnet
```

### For Existing Docker Compose Projects

```bash
# Initialize existing project as TEE service
devkit avs init --template-url https://github.com/Layr-Labs/tee-avs-template

# Publish your compose file
devkit avs publish --context=testnet

# Deploy your compose file to TEE
devkit avs deploy --context=testnet
```

### Local Development

```bash
# Run locally (simulated TEE environment)
devkit avs run

# Start local test environment
devkit avs devnet
```

## Architecture

This template provides a Docker Compose-based TEE AVS with:

- **Docker Compose Application**: Your existing application (no code changes needed)
- **TEE Guest Agent**: Handles attestation and secure execution
- **Smart Contracts**: Pre-deployed L1 contracts for AVS registration
- **Cryptographic Attestation**: Intel TDX quotes proving execution integrity

## What You Provide

### Required Files

- **`docker-compose.yml`**: Your application definition
- **`.env`**: Environment variables (optional)

That's it! All cryptographic keys are automatically generated inside the TEE for maximum security.

### Example Structure
```
my-tee-app/
├── docker-compose.yml     # Your application
└── .env                  # Environment variables (optional)
```

### Security Note
**Never send private keys or mnemonics to the TEE**. All cryptographic material is generated inside the secure enclave and never leaves it. The TEE will provide you with:
- Public addresses (EVM and Solana) for receiving funds
- Public encryption key for secure communication
- Attestation proof that keys were generated inside the TEE

## Service Types Supported

- **HTTP Services**: Web APIs, REST endpoints, webhooks
- **Cron Jobs**: Scheduled tasks and batch processing
- **Task-based Execution**: Event-driven processing
- **Background Services**: Databases, message queues, etc.

## TEE Guarantees

### Cryptographic Attestation
Every response from your service includes an Intel TDX attestation quote proving:
- Code executed in genuine TEE hardware
- Application hasn't been tampered with
- Generated keys are secure within the TEE

### Automatic Key Management
Keys are generated inside the TEE and never leave the secure enclave:
- **EVM Address**: Auto-generated Ethereum address for receiving payments
- **Solana Address**: Auto-generated Solana address for cross-chain operations  
- **Encryption Keys**: RSA keypair generated in TEE for secure communication

### Economic Security
- **Liveness Monitoring**: Operator slashed for service downtime
- **Attestation Verification**: Invalid attestations result in slashing
- **No Custom Logic Required**: All slashing conditions handled automatically

## Example Docker Compose

```yaml
version: '3.8'
services:
  web:
    image: nginx:alpine
    ports:
      - "8080:80"
    environment:
      - NODE_ENV=production
  
  redis:
    image: redis:alpine
    ports:
      - "6379:6379"
```

## Deployment Flow

1. **Submit Application**: Upload your docker-compose.yml to TEE infrastructure
2. **TEE Provisioning**: Dedicated TEE instance provisioned for your app
3. **Attestation Setup**: Custom boot image generates and attests to your service
4. **Service Launch**: Your compose services start within the TEE
5. **Continuous Attestation**: Ongoing cryptographic proof of execution integrity
