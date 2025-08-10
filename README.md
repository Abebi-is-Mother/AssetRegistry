# AssetRegistry NFT Contract

## Overview

AssetRegistry is a **SIP-009 compatible NFT smart contract** designed for tracking heavy construction equipment on the Stacks blockchain. Each piece of equipment is represented as a unique, non-fungible token (NFT) with associated metadata stored on-chain.

This contract provides a decentralized, immutable registry for managing ownership and tracking of valuable construction assets, ensuring transparent and secure asset management for construction companies, equipment rental services, and fleet managers.

## Features

- **SIP-009 Compliance**: Fully compatible with the Stacks NFT standard
- **Unique Asset Tracking**: Each equipment piece is represented by a unique token ID
- **Metadata Support**: Store equipment information via URI references (up to 256 UTF-8 characters)
- **Owner-Controlled Minting**: Only the contract owner can mint new asset tokens
- **Token Burning**: Asset owners can permanently remove tokens from circulation
- **On-chain Ownership Verification**: Transparent and verifiable ownership records

## Contract Architecture

### Constants and Error Codes

| Error Code | Description |
|------------|-------------|
| `ERR-NOT-AUTHORIZED` (u101) | Operation requires authorization from owner or sender |
| `ERR-TOKEN-NOT-FOUND` (u102) | Specified token ID does not exist |
| `ERR-INVALID-RECIPIENT` (u103) | Invalid recipient address provided |
| `ERR-INVALID-METADATA` (u104) | Invalid or empty metadata URI |

### Data Structures

- **`last-token-id`**: Tracks the most recently minted token ID
- **`asset-registry-nft`**: The non-fungible token definition
- **`token-uris`**: Mapping of token IDs to metadata URIs

## Core Functions

### Read-Only Functions

#### `get-last-token-id`
Returns the ID of the last minted token.
```clarity
(get-last-token-id) => (ok uint)
```

#### `get-token-uri`
Retrieves the metadata URI for a specific token.
```clarity
(get-token-uri (token-id uint)) => (ok (optional (string-utf8 256)))
```
- **Parameters**: 
  - `token-id`: The unique identifier of the token
- **Returns**: Optional URI string or none if token doesn't exist

#### `get-owner`
Returns the current owner of a specific token.
```clarity
(get-owner (token-id uint)) => (ok (optional principal))
```
- **Parameters**: 
  - `token-id`: The unique identifier of the token
- **Returns**: Optional principal address or none if token doesn't exist

#### `get-total-supply`
Returns the total number of tokens minted (including burned tokens).
```clarity
(get-total-supply) => (ok uint)
```

#### `token-exists`
Checks if a token with the given ID exists.
```clarity
(token-exists (token-id uint)) => bool
```
- **Parameters**: 
  - `token-id`: The unique identifier to check
- **Returns**: Boolean indicating token existence

#### `get-contract-owner`
Returns the principal address of the contract owner.
```clarity
(get-contract-owner) => (ok principal)
```

### Public Functions

#### `transfer`
Transfers ownership of a token from sender to recipient.
```clarity
(transfer (token-id uint) (sender principal) (recipient principal)) => (response bool uint)
```
- **Parameters**:
  - `token-id`: The unique identifier of the token to transfer
  - `sender`: Current owner's principal address
  - `recipient`: New owner's principal address
- **Requirements**:
  - Transaction sender must be the token owner
  - Sender and recipient must be different addresses
  - Token must exist
- **Returns**: `(ok true)` on success or error code on failure

#### `mint`
Creates a new asset NFT (contract owner only).
```clarity
(mint (recipient principal) (metadata-uri (string-utf8 256))) => (response uint uint)
```
- **Parameters**:
  - `recipient`: Principal address to receive the new token
  - `metadata-uri`: URI pointing to asset metadata (e.g., IPFS hash)
- **Requirements**:
  - Only contract owner can mint
  - Recipient cannot be the transaction sender
  - Metadata URI must not be empty
- **Returns**: New token ID on success or error code on failure

#### `burn`
Permanently destroys a token (owner only).
```clarity
(burn (token-id uint)) => (response bool uint)
```
- **Parameters**:
  - `token-id`: The unique identifier of the token to burn
- **Requirements**:
  - Transaction sender must be the token owner
  - Token must exist
- **Returns**: `(ok true)` on success or error code on failure

## Usage Examples

### Minting a New Asset Token
```clarity
;; Contract owner mints a new excavator NFT
(contract-call? .asset-registry mint 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
    u"ipfs://QmXoypizjW3WknFiJnKLwHCnL72vedxjQkDDP1mXWo6uco")
;; Returns: (ok u1)
```

### Transferring Asset Ownership
```clarity
;; Transfer token #1 from current owner to new owner
(contract-call? .asset-registry transfer 
    u1 
    tx-sender 
    'SP3FGQ8Z7JY9BWYZ5WM53E0M9NK7WHJF0691NZ159)
;; Returns: (ok true)
```

### Querying Asset Information
```clarity
;; Get owner of token #1
(contract-call? .asset-registry get-owner u1)
;; Returns: (ok (some SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7))

;; Get metadata URI for token #1
(contract-call? .asset-registry get-token-uri u1)
;; Returns: (ok (some u"ipfs://QmXoypizjW3WknFiJnKLwHCnL72vedxjQkDDP1mXWo6uco"))
```

### Burning an Asset Token
```clarity
;; Owner burns their token #1
(contract-call? .asset-registry burn u1)
;; Returns: (ok true)
```

## Metadata Structure

While the contract stores metadata URIs on-chain, the actual metadata should follow a structured format. Recommended metadata schema for construction equipment:

```json
{
  "name": "CAT 336 Excavator",
  "description": "2023 Caterpillar 336 Hydraulic Excavator",
  "image": "ipfs://...",
  "attributes": [
    {
      "trait_type": "Manufacturer",
      "value": "Caterpillar"
    },
    {
      "trait_type": "Model",
      "value": "336"
    },
    {
      "trait_type": "Year",
      "value": "2023"
    },
    {
      "trait_type": "Serial Number",
      "value": "CAT0336HJTXL12345"
    },
    {
      "trait_type": "Hours",
      "value": "1250"
    },
    {
      "trait_type": "Location",
      "value": "Houston, TX"
    }
  ]
}
```

## Security Considerations

1. **Access Control**: Only the contract owner (deployer) can mint new tokens
2. **Ownership Verification**: All transfers require sender authorization
3. **Immutable Records**: Once minted, token ownership history is permanently recorded on-chain
4. **Burn Protection**: Only token owners can burn their own tokens
5. **Recipient Validation**: Prevents accidental self-transfers and invalid recipients

## Deployment

### Prerequisites
- Stacks CLI or Clarinet installed
- Stacks wallet with STX for deployment fees

### Deployment Steps

1. **Test the contract locally**:
```bash
clarinet test
```

2. **Deploy to testnet**:
```bash
clarinet deploy --testnet
```

3. **Deploy to mainnet**:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Configuration
After deployment, the contract owner should:
1. Document the contract address for users
2. Set up metadata storage (IPFS, Arweave, etc.)
3. Establish minting procedures and access controls
4. Create a frontend interface for easier interaction

## Integration Guide

### For Frontend Applications
```javascript
// Example using Stacks.js
import { callReadOnlyFunction, makeContractCall } from '@stacks/transactions';

// Get token owner
const getOwner = async (tokenId) => {
  const functionArgs = [uintCV(tokenId)];
  const result = await callReadOnlyFunction({
    contractAddress: 'CONTRACT_ADDRESS',
    contractName: 'asset-registry',
    functionName: 'get-owner',
    functionArgs,
    network: 'mainnet'
  });
  return result;
};
```

### For Smart Contract Integration
```clarity
;; Example: Another contract checking asset ownership
(define-read-only (verify-asset-owner (token-id uint) (expected-owner principal))
  (let ((owner-response (contract-call? .asset-registry get-owner token-id)))
    (match owner-response
      success-value (is-eq (some expected-owner) success-value)
      error-value false
    )
  )
)
```

## Gas Costs Estimation

| Operation | Estimated Cost (STX) |
|-----------|---------------------|
| Mint | ~0.005 - 0.01 |
| Transfer | ~0.003 - 0.006 |
| Burn | ~0.003 - 0.005 |
| Read Operations | Free |

*Note: Actual costs may vary based on network conditions*

## Limitations

- Maximum metadata URI length: 256 UTF-8 characters
- No batch operations (single token operations only)
- Contract owner cannot be changed after deployment
- No royalty mechanism implemented (can be added via extension)

## Future Enhancements

Potential improvements for future versions:
- [ ] Batch minting capabilities
- [ ] Transferable contract ownership
- [ ] Royalty support (SIP-013)
- [ ] Equipment maintenance history tracking
- [ ] Multi-signature authorization for high-value assets
- [ ] Integration with IoT devices for real-time tracking

## Support and Contributing

For questions, issues, or contributions:
- Open an issue in the repository
- Submit pull requests for improvements
- Contact the development team

## License

[Specify your license here - e.g., MIT, Apache 2.0, etc.]

## Disclaimer

This smart contract is provided as-is. Users should conduct their own security audits and testing before using in production environments. The authors assume no liability for any losses incurred through the use of this contract.