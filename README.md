# AdaptaCoin Token Contract

A comprehensive Clarity smart contract for the AdaptaCoin (ADP) fungible token with enhanced security features and input validation.

## Overview

AdaptaCoin is a secure, owner-controlled fungible token built on the Stacks blockchain using Clarity. The contract implements strict access controls, comprehensive input validation, and robust error handling to ensure safe token operations.

## Token Details

- **Name**: AdaptaCoinToken
- **Symbol**: ADP  
- **Decimals**: 8
- **Maximum Supply**: 1,000,000 tokens
- **Initial Supply**: 10,000 tokens (minted to contract owner)

## Key Features

### 🔒 **Security Features**
- Owner-only minting capabilities
- Input validation for all parameters
- Safe transfer mechanisms with recipient validation
- Protection against contract self-transfers
- Supply cap enforcement

### 📊 **Token Operations**
- **Minting**: Create new tokens (owner only)
- **Burning**: Destroy tokens from caller's balance
- **Transfer**: Secure token transfers with safety checks
- **Balance Inquiry**: Check token balances

### 🛠 **Administrative Functions**
- Update token metadata (name and symbol)
- Supply management and tracking
- Owner verification

## Public Functions

### Core Token Functions

#### `mint-tokens(amount, recipient)`
Creates new tokens and assigns them to the specified recipient.
- **Access**: Owner only
- **Validation**: Checks supply limits, recipient validity, and amount > 0
- **Returns**: `(ok true)` on success, error code on failure

#### `burn-tokens(amount)`
Destroys tokens from the caller's balance.
- **Access**: Any token holder
- **Validation**: Ensures sufficient balance
- **Returns**: `(ok true)` on success, error code on failure

#### `safe-transfer(amount, sender, recipient)`
Transfers tokens between addresses with enhanced safety checks.
- **Access**: Any user (subject to balance requirements)
- **Validation**: Recipient validity, sufficient balance, prevents contract transfers
- **Returns**: `(ok true)` on success, error code on failure

### Administrative Functions

#### `update-metadata(new-name, new-symbol)`
Updates the token's name and symbol.
- **Access**: Owner only
- **Validation**: Name/symbol length and format checks
- **Returns**: `(ok true)` on success, error code on failure

## Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-token-name()` | Returns the token name |
| `get-token-symbol()` | Returns the token symbol |
| `get-token-decimals()` | Returns the decimal places |
| `get-total-supply()` | Returns current circulating supply |
| `get-max-supply()` | Returns maximum possible supply |
| `is-owner(address)` | Checks if address is contract owner |

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u1 | `ERR-ACCESS-DENIED` | Unauthorized access attempt |
| u2 | `ERR-INSUFFICIENT-FUNDS` | Insufficient token balance |
| u3 | `ERR-INVALID-AMOUNT` | Invalid amount (zero or negative) |
| u4 | `ERR-MAXIMUM-REACHED` | Would exceed maximum supply |
| u5 | `ERR-INVALID-RECIPIENT` | Invalid recipient address |
| u6 | `ERR-INVALID-METADATA` | Invalid metadata format |

## Usage Examples

### Minting Tokens (Owner Only)
```clarity
(contract-call? .adaptacoin-contract mint-tokens u1000 'SP1EXAMPLE...)
```

### Burning Tokens
```clarity
(contract-call? .adaptacoin-contract burn-tokens u500)
```

### Safe Transfer
```clarity
(contract-call? .adaptacoin-contract safe-transfer u250 tx-sender 'SP2RECIPIENT...)
```

### Check Balance
```clarity
(ft-get-balance .adaptacoin-contract.adapta-coin 'SPADDRESS...)
```

## Security Considerations

1. **Owner Privileges**: Only the contract owner can mint new tokens and update metadata
2. **Supply Control**: Hard cap prevents infinite token creation
3. **Input Validation**: All inputs are validated before execution
4. **Transfer Safety**: Prevents transfers to invalid addresses and the contract itself
5. **Balance Checks**: Ensures sufficient funds before transfers and burns

## Deployment Notes

- The contract automatically initializes with 8 decimal places
- Initial supply of 10,000 tokens is minted to the contract owner
- Maximum supply is set to 1,000,000 tokens
- All administrative functions are restricted to the deploying address
