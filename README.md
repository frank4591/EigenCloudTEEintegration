# TEE Compute AVS Template

Deploy Docker Compose apps as single-operator AVSs in Trusted Execution Environments (TEEs).

## Features

- **Cryptographic attestation** in genuine TEE environments
- **Auto-generated keys** for EVM and Solana chains  
- **Secure secrets** within the TEE
- **Economic security** via operator slashing (coming soon)

## Quick Start

### 1. Create Project
```bash
devkit avs create my-app --template-url=https://github.com/Layr-Labs/tee-avs-template
```

### 2. Configure
- Edit `docker-compose.yml` to define your app
- Add public vars to `.env.public`
- Add private vars to `.env.private` (encrypted on build)

### 3. Deploy Contract
Creates TEE instance and generates encryption keys:
```bash
devkit avs deploy contracts l1 --context=testnet --skip-setup
```

### 4. Build & Deploy
```bash
# Build your app
devkit avs build --context=testnet

# Deploy to TEE
devkit avs release publish \
  --upgrade-by-time=[future_unix_timestamp] \
  --context=testnet \
  --registry=docker.io/[username]/[app-name]
```

## Local Development

```bash
# Start test environment
devkit avs devnet start

# Run locally
devkit avs run
```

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
