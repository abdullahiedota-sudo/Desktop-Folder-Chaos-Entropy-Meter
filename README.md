# Desktop Folder Chaos Entropy Meter

A blockchain-based system for measuring and tracking the entropy (disorder) of desktop organization using Clarity smart contracts on the Stacks blockchain.

## Overview

The Desktop Folder Chaos Entropy Meter is a decentralized application that quantifies and immortalizes the chaos of your digital workspace. By analyzing patterns like "New Folder (14)", "Untitled-final-FINAL-v2-ACTUAL.txt", and hundreds of unorganized screenshots, this system provides scientific measurements of desktop disorder.

## Features

### Screenshot Timestamp Archaeology
- Analyzes the 437 screenshots you took "for reference" and never looked at again
- Tracks screenshot accumulation patterns over time
- Records entropy scores based on screenshot naming conventions
- Maintains an immutable ledger of digital hoarding habits

### Download Folder Event Horizon
- Calculates when your Downloads folder will achieve sentience from sheer file mass
- Monitors file count and storage metrics
- Predicts critical mass thresholds
- Issues warnings before digital collapse

## Smart Contracts

### 1. screenshot-timestamp-archaeology.clar
This contract manages screenshot analysis and entropy scoring:
- **Screenshot Registration**: Record screenshots with timestamps and metadata
- **Entropy Calculation**: Compute chaos scores based on file patterns
- **Historical Tracking**: Maintain chronological records of screenshot accumulation
- **Score Retrieval**: Query entropy metrics for any user

### 2. download-folder-event-horizon.clar
This contract handles Downloads folder monitoring and predictions:
- **File Mass Tracking**: Record file counts and storage usage
- **Sentience Prediction**: Calculate estimated time to folder sentience
- **Threshold Monitoring**: Track proximity to critical mass
- **Alert System**: Issue warnings as chaos levels increase

## Technical Architecture

### Data Types
- **Screenshot Records**: Timestamp, filename pattern, chaos score
- **Folder Metrics**: File count, total size, growth rate
- **Entropy Scores**: Calculated values representing disorder levels
- **User Profiles**: Cumulative statistics per principal

### Storage
- Map-based storage for efficient data retrieval
- Principal-based indexing for user-specific queries
- Counter variables for system-wide statistics

### Operations
- Read-only functions for data queries
- Public functions for recording new data
- Internal calculations for entropy scoring

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment
- Node.js for testing environment

### Setup
```bash
# Clone the repository
git clone https://github.com/abdullahiedota-sudo/Desktop-Folder-Chaos-Entropy-Meter.git
cd Desktop-Folder-Chaos-Entropy-Meter

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

## Usage

### Recording Screenshot Data
```clarity
(contract-call? .screenshot-timestamp-archaeology record-screenshot
  "Screenshot 2026-02-15 at 3.47.23 PM.png"
  u1739625443
  u85)
```

### Checking Downloads Folder Status
```clarity
(contract-call? .download-folder-event-horizon update-folder-metrics
  u2847
  u175829483520)
```

### Querying Entropy Scores
```clarity
(contract-call? .screenshot-timestamp-archaeology get-user-entropy tx-sender)
```

## Contract Functions

### Screenshot Timestamp Archaeology
- `record-screenshot`: Add new screenshot to the blockchain
- `calculate-entropy`: Compute chaos score for a filename
- `get-user-entropy`: Retrieve total entropy for a user
- `get-screenshot-count`: Get total screenshots recorded
- `get-average-entropy`: Calculate system-wide average chaos

### Download Folder Event Horizon
- `update-folder-metrics`: Record current folder state
- `predict-sentience`: Calculate time to critical mass
- `get-folder-status`: Retrieve current metrics
- `check-warning-level`: Get current danger level
- `get-total-tracked-files`: System-wide file count

## Testing

Run the comprehensive test suite:
```bash
npm test
```

Tests cover:
- Screenshot recording and retrieval
- Entropy calculation accuracy
- Folder metrics tracking
- Sentience prediction algorithms
- Edge cases and error handling

## Deployment

Deploy to Stacks testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/testnet.yaml
```

Deploy to Stacks mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p deployments/mainnet.yaml
```

## Contributing

Contributions welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

MIT License - See LICENSE file for details

## Acknowledgments

- Built with Clarity and Clarinet
- Powered by Stacks blockchain
- Inspired by the universal struggle against digital chaos

## Contact

For questions, issues, or contributions:
- GitHub: [@abdullahiedota-sudo](https://github.com/abdullahiedota-sudo)
- Project: [Desktop-Folder-Chaos-Entropy-Meter](https://github.com/abdullahiedota-sudo/Desktop-Folder-Chaos-Entropy-Meter)

---

*"In the entropy of our desktops, we find the true measure of our digital souls."*
