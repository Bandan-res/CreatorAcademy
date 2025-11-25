# CreatorAcademy Smart Contract

## Overview
A Clarity smart contract for the Stacks blockchain that rewards content creators who produce guides for multiple games with verified creator status and exclusive in-game items.

## Key Features

### 1. Creator Management
- **Creator Profiles**: Track verification status, total guides, reputation score, and join date
- **Automatic Verification**: Creators can request verification after submitting minimum 3 guides
- **Manual Verification**: Contract owner can manually verify creators

### 2. Game Registration
- Register multiple games in the system
- Track total guides per game
- Enable/disable games

### 3. Guide Submission System
- Creators submit guides for specific games
- Each guide has: title, content hash (for IPFS/external storage), creation timestamp
- Guides tracked by unique ID
- Guide history maintained per creator

### 4. Reputation System
- Upvoting mechanism for guides
- Each upvote increases creator's reputation score
- Reputation required to claim exclusive items

### 5. In-Game Items/Rewards
- Owner can add exclusive items tied to specific games
- Items have minimum reputation requirements
- Creators can claim items once (no duplicates)
- Items can be deactivated by owner

## Main Functions

### Public Functions
- `register-game(name)` - Register a new game (owner only)
- `submit-guide(game-id, title, content-hash)` - Submit a guide for a game
- `upvote-guide(guide-id)` - Upvote a guide and increase creator reputation
- `request-verification()` - Request verified status (requires 3+ guides)
- `add-item(name, description, game-id, min-reputation)` - Add an in-game item (owner only)
- `claim-item(item-id)` - Claim an exclusive item (requires verification + reputation)
- `verify-creator(creator)` - Manually verify a creator (owner only)
- `deactivate-item(item-id)` - Deactivate an item (owner only)

### Read-Only Functions
- `get-creator(creator)` - Get creator profile
- `is-verified(creator)` - Check verification status
- `get-guide(guide-id)` - Get guide details
- `get-game(game-id)` - Get game details
- `get-game-id-by-name(name)` - Look up game ID by name
- `get-item(item-id)` - Get item details
- `has-claimed-item(item-id, creator)` - Check if item was claimed
- `get-total-verified-creators()` - Get total verified creators count
- `get-creator-guide-id(creator, index)` - Get guide ID by creator and index
- `get-contract-stats()` - Get overall contract statistics

## Constants
- `min-guides-for-verification`: 3 guides required for automatic verification
- Error codes: 100-108 for various validation failures

## Data Structures

### Creator Profile
```clarity
{
  verified: bool,
  total-guides: uint,
  reputation-score: uint,
  joined-at: uint
}
```

### Guide
```clarity
{
  creator: principal,
  game-id: uint,
  title: string-ascii 100,
  content-hash: string-ascii 64,
  created-at: uint,
  upvotes: uint
}
```

### Item/Reward
```clarity
{
  name: string-ascii 50,
  description: string-ascii 200,
  game-id: uint,
  min-reputation: uint,
  active: bool
}
```

## Workflow Example

1. **Owner registers games**: `register-game("Fortnite")`, `register-game("Minecraft")`
2. **Creator submits guides**: `submit-guide(1, "Beginner's Guide", "ipfs-hash-123")`
3. **Community upvotes**: `upvote-guide(1)` (increases reputation)
4. **Creator requests verification**: `request-verification()` (after 3+ guides)
5. **Owner adds exclusive items**: `add-item("Legendary Skin", "Exclusive creator skin", 1, 5)`
6. **Verified creators claim items**: `claim-item(1)` (requires verification + 5 reputation)

## Security Features
- Owner-only functions for critical operations
- Input validation on all parameters
- No duplicate item claims
- Verification requirements for exclusive features
- Reputation-based access control

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ Minor warnings about unchecked data (expected and handled)

## Next Steps
1. Write comprehensive unit tests
2. Deploy to testnet
3. Integrate with frontend application
4. Add off-chain content storage (IPFS)
