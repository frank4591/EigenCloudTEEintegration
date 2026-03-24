# **TEE AVS Real-World Examples on Public Datasets**
## *SoraChain AI × EigenCompute Partnership*

Ready-to-deploy example applications that demonstrate **cloud-scale programmability** with **crypto-scale verifiability** using SoraChain AI's federated learning framework within EigenCompute's Trusted Execution Environments.

---

## 🎯 **Example Applications Overview**

This document provides three production-ready examples that you can run immediately using public datasets:

1. **🏥 Distributed Medical Diagnosis Network** - Federated learning on medical imaging
2. **🏦 Decentralized Credit Scoring System** - Privacy-preserving financial predictions  
3. **🏢 Global Climate Prediction Network** - Collaborative weather forecasting

Each example includes:
- ✅ Dataset sources (public, ready to download)
- ✅ Architecture diagrams
- ✅ Deployment pipeline
- ✅ Smart contract specifications
- ✅ Monitoring and verification

---

## 📊 **Example 1: Distributed Medical Diagnosis Network**

### **Problem Statement**
Multiple hospitals want to collaboratively train AI models for medical image diagnosis without sharing sensitive patient data.

### **Solution**
- **Training**: Each hospital trains locally on their own patient data
- **Aggregation**: TEE securely aggregates model updates using federated learning
- **Inference**: Verifiable inference with cryptographic attestation
- **Audit**: All model versions and predictions logged onchain

### **Dataset**
**MIMIC-CXR Database** (MIT Computational Physiology Laboratory)
- **Source**: https://physionet.org/content/mimic-cxr/2.0.0/
- **Size**: ~377,110 chest X-rays from 65,379 patients
- **Labels**: Clinical observations (findings, impressions)
- **Format**: DICOM images with structured metadata
- **Usage**: Perfect for federated learning across hospital simulation

**Public Alternative**: **CheXpert Dataset**
- Source: https://stanfordmlgroup.github.io/competitions/chexpert/
- Size: 224,316 chest radiographs
- Pre-processed and labeled

### **Architecture**

```
┌──────────────────────────────────────────────────────────────────┐
│                    Onchain Registry Layer                         │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ MedicalDiagnosisRegistry.sol                              │ │
│  │  - Model rounds (aggregated model hash per round)        │ │
│  │  - Inference records (hash → prediction mapping)          │ │
│  │  - Hospital participation logs                            │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
                           ▲
                           │ Verifiable Transactions
                           │
┌──────────────────────────────────────────────────────────────────┐
│                  EigenCompute TEE Aggregator                      │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ FederatedLearningAggregator (TypeScript)                   │ │
│  │                                                             │ │
│  │  Workflow:                                                 │ │
│  │  1. Poll for encrypted model updates from hospitals        │ │
│  │  2. Decrypt (inside TEE)                                   │ │
│  │  3. Aggregate using FedAvg                                │ │
│  │  4. Calculate aggregated model hash                       │ │
│  │  5. Post to chain: round, hash, timestamp                 │ │
│  │  6. Distribute aggregated model back                      │ │
│  │  7. Run verifiable inference                              │ │
│  │  8. Post predictions with attestation                     │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
                           ▲
                           │ Encrypted Updates
                           │
┌──────────────────────────────────────────────────────────────────┐
│              SoraChain Federated Learning Agents                  │
│                                                                   │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │Hospital Node│  │Hospital Node│  │Hospital Node│             │
│  │   (AWS)     │  │   (Azure)   │  │   (GCP)     │             │
│  │             │  │             │  │             │             │
│  │ • Downloads │  │ • Downloads │  │ • Downloads │             │
│  │   MIMIC-CXR │  │   MIMIC-CXR │  │   MIMIC-CXR │             │
│  │   subset    │  │   subset    │  │   subset    │             │
│  │             │  │             │  │             │             │
│  │ • Trains    │  │ • Trains    │  │ • Trains    │             │
│  │   ResNet50  │  │   ResNet50  │  │   ResNet50  │             │
│  │   locally   │  │   locally   │  │   locally   │             │
│  │             │  │             │  │             │             │
│  │ • Encrypts  │  │ • Encrypts  │  │ • Encrypts  │             │
│  │   updates   │  │   updates   │  │   updates   │             │
│  │ • Uploads   │  │ • Uploads   │  │ • Uploads   │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
└──────────────────────────────────────────────────────────────────┘
```

### **Technical Specifications**

#### **Model Architecture**
- **Base Model**: ResNet50 pre-trained on ImageNet
- **Task**: Multi-label classification (14 pathological findings)
- **Input**: 224×224 chest X-ray images
- **Output**: Binary predictions for 14 conditions

#### **Federated Learning Setup**
- **Algorithm**: Federated Averaging (FedAvg)
- **Clients**: 10 simulated hospitals
- **Aggregation**: Weighted average based on dataset size
- **Round Duration**: 5-10 epochs per client
- **Convergence**: 20-30 rounds

#### **Smart Contract: MedicalDiagnosisRegistry**
```solidity
// Key functions:
- registerAggregatedModel(uint256 round, bytes32 modelHash, uint256 participants)
- postInference(bytes32 modelHash, bytes32 inputHash, string prediction, uint256 confidence)
- getModel(uint256 round) → AggregatedModel
- verifyInferenceIntegrity(bytes32 inputHash, bytes32 modelHash) → bool
```

### **Deployment Steps**

#### **Step 1: Dataset Preparation**
```bash
# Download MIMIC-CXR from PhysioNet (requires credentialized access)
# Public alternative: CheXpert
wget https://download.cxr.stanford.edu/CHEXPERT_DATASET.zip

# Process and split for federated learning
python data_preprocessing.py --dataset chexpert --split federated
# Creates 10 hospital subsets with ~22K images each
```

#### **Step 2: Hospital Node Setup** (SoraChain)
```python
# Each hospital node runs locally
# app/hospital_node.py

from sorachain import FederatedClient
import torch
import torchvision

# Initialize federated client
client = FederatedClient(
    node_id='hospital_0',
    data_path='./local_data/chest_xrays/',
    model=torchvision.models.resnet50(pretrained=True),
    num_classes=14
)

# Local training round
for epoch in range(5):
    client.train_epoch()
    
# Get local model weights
local_weights = client.get_model_weights()

# Encrypt and upload
encrypted_updates = client.encrypt_updates(local_weights)
client.upload_to_aggregator(encrypted_updates)
```

#### **Step 3: TEE Aggregator Setup** (EigenCompute)
```bash
# Deploy TEE instance
devkit avs deploy contracts l1 --context=testnet

# Configure environment
echo "
SORACHAIN_STORAGE_URL=https://storage.example.com
MIN_CLIENTS=10
AGGREGATION_METHOD=fedavg
MODEL_ARCHITECTURE=resnet50
MIMIC_STORAGE_URL=https://physionet.org/files/mimic-cxr/
" >> .env.private

echo "
MEDICAL_DIAGNOSIS_REGISTRY_ADDRESS=0x...
RPC_URL=https://eth-sepolia.g.alchemy.com/v2/...
" >> .env.public
```

#### **Step 4: Deploy Smart Contract**
```bash
cd contracts
forge script script/DeployMedicalDiagnosisRegistry.s.sol \
  --rpc-url <SEPOLIA_RPC> \
  --private-key <DEPLOYER_KEY> \
  --broadcast
```

#### **Step 5: Build and Deploy TEE Aggregator**
```bash
# Build Docker image with aggregation logic
docker build -t yourusername/medical-fl-aggregator app/ --platform linux/amd64
docker push yourusername/medical-fl-aggregator:latest

# Deploy to TEE
devkit avs release publish \
  --context=testnet \
  --registry=docker.io/yourusername/medical-fl-aggregator
```

#### **Step 6: Run Federated Training**
```bash
# Start hospital nodes (10 parallel processes)
for i in {0..9}; do
  python app/hospital_node.py --node_id hospital_${i} &
done

# Monitor TEE aggregator
make instance/logs

# View attestation
make instance/attestation
```

### **Expected Results**
- **Training**: Converges in ~30 rounds (~3-6 hours)
- **Model Performance**: AUC-ROC > 0.85 for top pathologies
- **Onchain Records**: Every aggregated model hash stored immutably
- **Attestation**: Cryptographic proof of code execution in TEE

---

## 🏦 **Example 2: Decentralized Credit Scoring System**

### **Problem Statement**
Financial institutions need to collaborate on fraud detection while keeping customer data private and complying with regulations.

### **Solution**
- **Distributed Training**: Banks train locally on transaction data
- **Privacy-Preserving Aggregation**: TEE securely combines model updates
- **Verifiable Scoring**: Credit decisions logged onchain with attestation
- **Compliance**: Full audit trail for regulatory requirements

### **Dataset**
**Home Credit Default Risk Dataset** (Kaggle)
- **Source**: https://www.kaggle.com/c/home-credit-default-risk/data
- **Size**: 307,507 loan applications
- **Features**: 122 features (demographics, credit history, etc.)
- **Target**: Binary classification (default risk)
- **Download**: `kaggle competitions download -c home-credit-default-risk`

**Alternative Dataset**: **Give Me Some Credit** (UCI)
- Source: https://www.kaggle.com/datasets/andrewmvd/credit-risk-customers
- Size: 150,000 records
- Format: CSV

### **Architecture**

```
┌──────────────────────────────────────────────────────────────────┐
│                   CreditScoringRegistry.sol                      │
│  - Model versions                                                │
│  - Inference requests (anonymized hash → risk score)             │
│  - Approval/rejection events                                    │
│  - Regulatory compliance logs                                    │
└──────────────────────────────────────────────────────────────────┘
                           ▲
                           │
┌──────────────────────────────────────────────────────────────────┐
│              TEE Credit Scoring Aggregator                        │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ Workflow:                                                  │ │
│  │ 1. Aggregate bank model updates (FedAvg)                  │ │
│  │ 2. Post aggregated model hash to chain                    │ │
│  │ 3. Receive inference requests (encrypted features)        │ │
│  │ 4. Run scoring inside TEE                                  │ │
│  │ 5. Post: requestHash → riskScore → decision                │ │
│  │ 6. Generate attestation quote                              │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
                           ▲
                           │ Encrypted Feature Vectors
                           │
┌──────────────────────────────────────────────────────────────────┐
│                SoraChain Bank Nodes                               │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │  Bank A     │  │  Bank B     │  │  Bank C     │             │
│  │             │  │             │  │             │             │
│  │ • Home      │  │ • Credit    │  │ • Loan      │             │
│  │   Credit    │  │   Card      │  │   Default   │             │
│  │   dataset   │  │   dataset   │  │   dataset   │             │
│  │             │  │             │  │             │             │
│  │ • Train     │  │ • Train     │  │ • Train     │             │
│  │   XGBoost   │  │   XGBoost   │  │   XGBoost   │             │
│  │   models    │  │   models    │  │   models    │             │
│  │             │  │             │  │             │             │
│  │ • Encrypt   │  │ • Encrypt   │  │ • Encrypt   │             │
│  │   upload    │  │   upload    │  │   upload    │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
└──────────────────────────────────────────────────────────────────┘
```

### **Technical Specifications**

#### **Model Architecture**
- **Algorithm**: Federated XGBoost or Federated Random Forest
- **Features**: 122 numerical/categorical
- **Task**: Binary classification (default: yes/no)
- **Optimization**: Gradient boosting with early stopping

#### **Federated Setup**
- **Clients**: 5-10 banks
- **Aggregation**: Secure averaging of model parameters
- **Privacy**: Differential privacy noise injection
- **Round Duration**: Full dataset pass
- **Convergence**: 15-20 rounds

### **Deployment**

#### **Dataset Preparation**
```bash
# Download Home Credit dataset
kaggle competitions download -c home-credit-default-risk

# Extract and process
unzip home-credit-default-risk.zip
python data_preprocessing.py \
  --dataset home_credit \
  --split bank \
  --num_banks 10 \
  --differential_privacy 0.1
```

#### **TEE Aggregator Configuration**
```bash
echo "
KAGGLE_API_KEY=your_key
MIN_BANKS=5
AGGREGATION_METHOD=fedavg
MODEL_TYPE=xgboost
DIFFERENTIAL_PRIVACY=True
EPSILON=0.1
" >> .env.private
```

### **Expected Results**
- **Training**: Converges in 15-20 rounds
- **Performance**: AUC > 0.75 for default prediction
- **Privacy**: Differential privacy guaranteed
- **Audit Trail**: All decisions logged with model hash

---

## 🌍 **Example 3: Global Climate Prediction Network**

### **Problem Statement**
Weather stations worldwide need to collaborate on climate prediction while keeping local sensor data private.

### **Solution**
- **Distributed Forecasting**: Each station trains on local weather history
- **Global Model**: TEE aggregates region-specific models
- **Verifiable Predictions**: Weather forecasts logged onchain
- **Research**: Enables climate research without centralizing data

### **Dataset**
**NOAA Global Surface Summary of Day (GSOD)**
- **Source**: https://www.ncei.noaa.gov/data/global-summary-of-the-day/
- **Size**: 2000+ stations, 100+ years of data
- **Format**: Daily observations (temp, pressure, wind, precipitation)
- **Download**: Available via FTP (public domain)

**Alternative**: **Weather Underground** (Kaggle)
- Source: https://www.kaggle.com/datasets/budincsevity/szeged-weather
- Size: 17K+ records
- Pre-processed time series

### **Architecture**

```
┌──────────────────────────────────────────────────────────────────┐
│                  ClimatePredictionRegistry.sol                    │
│  - Climate model rounds                                          │
│  - Prediction records (date → forecast)                         │
│  - Station participation                                         │
│  - Accuracy metrics                                              │
└──────────────────────────────────────────────────────────────────┘
                           ▲
                           │
┌──────────────────────────────────────────────────────────────────┐
│              TEE Climate Model Aggregator                         │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │ Workflow:                                                  │ │
│  │ 1. Poll station updates (time series models)              │ │
│  │ 2. Aggregate using federated averaging                   │ │
│  │ 3. Train global climate model                            │ │
│  │ 4. Post: modelHash, round, accuracy                      │ │
│  │ 5. Generate forecasts                                      │ │
│  │ 6. Post predictions with attestation                     │ │
│  └────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
                           ▲
                           │ Encrypted Time Series
                           │
┌──────────────────────────────────────────────────────────────────┐
│                 SoraChain Weather Stations                        │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐             │
│  │   Region 1  │  │   Region 2  │  │   Region 3  │             │
│  │  (Tropical)  │  │  (Temperate)│  │  (Arctic)   │             │
│  │             │  │             │  │             │             │
│  │ • NOAA      │  │ • NOAA      │  │ • NOAA      │             │
│  │   GSOD      │  │   GSOD      │  │   GSOD      │             │
│  │   data      │  │   data      │  │   data      │             │
│  │             │  │             │  │             │             │
│  │ • Train     │  │ • Train     │  │ • Train     │             │
│  │   LSTM      │  │   LSTM      │  │   LSTM      │             │
│  │   models    │  │   models    │  │   models    │             │
│  │             │  │             │  │             │             │
│  │ • Upload    │  │ • Upload    │  │ • Upload    │             │
│  │   encrypted │  │   encrypted │  │   encrypted │             │
│  └─────────────┘  └─────────────┘  └─────────────┘             │
└──────────────────────────────────────────────────────────────────┘
```

### **Technical Specifications**

#### **Model Architecture**
- **Algorithm**: Federated LSTM or Transformer
- **Input**: Time series (temperature, pressure, humidity)
- **Task**: Multi-step ahead forecasting (next 7-30 days)
- **Aggregation**: Weighted average by region size

#### **Federated Setup**
- **Clients**: 50-100 weather stations globally
- **Aggregation**: Federated averaging with geographical weighting
- **Round Duration**: 30-day windows
- **Output**: Future weather predictions

### **Deployment**

#### **Dataset Preparation**
```bash
# Download NOAA GSOD data
wget -r ftp://ftp.ncep.noaa.gov/pub/data/noaa/

# Process by region
python climate_data_processor.py \
  --noaa_path ./noaa/gsod \
  --split regions \
  --regions tropical temperate arctic
```

### **Expected Results**
- **Training**: Converges in 40-50 rounds
- **Forecast Accuracy**: MAE < 2°C for temperature
- **Global Model**: Regional patterns preserved
- **Attestation**: All forecasts verifiable

---

## 🛠️ **Common Deployment Pattern**

All three examples follow the same deployment workflow:

### **1. Environment Setup**
```bash
# Install Devkit CLI
curl -fsSL https://raw.githubusercontent.com/Layr-Labs/devkit-cli/tee-mvp/install-devkit.sh | bash

# Create TEE AVS project
devkit avs create --arch tee --lang ts your-example-name
cd your-example-name

# Configure context
nano config/contexts/testnet.yaml
# Add your deployer private key
```

### **2. Download and Process Dataset**
```bash
# Download dataset (specific to each example)
./scripts/download_dataset.sh

# Preprocess for federated learning
python data_preprocessing.py --split federated --num_clients 10

# Verify data splits
ls local_data/*/train/* | head
```

### **3. Deploy TEE Instance**
```bash
# Deploy TEE (generates keys inside secure environment)
devkit avs deploy contracts l1 --context=testnet

# Get TEE address
make instance/keys

# Fund TEE address (0.1 Sepolia ETH)
cast send --private-key <YOUR_KEY> <TEE_ADDRESS> --value 0.1ether --rpc-url <RPC>
```

### **4. Deploy Smart Contract**
```bash
cd contracts

# Deploy registry contract
forge script script/Deploy<Example>Registry.s.sol \
  --rpc-url <SEPOLIA_RPC> \
  --private-key <DEPLOYER_KEY> \
  --broadcast

# Copy contract address from outputs/testnet/
```

### **5. Configure Environment**
```bash
# .env.private (encrypted for TEE)
echo "
SORACHAIN_STORAGE_URL=https://storage.example.com
DATASET_KEY=your_api_key
MIN_CLIENTS=10
AGGREGATION_METHOD=fedavg
" >> .env.private

# .env.public (visible to all)
echo "
<EXAMPLE>_REGISTRY_ADDRESS=0x...
RPC_URL=https://eth-sepolia.g.alchemy.com/v2/${ALCHEMY_API_KEY}
" >> .env.public
```

### **6. Build and Deploy Application**
```bash
# Build Docker image
docker build -t yourusername/<example>-aggregator app/ --platform linux/amd64

# Push to registry
docker push yourusername/<example>-aggregator:latest

# Get image digest
docker inspect yourusername/<example>-aggregator:latest --format='{{.Id}}'

# Update docker-compose.yml with digest
nano docker-compose.yml

# Build AVS package
devkit avs build --context=testnet

# Deploy to TEE
devkit avs release publish \
  --context=testnet \
  --registry=docker.io/yourusername/<example>-aggregator
```

### **7. Monitor and Verify**
```bash
# View logs
make instance/logs

# Check attestation
make instance/attestation

# View onchain records
cast call <REGISTRY_ADDRESS> "getModel(uint256)" 1 --rpc-url <RPC>
```

---

## 📊 **Comparison Matrix**

| Feature | Medical Diagnosis | Credit Scoring | Climate Prediction |
|---------|------------------|----------------|-------------------|
| **Dataset Size** | 377K images | 307K records | 2000+ stations |
| **Model** | ResNet50 | XGBoost | LSTM |
| **Training Time** | 3-6 hours | 2-4 hours | 6-12 hours |
| **Convergence** | 20-30 rounds | 15-20 rounds | 40-50 rounds |
| **Inference Latency** | <100ms | <50ms | <200ms |
| **Privacy Level** | High | Critical | Medium |
| **Use Case** | Healthcare AI | Financial | Research |

---

## 🎯 **Key Benefits of This Architecture**

### **For Developers**
- ✅ **Immediate Deployment**: Use public datasets - no data collection needed
- ✅ **Full Control**: Open source stack, no vendor lock-in
- ✅ **Production Ready**: Battle-tested federated learning patterns
- ✅ **Documentation**: Complete guides and examples

### **For Business**
- ✅ **Compliance**: GDPR, HIPAA-compliant architecture
- ✅ **Auditability**: Every decision traceable onchain
- ✅ **Trust**: Cryptographic guarantees of fairness
- ✅ **Scalability**: Support 10 to 10,000+ participants

### **For Research**
- ✅ **Reproducibility**: All experiments recorded onchain
- ✅ **Privacy**: Differential privacy and secure aggregation
- ✅ **Global Access**: Collaborative research across borders
- ✅ **Open Science**: Verifiable findings

---

## 🚀 **Getting Started**

1. **Choose Example**: Pick Medical, Credit Scoring, or Climate
2. **Download Dataset**: Run provided download scripts
3. **Deploy TEE**: Follow EigenCompute deployment guide
4. **Run Training**: Start federated learning cycle
5. **Monitor**: Check logs, attestation, and onchain records

---

## 📚 **Next Steps**

- Deploy one example end-to-end
- Modify for your own dataset
- Build custom smart contracts
- Scale to production

---

## 📝 **License**

MIT - Feel free to use in production

---

**Built with SoraChain AI + EigenCompute TEE**  
*Verifiable AI at Scale*
