
## Overview

BillShip is a decentralized invoice reconciliation system for logistics operations built on the Stacks blockchain using Clarity smart contracts. It enables instant verification of invoices, shipments, and payments between shippers, carriers, and receivers with full transparency and immutability.

## Features

- **Invoice Management**: Create, submit, and track logistics invoices on-chain
- **Shipment Tracking**: Link invoices to shipment records with timestamps
- **Multi-Party Verification**: Shippers, carriers, and receivers can verify transactions
- **Dispute Resolution**: Built-in dispute mechanism with resolution workflow
- **Payment Reconciliation**: Track payment status and automate reconciliation
- **Audit Trail**: Immutable record of all invoice and shipment activities
- **Role-Based Access**: Contract owner can manage participants and resolve disputes

## Smart Contract Architecture

### Data Structures

1. **Invoices**: Store invoice details including amount, parties involved, and status
2. **Shipments**: Track shipment information linked to invoices
3. **Payments**: Record payment transactions and reconciliation status
4. **Disputes**: Manage dispute cases with resolution tracking
5. **Participants**: Maintain registry of authorized shippers, carriers, and receivers

### Core Functions

- Invoice creation and management
- Shipment recording and verification
- Payment processing and reconciliation
- Dispute filing and resolution
- Participant registration and authorization

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity and Stacks blockchain

### Installation

```bash
cd billship
npm install
```

### Running Tests

```bash
clarinet test
```

### Checking Contracts

```bash
clarinet check
```

## Usage

### Creating an Invoice

Shippers can create invoices for logistics services:
```clarity
(contract-call? .billship create-invoice 
  u1000000  ;; amount in micro-STX
  'SP2CARRIER...  ;; carrier principal
  'SP3RECEIVER...  ;; receiver principal
  "INV-001"  ;; invoice number
  "Description of service")
```

### Recording a Shipment

Carriers can record shipment details:
```clarity
(contract-call? .billship record-shipment
  u1  ;; invoice-id
  "TRACK-12345"  ;; tracking number
  "Origin Location"
  "Destination Location")
```

### Verifying an Invoice

Receivers can verify received shipments:
```clarity
(contract-call? .billship verify-invoice u1)
```

### Processing Payment

Make payment for an invoice:
```clarity
(contract-call? .billship process-payment u1)
```

## Project Structure

```
billship/
├── contracts/
│   └── billship.clar           # Main smart contract
├── tests/
│   └── billship.test.ts        # Contract tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml               # Project configuration
├── package.json
└── README.md
```

## Contract Status Flow

1. **PENDING** → Invoice created, awaiting shipment
2. **SHIPPED** → Shipment recorded by carrier
3. **DELIVERED** → Delivery confirmed
4. **VERIFIED** → Receiver verified the shipment
5. **PAID** → Payment processed and reconciled
6. **DISPUTED** → Dispute filed
7. **RESOLVED** → Dispute resolved

## Security Considerations

- Only authorized participants can perform operations
- Contract owner has administrative privileges
- Invoices cannot be modified after creation
- Payment amounts are validated against invoice amounts
- Dispute resolution requires owner intervention

## Contributing

This is a demonstration project for blockchain-based logistics invoice reconciliation.

## License

MIT License
