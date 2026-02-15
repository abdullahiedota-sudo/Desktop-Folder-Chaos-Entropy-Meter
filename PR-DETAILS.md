## Overview

This PR introduces two smart contracts that measure and track desktop folder chaos using blockchain technology. The system provides immutable records of digital disorder through screenshot analysis and Downloads folder monitoring.

## Changes

### New Contracts

**screenshot-timestamp-archaeology.clar** (327 lines)
- Records and analyzes screenshot accumulation patterns
- Calculates entropy scores based on filename characteristics
- Tracks user statistics including total screenshots, average entropy, and chaos streaks
- Implements daily screenshot counting and duplicate detection
- Provides read-only functions for querying user metrics and system-wide statistics

**download-folder-event-horizon.clar** (358 lines)
- Monitors Downloads folder file counts and storage metrics
- Predicts when folders will achieve "sentience" based on growth patterns
- Implements warning level system (safe → caution → danger → critical → sentient)
- Tracks historical snapshots of folder states
- Calculates chaos index based on file type diversity

## Key Features

### Screenshot Timestamp Archaeology
- **Entropy Calculation**: Automated scoring based on filename patterns
- **User Statistics**: Comprehensive tracking of per-user chaos metrics
- **Daily Tracking**: Monitor screenshot accumulation over time
- **Duplicate Prevention**: Filename indexing prevents duplicate entries
- **Chaos Classification**: 5-tier system (minimal → moderate → high → severe → catastrophic)

### Download Folder Event Horizon
- **Sentience Prediction**: Algorithmic forecasting of critical mass
- **Growth Rate Analysis**: Track folder expansion velocity
- **Warning System**: Progressive alert levels based on thresholds
- **Historical Snapshots**: Immutable record of folder state evolution
- **Diversity Metrics**: Measure chaos through file type variety

## Technical Implementation

### Data Structures
- Map-based storage for efficient lookups
- Principal-based indexing for user isolation
- Counter variables for system-wide aggregation
- Historical snapshot tracking with sequential IDs

### Constants & Thresholds
- Screenshot entropy levels: 25/50/75/90
- Sentience threshold: 10,000 files or 1TB
- Critical level: 5,000 files
- Warning level: 2,000 files

### Functions
- **Public**: Recording data, updating metrics, admin controls
- **Read-only**: Querying user stats, system metrics, predictions
- **Private**: Internal calculations, helper utilities

## Contract Validation

Both contracts pass `clarinet check` with zero errors:
- ✔ Syntax validation complete
- ✔ Type checking passed
- ✔ All functions properly defined

## Testing Considerations

Contracts include comprehensive read-only functions for testing:
- Preview entropy calculations before recording
- Simulate warning levels with test data
- Query all user statistics and system metrics
- Verify chaos level classifications

## Security

- Owner-only admin functions for system control
- Input validation on all public functions
- Principal-based access control for user data
- Immutable historical records prevent data tampering

## Future Enhancements

Potential improvements for future iterations:
- Cross-contract analytics combining both datasets
- Advanced pattern recognition for filename analysis
- Time-based decay functions for entropy scores
- Community leaderboards for chaos rankings

## Documentation

Comprehensive README.md included with:
- Installation and setup instructions
- Usage examples for all major functions
- Contract function reference
- Deployment guidelines

---

**Lines of Code**: 685 total (327 + 358)  
**Contract Language**: Clarity  
**Blockchain**: Stacks  
**Status**: Ready for review
