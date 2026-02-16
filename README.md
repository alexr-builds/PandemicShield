# PandemicShield

A decentralized protocol for creating, managing, and trading synthetic assets representing healthcare infrastructure investments and pandemic preparedness resources on the Stacks blockchain.

## Overview

PandemicShield enables the tokenization of healthcare infrastructure and pandemic preparedness resources through synthetic assets. The protocol allows users to create, mint, burn, and transfer synthetic representations of hospitals, vaccines, medical equipment, and research facilities, providing a transparent and decentralized marketplace for pandemic resilience investments.

## Features

- **Synthetic Asset Creation**: Create tokenized representations of healthcare infrastructure
- **Multiple Asset Types**: Support for hospitals, vaccines, equipment, and research facilities
- **Minting and Burning**: Mint new synthetic assets or burn existing ones for redemption
- **Asset Transfer**: Transfer synthetic assets between users
- **Dynamic Pricing**: Asset creators can update prices based on market conditions
- **Risk Assessment**: Each asset includes a risk score (1-100) for transparency
- **Protocol Fees**: Configurable fee structure (default 2.5%) for protocol sustainability
- **Total Value Locked Tracking**: Real-time monitoring of protocol TVL
- **Asset Metadata**: Rich metadata including descriptions, locations, and risk scores

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token Standard**: Fungible Token (SIP-010 compatible)
- **Contract Name**: PandemicShield
- **Token**: pandemic-shield-token

### Asset Types

The protocol supports four distinct asset categories:

1. **ASSET-TYPE-HOSPITAL** (ID: 1) - Healthcare facilities and hospital infrastructure
2. **ASSET-TYPE-VACCINE** (ID: 2) - Vaccine development and distribution systems
3. **ASSET-TYPE-EQUIPMENT** (ID: 3) - Medical equipment and supplies
4. **ASSET-TYPE-RESEARCH** (ID: 4) - Research facilities and development programs

### Fee Structure

- Default protocol fee: 2.5% (250 basis points)
- Maximum allowable fee: 10% (1000 basis points)
- Fees are deducted during minting operations

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (v14 or higher)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd PandemicShield
```

2. Navigate to the contract directory:
```bash
cd PandemicShield_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Creating a Synthetic Asset

```clarity
(contract-call? .PandemicShield create-synthetic-asset
    "Metro General Hospital"
    u1  ;; ASSET-TYPE-HOSPITAL
    u1000000  ;; initial price in microSTX
    u"A 500-bed hospital facility in downtown area"
    "New York, NY"
    u35  ;; risk score out of 100
)
```

### Minting Synthetic Assets

```clarity
(contract-call? .PandemicShield mint-synthetic-asset
    u0  ;; asset-id
    u100  ;; amount to mint
)
```

### Burning Synthetic Assets

```clarity
(contract-call? .PandemicShield burn-synthetic-asset
    u0  ;; asset-id
    u50  ;; amount to burn
)
```

### Transferring Assets

```clarity
(contract-call? .PandemicShield transfer-asset
    u0  ;; asset-id
    u25  ;; amount
    'ST1RECIPIENT_ADDRESS  ;; recipient principal
)
```

### Updating Asset Price

```clarity
(contract-call? .PandemicShield update-asset-price
    u0  ;; asset-id
    u1200000  ;; new price
)
```

### Querying Asset Information

```clarity
;; Get asset details
(contract-call? .PandemicShield get-asset-info u0)

;; Get asset metadata
(contract-call? .PandemicShield get-asset-metadata u0)

;; Get user balance
(contract-call? .PandemicShield get-user-balance tx-sender u0)

;; Get total value locked
(contract-call? .PandemicShield get-total-value-locked)
```

## Contract Functions Documentation

### Public Functions

#### create-synthetic-asset
Creates a new synthetic asset representing healthcare infrastructure.

**Parameters:**
- `name` (string-ascii 50): Asset name
- `asset-type` (uint): Type of asset (1-4)
- `initial-price` (uint): Initial price per unit
- `description` (string-utf8 256): Asset description
- `location` (string-ascii 100): Geographic location
- `risk-score` (uint): Risk assessment (1-100, lower is safer)

**Returns:** `(response uint uint)` - Asset ID on success

**Errors:**
- `err-invalid-price`: Price must be greater than zero
- `err-invalid-amount`: Invalid asset type or risk score

#### mint-synthetic-asset
Mints new synthetic asset tokens for a user.

**Parameters:**
- `asset-id` (uint): ID of the asset to mint
- `amount` (uint): Quantity to mint

**Returns:** `(response uint uint)` - Net amount minted after fees

**Errors:**
- `err-asset-not-found`: Asset does not exist
- `err-asset-inactive`: Asset is not active
- `err-invalid-amount`: Amount must be greater than zero

#### burn-synthetic-asset
Burns synthetic asset tokens and returns redemption value.

**Parameters:**
- `asset-id` (uint): ID of the asset to burn
- `amount` (uint): Quantity to burn

**Returns:** `(response uint uint)` - Redemption value

**Errors:**
- `err-asset-not-found`: Asset does not exist
- `err-insufficient-balance`: Insufficient balance to burn
- `err-invalid-amount`: Amount must be greater than zero

#### transfer-asset
Transfers synthetic assets between users.

**Parameters:**
- `asset-id` (uint): ID of the asset to transfer
- `amount` (uint): Quantity to transfer
- `recipient` (principal): Recipient address

**Returns:** `(response bool uint)`

**Errors:**
- `err-insufficient-balance`: Insufficient balance for transfer
- `err-invalid-amount`: Amount must be greater than zero

#### update-asset-price
Updates the price of a synthetic asset (creator only).

**Parameters:**
- `asset-id` (uint): ID of the asset
- `new-price` (uint): New price per unit

**Returns:** `(response bool uint)`

**Errors:**
- `err-asset-not-found`: Asset does not exist
- `err-not-authorized`: Only asset creator can update price
- `err-invalid-price`: Price must be greater than zero

#### toggle-asset-status
Activates or deactivates a synthetic asset (creator only).

**Parameters:**
- `asset-id` (uint): ID of the asset

**Returns:** `(response bool uint)`

**Errors:**
- `err-asset-not-found`: Asset does not exist
- `err-not-authorized`: Only asset creator can toggle status

#### set-protocol-fee
Updates the protocol fee percentage (contract owner only).

**Parameters:**
- `new-fee-percentage` (uint): New fee in basis points (max 1000)

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only`: Only contract owner can set fees
- `err-invalid-amount`: Fee cannot exceed 10% (1000 basis points)

### Read-Only Functions

#### get-asset-info
Returns complete information about a synthetic asset.

**Parameters:**
- `asset-id` (uint): ID of the asset

**Returns:** Optional tuple containing asset details

#### get-asset-metadata
Returns metadata for a synthetic asset.

**Parameters:**
- `asset-id` (uint): ID of the asset

**Returns:** Optional tuple containing description, location, and risk score

#### get-user-balance
Returns a user's balance for a specific asset.

**Parameters:**
- `user` (principal): User address
- `asset-id` (uint): ID of the asset

**Returns:** Tuple containing balance

#### get-user-total-invested
Returns the total amount a user has invested across all assets.

**Parameters:**
- `user` (principal): User address

**Returns:** `uint` - Total invested amount

#### get-protocol-fee-percentage
Returns the current protocol fee percentage.

**Returns:** `uint` - Fee in basis points

#### get-total-value-locked
Returns the total value locked in the protocol.

**Returns:** `uint` - Total value locked

#### get-current-asset-id
Returns the next available asset ID.

**Returns:** `uint` - Current asset ID nonce

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `PandemicShield_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `PandemicShield_contract/settings/Mainnet.toml`

2. Ensure thorough testing on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment

After deployment, verify:
- Contract is accessible at the deployed address
- Read-only functions return expected values
- Protocol fee is set correctly
- Contract owner is configured properly

## Security Notes

### Access Control

- **Contract Owner**: Can modify protocol fee (max 10%)
- **Asset Creators**: Can update asset prices and toggle asset status
- **All Users**: Can create assets, mint, burn, and transfer

### Important Considerations

1. **Price Updates**: Only asset creators can update prices. Users should verify asset authenticity before investing.

2. **Fee Structure**: Protocol fee is deducted during minting. The maximum fee is capped at 10% to prevent excessive charges.

3. **Risk Scores**: Each asset includes a risk score (1-100, lower is safer). Users should evaluate risk scores before investing.

4. **Asset Status**: Inactive assets cannot be minted. Asset creators can toggle status to pause minting.

5. **Immutable Data**: Once created, asset type and creator cannot be changed.

6. **No External Oracles**: Prices are set manually by asset creators. Consider implementing price feeds for production use.

### Audit Recommendations

Before mainnet deployment, consider:
- Formal security audit by qualified auditors
- Comprehensive testing of all functions and edge cases
- Implementation of time locks for critical operations
- Addition of circuit breakers for emergency scenarios
- Integration of oracle services for price validation

### Error Codes

- `u100`: Owner-only operation
- `u101`: Not authorized
- `u102`: Invalid amount
- `u103`: Insufficient balance
- `u104`: Asset not found
- `u105`: Asset already exists
- `u106`: Invalid price
- `u107`: Asset inactive

## Development

### Project Structure

```
PandemicShield/
├── PandemicShield_contract/
│   ├── contracts/
│   │   └── PandemicShield.clar
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── Clarinet.toml
│   └── package.json
└── README.md
```

### Testing

Create comprehensive tests for:
- Asset creation with various parameters
- Minting and burning operations
- Fee calculations
- Transfer functionality
- Access control enforcement
- Edge cases and error conditions

Example test structure:
```bash
clarinet test
```

### Local Development

Run a local devnet:
```bash
clarinet integrate
```

## Contributing

Contributions are welcome. Please:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

This project is provided as-is for educational and development purposes. Review all code thoroughly before deploying to mainnet.

## Support

For questions, issues, or contributions, please open an issue in the repository.

---

**Disclaimer**: This smart contract handles financial assets. Users should conduct thorough due diligence and risk assessment before interacting with the protocol. The developers are not responsible for any losses incurred through the use of this protocol.
