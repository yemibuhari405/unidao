
UniDAO is a decentralized autonomous organization (DAO) smart contract designed to tokenize the governance of online universities. The system allows stakeholders to participate in decision-making processes through token-based voting mechanisms.

## Features

### Governance Token Management
- **Token Distribution**: Mint and distribute governance tokens to stakeholders
- **Balance Tracking**: Track token holdings for all participants
- **Token Transfer**: Enable token transfers between stakeholders

### Proposal System
- **Proposal Creation**: Members can create governance proposals with descriptions and voting periods
- **Proposal Types**: Support for various proposal categories (curriculum, funding, membership, policy)
- **Proposal Status**: Track proposal lifecycle (pending, active, passed, rejected, executed)

### Voting Mechanism
- **Weighted Voting**: Vote weight based on token holdings
- **Vote Tracking**: Record votes (for/against) per proposal
- **Voting Period**: Time-bound voting windows with start and end blocks

### University Governance
- **Member Management**: Add/remove university members with roles
- **Role-Based Access**: Different roles (admin, faculty, student, contributor)
- **Quorum Requirements**: Configurable voting thresholds
- **Execution Control**: Approved proposals can be executed by admins

## Contract Structure

### Data Variables
- `contract-owner`: Admin who deployed the contract
- `token-name`: Name of the governance token
- `token-symbol`: Symbol for the governance token
- `total-supply`: Total circulating governance tokens
- `proposal-count`: Counter for created proposals
- `min-quorum-percentage`: Minimum participation threshold
- `voting-period-blocks`: Duration of voting periods

### Data Maps
- `token-balances`: Track token holdings per principal
- `proposals`: Store proposal details and metadata
- `votes`: Record individual votes on proposals
- `members`: Track university member information
- `proposal-votes-count`: Aggregate vote tallies per proposal

## Usage

### For Admins
1. Deploy contract and receive initial token allocation
2. Distribute tokens to stakeholders
3. Add members with appropriate roles
4. Execute approved proposals

### For Token Holders
1. Create proposals for university governance
2. Vote on active proposals
3. Transfer tokens to other members
4. View proposal status and results

### For Members
1. Participate in governance discussions
2. Contribute to university development
3. Vote on proposals if holding tokens

## Technical Details

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet
- **Token Standard**: Custom governance token

## Core Functions

### Administrative
- `initialize-contract`: Set up initial parameters
- `add-member`: Register new university members
- `remove-member`: Deactivate members
- `execute-proposal`: Implement approved proposals

### Token Operations
- `mint-tokens`: Create new governance tokens
- `transfer-tokens`: Move tokens between accounts
- `get-balance`: Query token holdings

### Governance
- `create-proposal`: Submit new proposals
- `vote-on-proposal`: Cast votes on active proposals
- `get-proposal-info`: Retrieve proposal details
- `get-proposal-result`: Check voting outcomes

## Security Features

- Owner-only administrative functions
- Member verification for sensitive operations
- Voting period enforcement
- Double-vote prevention
- Balance verification for token operations

## Development

### Prerequisites
- Clarinet CLI installed
- Node.js and npm

### Commands
```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy locally
clarinet integrate
```

## License

MIT License

## Contributing

Contributions are welcome! Please ensure all code passes `clarinet check` before submitting.
