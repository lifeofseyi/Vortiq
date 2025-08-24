# Vortiq - Decentralized Starship Trading Platform

## Overview

**Vortiq** is a sophisticated blockchain-based starship manufacturing and trading platform built on the Stacks network. It enables manufacturers to create, trade, and manage starships in a decentralized space station environment with transparent pricing, ownership tracking, and automated fee collection.

## 🚀 Features

### Core Functionality
- **Starship Manufacturing**: Create custom starships with unique specifications
- **Ownership Management**: Secure transfer of starship ownership between principals
- **Trading Hub**: Dock ships for sale with customizable pricing
- **Fleet Tracking**: Monitor manufacturer statistics and ship inventories
- **Automated Fees**: Built-in docking fee system with configurable rates

### Security Features
- **Access Controls**: Commander-only operations for ship management
- **Ownership Verification**: Robust checks to prevent unauthorized transfers
- **Space-Worthy Validation**: Safety checks for ship transferability
- **Error Handling**: Comprehensive error codes for debugging and user feedback

## 📋 Contract Structure

### Data Maps

#### `starships`
Stores core ship information:
- `ship-id`: Unique identifier
- `manufacturer`: Ship owner's principal
- `specifications`: ASCII description (max 256 chars)
- `built-at`: Block height when manufactured
- `space-worthy`: Boolean indicating transfer eligibility

#### `docking-bay`
Manages ships listed for trade:
- `ship-id`: Unique identifier
- `listing-price`: Sale price in microSTX
- `commander`: Current owner's principal
- `docked-status`: Boolean for active listings

#### `manufacturer-fleet`
Tracks fleet statistics:
- `manufacturer`: Principal address
- `total-ships`: Number of ships manufactured

### Configuration Variables
- `station-chief`: Admin principal with fee management rights
- `next-ship-id`: Auto-incrementing ship identifier
- `docking-fee`: Trading fee percentage (basis points, default: 30 = 3.0%)

## 🛠️ Functions

### Read-Only Functions

#### `scan-ship`
```clarity
(scan-ship ship-id)
```
Returns complete ship information or `none` if not found.

#### `check-docking`
```clarity
(check-docking ship-id)
```
Retrieves docking bay status for a specific ship.

#### `fleet-status`
```clarity
(fleet-status manufacturer)
```
Returns fleet statistics for a manufacturer.

#### `identify-manufacturer`
```clarity
(identify-manufacturer ship-id)
```
Returns the current owner of a ship or error if ship doesn't exist.

### Public Functions

#### `manufacture-ship`
```clarity
(manufacture-ship specifications space-worthy)
```
Creates a new starship with given specifications.
- **Parameters**: 
  - `specifications`: ASCII string (max 256 chars)
  - `space-worthy`: Boolean indicating if ship can be transferred
- **Returns**: Ship ID on success

#### `transfer-ship`
```clarity
(transfer-ship ship-id new-owner)
```
Transfers ownership of a space-worthy ship to another principal.
- **Requirements**: Must be current owner, ship must be space-worthy

#### `dock-for-trade`
```clarity
(dock-for-trade ship-id credits)
```
Lists a ship for sale in the trading hub.
- **Parameters**:
  - `ship-id`: Ship to list
  - `credits`: Sale price in microSTX
- **Requirements**: Must own ship, price must be > 0

#### `undock-ship`
```clarity
(undock-ship ship-id)
```
Removes a ship from the trading hub.
- **Requirements**: Must be the ship's commander

#### `acquire-ship`
```clarity
(acquire-ship ship-id)
```
Purchases a docked ship, automatically handling:
- Payment transfer to seller
- Docking fee payment to station chief
- Ownership transfer
- Removal from trading hub

### Admin Functions

#### `update-docking-fee`
```clarity
(update-docking-fee new-fee)
```
Updates the trading fee percentage (station chief only).
- **Parameters**: `new-fee` in basis points (max 1000 = 100%)

#### `appoint-station-chief`
```clarity
(appoint-station-chief new-chief)
```
Transfers admin rights to a new principal (station chief only).

## 🔧 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u300 | `ERR-NOT-COMMANDER` | Unauthorized operation |
| u301 | `ERR-SHIP-NOT-FOUND` | Ship ID doesn't exist |
| u302 | `ERR-INSUFFICIENT-CREDITS` | Not enough STX for operation |
| u303 | `ERR-INVALID-CREDITS` | Invalid credit amount |
| u304 | `ERR-ALREADY-DOCKED` | Ship already in trading hub |
| u305 | `ERR-NOT-DOCKED` | Ship not available for trade |

## 💰 Fee Structure

The platform charges a configurable docking fee on all trades:
- **Default Rate**: 3.0% (30 basis points)
- **Calculation**: `(price × fee) ÷ 1000`
- **Distribution**: Fee goes to station chief, remainder to seller
- **Maximum Rate**: 100% (1000 basis points)

## 🚀 Getting Started

### Prerequisites
- Stacks wallet with STX tokens
- Access to Stacks blockchain (mainnet/testnet)
- Clarity contract deployment environment

### Deployment
1. Deploy the contract to your preferred Stacks network
2. Note the contract address for integration
3. Fund your wallet with STX for transactions

### Basic Usage

#### Manufacturing Your First Ship
```clarity
;; Create a space-worthy fighter ship
(contract-call? .vortiq manufacture-ship "X-Wing Fighter, Twin Ion Engines, Hyperdrive Capable" true)
```

#### Listing for Sale
```clarity
;; List ship #1 for 1000 STX
(contract-call? .vortiq dock-for-trade u1 u1000000000)
```

#### Purchasing a Ship
```clarity
;; Buy ship #1 (automatically handles payments and transfers)
(contract-call? .vortiq acquire-ship u1)
```

## 🔍 Example Workflows

### Manufacturer Workflow
1. **Create Ships**: Use `manufacture-ship` with detailed specifications
2. **List for Trade**: Use `dock-for-trade` with competitive pricing
3. **Manage Inventory**: Monitor fleet with `fleet-status`
4. **Transfer Directly**: Use `transfer-ship` for private sales

### Buyer Workflow
1. **Browse Ships**: Use `scan-ship` to view specifications
2. **Check Availability**: Use `check-docking` for pricing
3. **Purchase**: Use `acquire-ship` for instant ownership transfer

### Admin Workflow
1. **Monitor Fees**: Adjust rates with `update-docking-fee`
2. **Delegate Authority**: Use `appoint-station-chief` for governance

## 🛡️ Security Considerations

- **Ownership Validation**: All operations verify caller permissions
- **Input Sanitization**: Specifications limited to 256 ASCII characters
- **Economic Security**: Fee caps prevent excessive charges
- **State Integrity**: Atomic operations prevent partial state updates

## 🔮 Future Enhancements

- **Ship Categories**: Classification system for different ship types
- **Auction System**: Time-based bidding for rare ships
- **Reputation System**: Manufacturer ratings and reviews
- **Fleet Management**: Batch operations for large manufacturers
- **Insurance System**: Protection against ship loss or damage

## 📈 Analytics & Monitoring

Track platform metrics:
- Total ships manufactured
- Active trading volume
- Manufacturer participation
- Average ship prices
- Fee collection statistics

## 🤝 Contributing

We welcome contributions to improve Vortiq! Areas for development:
- Gas optimization
- Additional ship attributes
- Enhanced trading features
- Integration tools
- Documentation improvements

