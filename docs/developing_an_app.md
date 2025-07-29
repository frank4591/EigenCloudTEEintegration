# Developing an Application

## Overview

The TEE AVS template lets you deploy Docker Compose apps in Trusted Execution Environments. You can iterate on the existing randomness beacon app or replace it entirely with your own project.

## Environment Variables

### `MNEMONIC`
- **Source**: Auto-generated during deployment
- **Usage**: Available as environment variable in your containers
- **Purpose**: Derive EVM/Solana addresses and sign transactions
- **Example**: See `docker-compose.yml`. Then use with viem (typescript) library: `mnemonicToAccount(process.env.MNEMONIC)`

### `.env.public` vs `.env.private`
- **`.env.public`**: Plaintext environment variables visible to anyone
  - Use for: Contract addresses, public configuration
  - Example: `RANDOMNESS_BEACON_ADDRESS=0x1234...`
  
- **`.env.private`**: Encrypted with TEE's public key, only decryptable by your TEE
  - Use for: API keys, sensitive configuration
  - Example: `ALCHEMY_API_KEY=your_key_here`

## Development Workflow

### 1. Iterate on Existing App
Edit the app in `app`.

### 2. Replace with New Project
```bash
rm -rf app
mkdir app
cd app
# e.g. for a go application
go mod init github.com/username/app-name
```

### 3. Build and Publish
```bash
# Build your image for linux
docker build -t username/app-name:latest app/ --platform linux/amd64

# Push to public registry  
docker push username/app-name:latest

# Get image digest
docker inspect username/app-name:latest --format='{{.Id}}'
```

### 5. Update docker-compose.yml
Replace the image reference with SHA256-qualified hash:
```yaml
services:
  your-app:
    image: username/app-name@sha256:abc123...
    environment:
      - MNEMONIC=${MNEMONIC}
      - YOUR_CONFIG=${YOUR_CONFIG}
    restart: unless-stopped
```

### 6. Deploy
```bash
# Build with new configuration
devkit avs build --context=testnet

# Publish to TEE
devkit avs release publish \
--context=testnet \
--registry=docker.io/username/app-name
```
## More

### Logging
- Use structured logging for better observability
- Log important state changes and transactions
- Avoid logging sensitive data

### Testing

Test your application locally before deploying to TEE environments. The `docker-compose.local.yml` file provides a template for local development with the same environment structure as production.

```bash
devkit avs run
```

This command:
- Runs `docker-compose.local.yml` by default
- Loads the `MNEMONIC` from `mnemonic.txt` (generated during project initialization)
- Loads both `.env.public` and `.env.private` files
- To use a different compose file: `export COMPOSE_FILE=docker-compose.yml`

## Next Steps

1. Develop and test your app locally
2. Build and push Docker image to registry
3. Update `docker-compose.yml` with image hash
4. Deploy using `devkit avs build` and `devkit avs release publish`
5. Monitor with `make instance/logs`
