# CreatorAcademy

A decentralized platform built on the Stacks blockchain that rewards content creators who produce guides for multiple games with verified creator status and exclusive in-game items across titles.

## Overview

CreatorAcademy is a Clarity smart contract that manages a comprehensive ecosystem for gaming content creators. The platform enables creators to submit guides for various games, earn reputation through community upvotes, achieve verified status, and claim exclusive in-game rewards. By leveraging blockchain technology, the platform ensures transparent creator verification, immutable guide records, and provable reward distribution.

## Features

### Creator Management
- **Creator Profiles**: Track creator statistics including total guides, reputation score, verification status, and join date
- **Automatic Verification**: Creators automatically qualify for verification after submitting a minimum number of guides (default: 3)
- **Manual Verification**: Contract owner can manually verify creators who meet special criteria
- **Reputation System**: Reputation scores increase with guide upvotes, determining eligibility for premium rewards

### Guide Submission System
- **Multi-Game Support**: Submit guides for any registered game in the platform
- **Content Hash Storage**: Store IPFS or content hashes for decentralized guide storage
- **Community Voting**: Users can upvote guides, increasing both guide visibility and creator reputation
- **Guide Tracking**: Complete audit trail of all guides submitted by each creator

### Game Registry
- **Game Registration**: Platform administrators can register new games
- **Game Statistics**: Track total guides per game
- **Active Status Management**: Enable or disable games as needed

### Reward System
- **In-Game Items**: Define exclusive items with game association and reputation requirements
- **Reputation Gating**: Items require minimum reputation scores to claim
- **Claim Tracking**: Prevents duplicate claims and tracks all reward distributions
- **Cross-Title Rewards**: Single reputation score unlocks items across multiple games

### Platform Statistics
- **Total Verified Creators**: Track the growing creator community
- **Guide Count**: Monitor platform content growth
- **Item Distribution**: Track total available rewards
- **Game Ecosystem**: Monitor registered games

## Technical Specifications

### Blockchain Details
- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0

### Data Structures

#### Creator Profile
```clarity
{
  verified: bool,
  total-guides: uint,
  reputation-score: uint,
  joined-at: uint
}
```

#### Game Registry
```clarity
{
  name: (string-ascii 50),
  active: bool,
  total-guides: uint
}
```

#### Guide
```clarity
{
  creator: principal,
  game-id: uint,
  title: (string-ascii 100),
  content-hash: (string-ascii 64),
  created-at: uint,
  upvotes: uint
}
```

#### Item/Reward
```clarity
{
  name: (string-ascii 50),
  description: (string-ascii 200),
  game-id: uint,
  min-reputation: uint,
  active: bool
}
```

### Constants
- **Minimum Guides for Verification**: 3 guides
- **Error Codes**:
  - `u100`: Owner-only operation
  - `u101`: Creator not verified
  - `u102`: Already verified
  - `u103`: Guide not found
  - `u104`: Insufficient guides
  - `u105`: Item not found
  - `u106`: Item already claimed
  - `u107`: Invalid game
  - `u108`: Invalid input

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CreatorAcademy
```

2. Install dependencies:
```bash
cd CreatorAcademy_contract
npm install
```

3. Initialize Clarinet (if not already initialized):
```bash
clarinet integrate
```

4. Run tests:
```bash
clarinet test
```

5. Check contract syntax:
```bash
clarinet check
```

## Usage Examples

### For Content Creators

#### Submit a Guide
```clarity
;; Submit a guide for game ID 1
(contract-call? .CreatorAcademy submit-guide u1 "Ultimate Strategy Guide" "QmXyZ123...")
```

#### Request Verification
```clarity
;; After submitting 3+ guides, request verification
(contract-call? .CreatorAcademy request-verification)
```

#### Claim Reward
```clarity
;; Claim item ID 5 (requires verification and sufficient reputation)
(contract-call? .CreatorAcademy claim-item u5)
```

#### Check Creator Status
```clarity
;; Read-only: Check if verified
(contract-call? .CreatorAcademy is-verified 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Read-only: Get full creator profile
(contract-call? .CreatorAcademy get-creator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### For Community Members

#### Upvote a Guide
```clarity
;; Upvote guide ID 42 (increases creator reputation)
(contract-call? .CreatorAcademy upvote-guide u42)
```

#### View Guide Details
```clarity
;; Read-only: Get guide information
(contract-call? .CreatorAcademy get-guide u42)
```

#### Check Platform Statistics
```clarity
;; Read-only: Get platform statistics
(contract-call? .CreatorAcademy get-contract-stats)
```

### For Platform Administrators

#### Register a New Game
```clarity
;; Owner only: Register a new game
(contract-call? .CreatorAcademy register-game "Epic Adventure RPG")
```

#### Add In-Game Reward
```clarity
;; Owner only: Add item for game 1 requiring 50 reputation
(contract-call? .CreatorAcademy add-item
  "Legendary Sword"
  "Exclusive weapon for verified creators"
  u1
  u50)
```

#### Manually Verify Creator
```clarity
;; Owner only: Manually verify a creator
(contract-call? .CreatorAcademy verify-creator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### Deactivate Reward
```clarity
;; Owner only: Deactivate item ID 10
(contract-call? .CreatorAcademy deactivate-item u10)
```

## Contract Functions Documentation

### Public Functions

#### `register-game`
**Access**: Owner only
**Parameters**:
- `name` (string-ascii 50): Game name

**Description**: Registers a new game in the platform.

**Returns**: `(response uint uint)` - Game ID on success

---

#### `submit-guide`
**Access**: Public
**Parameters**:
- `game-id` (uint): ID of the game
- `title` (string-ascii 100): Guide title
- `content-hash` (string-ascii 64): Content hash (IPFS or similar)

**Description**: Submits a new guide for a game. Creates creator profile if first guide. Updates creator statistics and game guide count.

**Returns**: `(response uint uint)` - Guide ID on success

---

#### `upvote-guide`
**Access**: Public
**Parameters**:
- `guide-id` (uint): ID of the guide to upvote

**Description**: Upvotes a guide and increases the creator's reputation score by 1.

**Returns**: `(response bool uint)`

---

#### `request-verification`
**Access**: Public
**Parameters**: None

**Description**: Requests creator verification. Automatically grants verification if the creator has submitted at least 3 guides. Cannot be called if already verified.

**Returns**: `(response bool uint)`

---

#### `add-item`
**Access**: Owner only
**Parameters**:
- `name` (string-ascii 50): Item name
- `description` (string-ascii 200): Item description
- `game-id` (uint): Associated game ID
- `min-reputation` (uint): Minimum reputation required to claim

**Description**: Adds a new in-game item/reward to the platform.

**Returns**: `(response uint uint)` - Item ID on success

---

#### `claim-item`
**Access**: Verified creators only
**Parameters**:
- `item-id` (uint): ID of the item to claim

**Description**: Claims an in-game item. Requires verification, sufficient reputation, and that the item hasn't been claimed before.

**Returns**: `(response bool uint)`

---

#### `verify-creator`
**Access**: Owner only
**Parameters**:
- `creator` (principal): Creator principal to verify

**Description**: Manually verifies a creator, bypassing the minimum guide requirement.

**Returns**: `(response bool uint)`

---

#### `deactivate-item`
**Access**: Owner only
**Parameters**:
- `item-id` (uint): Item ID to deactivate

**Description**: Deactivates an item, preventing future claims.

**Returns**: `(response bool uint)`

---

### Read-Only Functions

#### `get-creator`
**Parameters**: `creator` (principal)
**Returns**: Creator profile or none

#### `is-verified`
**Parameters**: `creator` (principal)
**Returns**: Boolean verification status

#### `get-guide`
**Parameters**: `guide-id` (uint)
**Returns**: Guide details or none

#### `get-game`
**Parameters**: `game-id` (uint)
**Returns**: Game details or none

#### `get-game-id-by-name`
**Parameters**: `name` (string-ascii 50)
**Returns**: Game ID or none

#### `get-item`
**Parameters**: `item-id` (uint)
**Returns**: Item details or none

#### `has-claimed-item`
**Parameters**: `item-id` (uint), `creator` (principal)
**Returns**: Boolean claim status

#### `get-total-verified-creators`
**Parameters**: None
**Returns**: Total count of verified creators

#### `get-creator-guide-id`
**Parameters**: `creator` (principal), `index` (uint)
**Returns**: Guide ID at index for creator

#### `get-contract-stats`
**Parameters**: None
**Returns**: Platform statistics (total guides, items, games, verified creators)

---

## Deployment Guide

### Local Development (Clarinet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contract
```

3. Interact with functions in the console using the examples above.

### Testnet Deployment

1. Configure your testnet account in `Clarinet.toml`:
```toml
[accounts.deployer]
mnemonic = "your testnet mnemonic here"
```

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Note the deployed contract address for integration.

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Audit the contract code
3. Configure mainnet deployer account
4. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Steps

1. **Register Initial Games**: Call `register-game` for each game in your ecosystem
2. **Add Initial Rewards**: Create starter rewards using `add-item`
3. **Verify Contract**: Ensure contract owner is correctly set
4. **Monitor Events**: Set up event monitoring for guide submissions and claims
5. **Integration**: Provide contract address to game clients for integration

## Security Notes

### Access Control
- **Owner-Only Functions**: Critical administrative functions (register-game, add-item, verify-creator, deactivate-item) are restricted to the contract owner
- **Verification Required**: Reward claims require verified creator status
- **Single Owner**: Contract has a single immutable owner set at deployment

### Safety Mechanisms
- **Duplicate Prevention**: Item claims are tracked to prevent double-claiming
- **Input Validation**: All user inputs are validated for non-empty strings
- **Game Validation**: Guide submissions require valid, active game IDs
- **Reputation Gating**: Items can only be claimed by creators meeting reputation requirements

### Potential Risks and Mitigations

#### Centralization Risk
- **Risk**: Single contract owner has significant control
- **Mitigation**: Consider implementing a DAO or multi-sig governance in future versions

#### Upvote Gaming
- **Risk**: Users could spam upvotes to artificially inflate creator reputation
- **Mitigation**: Current design allows unlimited upvotes; consider implementing:
  - One upvote per user per guide
  - Reputation decay over time
  - Weighted voting based on voter reputation

#### Content Quality
- **Risk**: No on-chain content quality verification
- **Mitigation**:
  - Content hashes allow off-chain verification
  - Community upvoting provides quality signals
  - Consider integrating content moderation mechanisms

#### Scalability Considerations
- Guide and item IDs are unlimited (uint type)
- No pagination built-in for guide queries
- Consider implementing batch read functions for production use

### Best Practices for Integration

1. **Content Storage**: Store actual guide content on IPFS or decentralized storage; only store hashes on-chain
2. **Event Monitoring**: Monitor contract events for real-time updates
3. **Error Handling**: Implement proper error handling for all contract interactions
4. **Gas Optimization**: Batch read-only calls when possible
5. **User Experience**: Cache contract data to reduce blockchain queries
6. **Backup Data**: Maintain off-chain backups of critical data indexed by blockchain events

### Audit Recommendations

Before mainnet deployment, consider auditing:
- Access control implementation
- Integer overflow/underflow scenarios (Clarity has built-in protections)
- Map storage patterns and gas costs
- Edge cases in verification logic
- Upgrade path considerations

## License

This project is licensed under the MIT License.

## Support and Contact

For questions, issues, or contributions, please open an issue in the repository or contact the development team.

## Roadmap

Potential future enhancements:
- Multi-signature contract ownership
- DAO governance for game registration and item approval
- Creator tiers with escalating benefits
- Guide NFT minting for top-rated content
- Cross-chain reward claiming
- Advanced reputation algorithms with decay
- Creator royalties from guide views/usage
- Integration APIs for game developers