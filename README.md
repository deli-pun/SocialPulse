# SocialPulse

A sentiment-driven smart contract for aggregating social signals, tracking trending topics, and monitoring crowd psychology indicators on the Stacks blockchain.

## Overview

SocialPulse is a decentralized platform built with Clarity smart contracts that enables the collection, aggregation, and analysis of social sentiment data. The contract processes social signals from various sources, calculates sentiment scores for trending topics, and provides crowd psychology metrics to help understand collective market sentiment and social trends.

## Features

- **Topic Management**: Create and track trending topics with aggregated sentiment data
- **Social Signal Submission**: Record individual social signals with sentiment scores and engagement weights
- **Weighted Sentiment Calculation**: Automatically compute weighted average sentiment based on engagement levels
- **Crowd Psychology Indicators**: Track fear, greed, uncertainty, conviction, and volatility metrics per topic
- **Authorization System**: Control data submission through authorized reporters
- **User Reputation**: Build reputation scores based on participation and signal accuracy
- **Real-time Analytics**: Access current sentiment and psychology metrics through read-only functions

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5

### Contract Architecture

The SocialPulse contract implements several key data structures:

#### Data Maps
- **topics**: Stores trending topic information with aggregated metrics
- **social-signals**: Records individual sentiment signals submitted by users
- **topic-names**: Maps topic names to IDs for efficient lookups
- **psychology-indicators**: Tracks psychological metrics per topic
- **authorized-reporters**: Maintains list of authorized data reporters
- **user-reputation**: Tracks user reputation and accuracy scores

#### Sentiment Scoring
- Range: 0-100 (0 = very negative, 50 = neutral, 100 = very positive)
- Weighted averaging based on engagement metrics
- Engagement weight range: 1-1000

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Setup Instructions

1. Clone the repository:
```bash
git clone <repository-url>
cd SocialPulse
```

2. Navigate to the contract directory:
```bash
cd SocialPulse_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Creating a New Topic

```clarity
(contract-call? .SocialPulse create-topic "Bitcoin")
```

Returns: `(ok u0)` where `u0` is the topic ID

### Submitting a Social Signal

```clarity
(contract-call? .SocialPulse submit-signal
  u0                    ;; topic-id
  u75                   ;; sentiment-score (0-100)
  u500                  ;; engagement-weight (1-1000)
  "twitter-mention"     ;; signal-type
  none                  ;; optional metadata-hash
)
```

Returns: `(ok u0)` where `u0` is the signal ID

### Querying Topic Sentiment

```clarity
(contract-call? .SocialPulse get-topic u0)
```

### Getting Crowd Psychology Summary

```clarity
(contract-call? .SocialPulse get-crowd-psychology-summary u0)
```

Returns comprehensive psychology metrics including fear index, greed index, uncertainty, conviction, and volatility scores.

### Authorizing a Reporter (Owner Only)

```clarity
(contract-call? .SocialPulse authorize-reporter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### create-topic
Creates a new trending topic for tracking sentiment.

**Parameters:**
- `name` (string-ascii 64): The topic name

**Returns:** `(response uint uint)` - Topic ID on success

**Errors:**
- `err-already-exists (u102)`: Topic with this name already exists

---

#### submit-signal
Submits a social signal for a specific topic.

**Parameters:**
- `topic-id` (uint): The ID of the topic
- `sentiment-score` (uint): Sentiment value (0-100)
- `engagement-weight` (uint): Signal weight (1-1000)
- `signal-type` (string-ascii 32): Type of signal (e.g., "twitter", "reddit")
- `metadata-hash` (optional buff 32): Optional metadata reference

**Returns:** `(response uint uint)` - Signal ID on success

**Errors:**
- `err-not-found (u101)`: Topic not found or inactive
- `err-invalid-sentiment (u103)`: Sentiment score out of range
- `err-invalid-weight (u104)`: Engagement weight out of range

---

#### update-psychology-indicators
Updates crowd psychology metrics for a topic (authorized users only).

**Parameters:**
- `topic-id` (uint): The topic ID
- `fear-index` (uint): Fear level (0-100)
- `greed-index` (uint): Greed level (0-100)
- `uncertainty-index` (uint): Uncertainty level (0-100)
- `conviction-index` (uint): Conviction level (0-100)
- `volatility-score` (uint): Volatility metric

**Returns:** `(response bool uint)`

**Errors:**
- `err-not-found (u101)`: Topic not found
- `err-unauthorized (u105)`: Caller not authorized

---

#### authorize-reporter
Grants reporting privileges to a principal (owner only).

**Parameters:**
- `reporter` (principal): Address to authorize

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Only contract owner can authorize

---

#### revoke-reporter
Revokes reporting privileges from a principal (owner only).

**Parameters:**
- `reporter` (principal): Address to revoke

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Only contract owner can revoke

---

#### deactivate-topic
Deactivates a topic to prevent new signals (owner only).

**Parameters:**
- `topic-id` (uint): The topic ID to deactivate

**Returns:** `(response bool uint)`

**Errors:**
- `err-owner-only (u100)`: Only contract owner can deactivate
- `err-not-found (u101)`: Topic not found

---

### Read-Only Functions

#### get-topic
Retrieves full topic information by ID.

**Parameters:**
- `topic-id` (uint): The topic ID

**Returns:** `(response (optional topic-data) uint)`

---

#### get-topic-by-name
Retrieves topic information by name.

**Parameters:**
- `name` (string-ascii 64): The topic name

**Returns:** `(response (optional topic-data) uint)`

---

#### get-signal
Retrieves a specific social signal by ID.

**Parameters:**
- `signal-id` (uint): The signal ID

**Returns:** `(response (optional signal-data) uint)`

---

#### get-psychology-indicators
Retrieves crowd psychology metrics for a topic.

**Parameters:**
- `topic-id` (uint): The topic ID

**Returns:** `(response (optional psychology-data) uint)`

---

#### get-user-reputation
Retrieves reputation data for a user.

**Parameters:**
- `user` (principal): The user address

**Returns:** `(response (optional reputation-data) uint)`

---

#### is-reporter-authorized
Checks if a principal is an authorized reporter.

**Parameters:**
- `reporter` (principal): The reporter address

**Returns:** `(response bool uint)`

---

#### get-topic-sentiment
Gets the average sentiment score for a topic.

**Parameters:**
- `topic-id` (uint): The topic ID

**Returns:** `(response uint uint)` - Average sentiment score

---

#### get-total-topics
Returns the total number of topics created.

**Returns:** `(response uint uint)`

---

#### get-total-signals
Returns the total number of signals submitted.

**Returns:** `(response uint uint)`

---

#### get-crowd-psychology-summary
Retrieves comprehensive psychology and sentiment data for a topic.

**Parameters:**
- `topic-id` (uint): The topic ID

**Returns:** `(response summary-data uint)` - Includes topic name, sentiment, and all psychology indicators

---

## Deployment Guide

### Local Development Network (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
::deploy .SocialPulse
```

3. Interact with the contract using the console

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on the Stacks Explorer

### Mainnet Deployment

1. Thoroughly test on testnet before mainnet deployment

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify the contract address and initialization

## Security Considerations

### Access Control
- **Owner-Only Functions**: Topic deactivation and reporter authorization require contract owner privileges
- **Reporter Authorization**: Psychology indicator updates restricted to authorized reporters and owner
- **Public Submission**: Social signals can be submitted by any principal

### Input Validation
- Sentiment scores validated within 0-100 range
- Engagement weights limited to 1-1000 range
- Topic names limited to 64 ASCII characters
- Signal types limited to 32 ASCII characters

### Data Integrity
- Topics cannot be duplicated (enforced by name mapping)
- Inactive topics cannot receive new signals
- Weighted averaging prevents sentiment manipulation from low-engagement signals

### Best Practices
- Always verify topic exists before submitting signals
- Use appropriate engagement weights to reflect actual signal importance
- Monitor unauthorized access attempts through reporter authorization system
- Regularly review and update authorized reporters list
- Implement off-chain verification for metadata hashes

### Known Limitations
- No built-in mechanism to remove malicious signals once submitted
- Reputation system increases monotonically without decay
- No time-weighted decay for older signals in sentiment calculation
- Limited to 64-character topic names and 32-character signal types

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Topic or resource not found |
| u102 | err-already-exists | Topic name already exists |
| u103 | err-invalid-sentiment | Sentiment score outside valid range (0-100) |
| u104 | err-invalid-weight | Engagement weight outside valid range (1-1000) |
| u105 | err-unauthorized | Caller not authorized for this operation |

## Use Cases

### Market Sentiment Analysis
Track cryptocurrency or stock sentiment across social media platforms to gauge market psychology.

### Brand Monitoring
Monitor public sentiment about brands, products, or services in real-time.

### Trend Detection
Identify emerging topics and track their sentiment evolution over time.

### Social Analytics
Build decentralized social analytics platforms with verifiable, on-chain sentiment data.

### Reputation Systems
Integrate with prediction markets or content platforms to weight opinions by user reputation.

## Contributing

Contributions are welcome! Please ensure all contract changes:
- Pass Clarinet checks and tests
- Include appropriate error handling
- Maintain backward compatibility
- Follow Clarity best practices

## License

This project is licensed under the terms specified in the repository license file.

## Support

For questions, issues, or feature requests, please open an issue in the repository.
