Immutable soil fertility tracking with blockchain technology

## 📋 Overview

The Decentralized Soil Health Ledger is a Clarity smart contract that creates an immutable, transparent system for tracking soil health data. Farmers can register their plots, record soil measurements, and earn tokens for maintaining healthy, organic practices.

## ✨ Key Features

- 🗺️ **Plot Registration**: Register agricultural plots with geographic coordinates
- 📊 **Soil Data Recording**: Store comprehensive soil health metrics on-chain
- 🏆 **Token Incentives**: Earn SHT tokens for data submission and organic practices
- 🌿 **Organic Certification**: Verify and track organic farming certifications
- 👨‍🌾 **Farmer Profiles**: Track reputation scores and farming statistics
- 🔄 **Plot Ownership Transfer**: Secure transfer of plot ownership between farmers
- 💸 **Token Transfers**: Transfer SHT tokens between accounts

## 🚀 Quick Start

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing

### Installation
```bash
git clone <repository-url>
cd Decentralized-Soil-Health-Ledger
clarinet check
```

### Deploy Contract
```bash
clarinet deploy
```

## 🛠️ Usage

### Register a Plot
```clarity
(contract-call? .soil-health-ledger register-plot 
  latitude longitude size-in-hectares)
```

### Record Soil Data
```clarity
(contract-call? .soil-health-ledger record-soil-data
  plot-id ph-level nitrogen-ppm phosphorus-ppm 
  potassium-ppm organic-matter-% moisture-% data-hash)
```

### Get Plot Information
```clarity
(contract-call? .soil-health-ledger get-plot-info plot-id)
```

### Check Token Balance
```clarity
### Transfer Tokens
```clarity
(contract-call? .soil-health-ledger transfer-tokens amount recipient)
```
(contract-call? .soil-health-ledger get-token-balance farmer-address)
```

## 📈 Token Economics

- 🎯 **Base Reward**: 10 SHT per soil reading
- 🌿 **Organic Bonus**: +50 SHT for certified organic plots
- 🆕 **Registration Reward**: 100 SHT for new plot registration
- 🏅 **Certification Reward**: 200 SHT for organic certification

## 📊 Soil Health Metrics

The contract tracks these key soil parameters:
- 🧪 **pH Level** (0-14 scale, stored as 0-140)
- 🟢 **Nitrogen** (parts per million)
- 🔵 **Phosphorus** (parts per million)
- 🟡 **Potassium** (parts per million)
- 🍃 **Organic Matter** (percentage)
- 💧 **Moisture Content** (percentage)

## 🔍 Data Verification

- 📱 All readings include cryptographic hash for data integrity
- ⏰ Timestamp recorded at block height
- 🔐 Sensor address verification
- 🏛️ Immutable storage on Stacks blockchain

## 🌍 Environmental Impact

This system promotes:
- 🌱 Sustainable farming practices through token incentives
- 📈 Data-driven soil management decisions
- 🤝 Transparent soil health reporting
- 🔄 Knowledge sharing between farmers

## 🛡️ Security Features

- ✅ Plot ownership verification
- 🚫 Data validation and bounds checking
- 🔒 Authorization controls for certifications
- 💯 Reputation scoring system

## 📖 API Reference

- `transfer-tokens` - Transfer SHT tokens to another account
### Public Functions
- `register-plot` - Register new agricultural plot
- `record-soil-data` - Submit soil health readings
- `certify-organic-plot` - Add organic certification
- `transfer-plot-ownership` - Transfer plot to new owner
- `update-reward-rates` - Adjust token rewards (owner only)

### Read-Only Functions
- `get-plot-info` - Retrieve plot details
- `get-soil-reading` - Get specific soil reading
- `get-farmer-profile` - View farmer statistics
- `get-organic-certification` - Check organic status
- `calculate-soil-health-score` - Compute health score
- `is-certification-valid` - Verify certification status

## 🧪 Testing

```bash
clarinet test
```

## 📝 License

MIT License

## 🤝 Contributing

1. Fork the repository
2. Create feature branch
3. Submit pull request
## 🆕 New Features

### Token Transfer

The contract now supports transferring SHT tokens between principals, enhancing token liquidity and user engagement.

- **Function**: `transfer-tokens`
- **Parameters**: amount (uint), to (principal)
- **Usage**: Allows users to send tokens earned from soil health activities to other users.

```clarity
(contract-call? .soil-health-ledger transfer-tokens amount recipient)
```

---
*Building sustainable agriculture through blockchain technology* 🌾
