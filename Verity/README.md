# Verity 🛡️

A decentralized reputation system built on the Stacks blockchain, leveraging Bitcoin's security to create trustworthy, cross-platform user reputation scores.

## Overview

Verity enables users to build and maintain their reputation across multiple platforms and applications within the Stacks ecosystem. By utilizing smart contracts and Bitcoin's immutable ledger, Verity provides a transparent, tamper-proof reputation system that users truly own.

## Key Features

- **Bitcoin-Secured Reputation**: Leverage Stacks' unique connection to Bitcoin for ultimate security
- **Cross-Platform Integration**: Single reputation score usable across multiple dApps and platforms  
- **Stake-Based Ratings**: Prevent spam and ensure quality ratings through STX staking requirements
- **Verification System**: Platform admins and contract owners can verify legitimate users
- **Transparent Scoring**: All ratings and calculations are publicly auditable on-chain
- **Self-Sovereign Identity**: Users own and control their reputation data

## How It Works

### For Users
1. **Register**: Call `register-user()` to create your reputation profile
2. **Build Reputation**: Interact with integrated platforms to receive ratings
3. **Rate Others**: Submit ratings for other users (requires minimum 1 STX stake)
4. **Get Verified**: Increase trustworthiness through platform verification

### For Platforms
1. **Integrate**: Register your platform with Verity
2. **Query Reputation**: Use read-only functions to check user reputation scores
3. **Submit Ratings**: Allow your users to rate each other through your platform
4. **Verify Users**: Verify legitimate users to increase their credibility

## Smart Contract Functions

### Public Functions
- `register-user()` - Register a new user profile
- `submit-rating(ratee, rating, category)` - Rate another user (1-10 scale)
- `verify-user(user)` - Mark a user as verified (admin only)
- `register-platform(platform, admin, weight)` - Add platform integration

### Read-Only Functions
- `get-user-profile(user)` - Get complete user reputation data
- `get-reputation-percentage(user)` - Get reputation as 0-100 percentage
- `is-user-verified(user)` - Check verification status
- `get-rating(rater, ratee)` - Get specific rating between users

## Reputation Scoring

- **Starting Score**: New users begin with 5000/10000 (50% neutral rating)
- **Rating Scale**: Users can rate others from 1-10
- **Weighted Average**: Scores are calculated using weighted averages of all received ratings
- **Stake Requirement**: Minimum 1 STX stake required to submit ratings
- **Anti-Gaming**: Users cannot rate themselves, and duplicate ratings are prevented

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet recommended)
- Minimum 1 STX for rating submissions
- Access to a Stacks blockchain node or API

## Use Cases

- **Marketplace Trust**: Rate buyers and sellers in decentralized marketplaces
- **DeFi Lending**: Use reputation scores for uncollateralized lending decisions
- **Content Curation**: Reputation-weighted voting for content quality
- **Service Providers**: Rate freelancers, contractors, and service providers
- **Gaming**: Cross-game reputation for players and guild members
- **Social Networks**: Establish trust and credibility in decentralized social platforms

## Roadmap

- [ ] **Phase 1**: Core reputation system with basic rating functionality ✅
- [ ] **Phase 2**: Platform integration SDK and APIs
- [ ] **Phase 3**: Advanced reputation algorithms and machine learning integration
- [ ] **Phase 4**: Cross-chain reputation bridging
- [ ] **Phase 5**: Reputation NFTs and tokenized achievements

## Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request
