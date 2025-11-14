
A decentralized marketplace enabling homeowners and businesses to trade surplus renewable energy directly with their neighbors through blockchain-based smart contracts.

## Overview

This platform allows energy producers with solar panels, wind turbines, or other renewable sources to monetize their excess electricity by selling it directly to nearby consumers. The system handles energy listings, purchases, delivery tracking, and automated payments without intermediaries.

## Core Features

### Energy Producer Capabilities
- Register as an energy producer with system capacity details
- List available energy units with pricing in microSTX
- Set flexible pricing based on time, demand, or availability
- Track total energy sold and revenue earned
- Manage active and completed listings
- Update production capacity and availability status

### Energy Consumer Capabilities
- Browse available energy listings from nearby producers
- Purchase energy units directly through smart contracts
- Track purchase history and consumption patterns
- View energy delivery status and confirmations
- Access transparent pricing and producer information
- Monitor total energy purchased and costs

### Marketplace Operations
- Automated matching of buyers and sellers
- Real-time energy availability updates
- Secure payment processing in STX tokens
- Energy delivery confirmation mechanism
- Dispute resolution framework
- Performance metrics and analytics

## Technical Architecture

### Data Structures
- **Producer Registry**: Stores producer profiles, capacity, and status
- **Consumer Registry**: Maintains consumer accounts and purchase history
- **Energy Listings**: Active offers with pricing and availability
- **Transaction Records**: Complete history of all energy trades
- **Delivery Confirmations**: Proof of energy transfer completion

### Smart Contract Functions
- Producer registration and profile management
- Energy listing creation and updates
- Purchase execution and payment processing
- Delivery confirmation and verification
- Balance and history queries
- Administrative controls

## Use Cases

1. **Residential Solar Sharing**: Homeowners with solar panels sell daytime surplus to neighbors
2. **Community Wind Projects**: Local wind farms distribute energy to participating households
3. **Business Peak Shaving**: Commercial buildings trade excess capacity during off-peak hours
4. **Microgrid Management**: Neighborhood energy networks balance supply and demand
5. **EV Charging Networks**: Station owners monetize renewable energy for electric vehicles

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation
```bash
npm install
```

### Testing
```bash
clarinet check
clarinet test
```

### Deployment
Configure your deployment settings in `Clarinet.toml` and deploy to desired network.

## Contract Design

The contract maintains a simple, transparent model where:
- Producers list energy in measurable units (kWh)
- Consumers purchase using STX tokens
- Platform tracks all transactions immutably
- Delivery confirmations ensure accountability
- No hidden fees or complex intermediaries

## Security Considerations

- Only registered producers can create listings
- Payments held until delivery confirmation
- Consumer protections against non-delivery
- Producer protections against payment disputes
- Administrative controls for system integrity

## Future Enhancements

- Dynamic pricing algorithms based on grid demand
- Integration with IoT smart meters for automated tracking
- Reputation systems for reliable producers and consumers
- Carbon credit generation and trading
- Cross-region energy trading capabilities

## License

MIT License - feel free to use and modify for your renewable energy projects.
