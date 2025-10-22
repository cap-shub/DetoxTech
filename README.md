# DetoxTech

A blockchain-based digital wellness tracker for managing screen time, mindfulness activities, and technology balance. Built on the Stacks blockchain using Clarity smart contracts.

## Overview

DetoxTech is a decentralized application that enables users to track their digital wellness journey on-chain. Users can log screen time sessions, record mindfulness activities, set personalized goals, earn wellness points, and unlock achievements as they maintain healthy technology habits.

## Features

### User Management
- User registration and profile creation
- Decentralized storage of wellness data on-chain
- Persistent tracking across sessions

### Screen Time Tracking
- Log screen time sessions with detailed metadata
- Categorize activities (social, work, entertainment, etc.)
- Mark sessions as productive or non-productive
- Track cumulative daily screen time

### Mindfulness Activities
- Record mindfulness sessions (meditation, breathing exercises, breaks)
- Track activity duration and type
- Earn wellness points for completed activities
- Build a history of mindfulness practices

### Goal Setting & Scoring
- Set personalized daily goals for screen time limits
- Define minimum mindfulness session targets
- Establish wellness score objectives
- Automatic wellness score calculation (0-100 scale)
- Score based on adherence to screen time limits and mindfulness goals

### Achievement System
- Unlock milestone-based achievements
- Screen time tracking achievements (Bronze, Silver, Gold)
- Mindfulness practice achievements (Bronze, Silver, Gold)
- Permanent on-chain achievement records

### Streak Tracking
- Monitor consecutive days of meeting wellness goals
- Automatic streak increment for successful days
- Streak reset for days below target

### Rewards System
- Earn wellness points for mindfulness activities
- Accumulate total rewards over time
- Points awarded based on activity duration (10 points per minute)

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity (Version 3)
- **Epoch**: Latest

### Contract Details
- **Contract Name**: DetoxTech
- **Version**: 1.0.0
- **Location**: `DetoxTech_contract/contracts/DetoxTech.clar`

### Data Structures

#### User Profile
```clarity
{
  screen-time-today: uint,        // Daily screen time in minutes
  mindfulness-sessions: uint,      // Total completed sessions
  wellness-score: uint,            // Score from 0-100
  streak-days: uint,               // Consecutive goal-meeting days
  last-activity-block: uint,       // Last activity block height
  total-rewards: uint              // Accumulated wellness points
}
```

#### Daily Goals
```clarity
{
  max-screen-time: uint,           // Target max screen time (minutes)
  min-mindfulness: uint,           // Minimum mindfulness sessions
  balance-target: uint             // Target wellness score (0-100)
}
```

#### Screen Session
```clarity
{
  duration: uint,                  // Session duration (minutes)
  app-category: string-ascii,      // Category (e.g., "social", "work")
  timestamp: uint,                 // Block height timestamp
  productive: bool                 // Productivity flag
}
```

#### Mindfulness Activity
```clarity
{
  activity-type: string-ascii,     // Type (e.g., "meditation", "breathing")
  duration: uint,                  // Activity duration (minutes)
  timestamp: uint,                 // Block height timestamp
  completed: bool                  // Completion status
}
```

### Milestone Thresholds

**Screen Time Achievements:**
- Bronze: 300 minutes (5 hours)
- Silver: 600 minutes (10 hours)
- Gold: 1200 minutes (20 hours)

**Mindfulness Achievements:**
- Bronze: 10 sessions
- Silver: 50 sessions
- Gold: 100 sessions

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | User or resource not found |
| u102 | err-already-exists | User already registered |
| u103 | err-invalid-amount | Invalid duration or amount provided |
| u104 | err-unauthorized | Unauthorized action |
| u105 | err-invalid-goal | Invalid goal parameters |

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14 or higher (for development tools)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DetoxTech
```

2. Navigate to the contract directory:
```bash
cd DetoxTech_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering a User

```clarity
;; Register as a new user
(contract-call? .DetoxTech register-user)

;; Returns: (ok true)
;; Creates profile with default goals:
;; - Max screen time: 120 minutes (2 hours)
;; - Min mindfulness sessions: 2
;; - Balance target: 70
```

### Setting Daily Goals

```clarity
;; Set custom daily goals
(contract-call? .DetoxTech set-daily-goals u180 u3 u80)

;; Parameters:
;; - max-screen-time: 180 minutes (3 hours)
;; - min-mindfulness: 3 sessions
;; - balance-target: 80 (out of 100)
```

### Logging Screen Time

```clarity
;; Log a 45-minute work session
(contract-call? .DetoxTech log-screen-time u45 "work" true)

;; Log a 30-minute social media session
(contract-call? .DetoxTech log-screen-time u30 "social" false)

;; Parameters:
;; - duration: time in minutes
;; - app-category: string describing activity type
;; - productive: boolean flag for productivity
```

### Recording Mindfulness Activities

```clarity
;; Log a 15-minute meditation session
(contract-call? .DetoxTech log-mindfulness-activity "meditation" u15)

;; Log a 5-minute breathing exercise
(contract-call? .DetoxTech log-mindfulness-activity "breathing" u5)

;; Parameters:
;; - activity-type: string describing activity
;; - duration: time in minutes
;; Rewards: Earns 10 points per minute (150 points for 15 min)
```

### Updating Wellness Score

```clarity
;; Calculate and update current wellness score
(contract-call? .DetoxTech update-wellness-score)

;; Returns: (ok <score>)
;; Score calculated based on:
;; - Screen time vs. goal (50 points max)
;; - Mindfulness sessions vs. goal (50 points max)
```

### Resetting Daily Statistics

```clarity
;; Reset daily stats (typically called at end of day)
(contract-call? .DetoxTech reset-daily-stats)

;; Effects:
;; - Resets screen-time-today to 0
;; - Resets mindfulness-sessions to 0
;; - Increments streak if goals were met
;; - Resets streak to 0 if goals not met
```

### Querying User Data

```clarity
;; Get user profile
(contract-call? .DetoxTech get-user-profile tx-sender)

;; Get daily goals
(contract-call? .DetoxTech get-daily-goals tx-sender)

;; Get specific screen session
(contract-call? .DetoxTech get-screen-session tx-sender u0)

;; Get specific mindfulness activity
(contract-call? .DetoxTech get-mindfulness-activity tx-sender u0)

;; Check for achievement
(contract-call? .DetoxTech has-achievement tx-sender "mindfulness-bronze")

;; Get total registered users
(contract-call? .DetoxTech get-total-users)

;; Calculate wellness score
(contract-call? .DetoxTech calculate-wellness-score tx-sender)

;; Get user counters
(contract-call? .DetoxTech get-user-counters tx-sender)

;; Check if wellness system is enabled
(contract-call? .DetoxTech is-wellness-enabled)
```

## Contract Functions Documentation

### Public Functions

#### register-user
```clarity
(define-public (register-user))
```
Registers a new user with default profile and goals.
- **Returns**: `(ok true)` on success, `err-already-exists` if user exists
- **Side Effects**: Creates user profile, sets default goals, initializes counters

#### set-daily-goals
```clarity
(define-public (set-daily-goals
  (max-screen-time uint)
  (min-mindfulness uint)
  (balance-target uint)))
```
Updates user's daily wellness goals.
- **Parameters**:
  - `max-screen-time`: Maximum daily screen time in minutes
  - `min-mindfulness`: Minimum daily mindfulness sessions
  - `balance-target`: Target wellness score (0-100)
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`, `err-invalid-goal`

#### log-screen-time
```clarity
(define-public (log-screen-time
  (duration uint)
  (app-category (string-ascii 50))
  (productive bool)))
```
Records a screen time session.
- **Parameters**:
  - `duration`: Session duration in minutes
  - `app-category`: Activity category string
  - `productive`: Whether time was productive
- **Returns**: `(ok session-id)` on success
- **Errors**: `err-not-found`, `err-invalid-amount`
- **Side Effects**: Updates profile, checks achievements

#### log-mindfulness-activity
```clarity
(define-public (log-mindfulness-activity
  (activity-type (string-ascii 50))
  (duration uint)))
```
Records a mindfulness activity.
- **Parameters**:
  - `activity-type`: Type of activity (e.g., "meditation")
  - `duration`: Activity duration in minutes
- **Returns**: `(ok activity-id)` on success
- **Errors**: `err-not-found`, `err-invalid-amount`
- **Side Effects**: Updates profile, awards rewards (10 points/min), checks achievements

#### update-wellness-score
```clarity
(define-public (update-wellness-score))
```
Calculates and updates user's wellness score.
- **Returns**: `(ok score)` with calculated score
- **Errors**: `err-not-found`
- **Calculation**: 50 points for screen time adherence + 50 points for mindfulness goal achievement

#### reset-daily-stats
```clarity
(define-public (reset-daily-stats))
```
Resets daily tracking statistics.
- **Returns**: `(ok true)` on success
- **Errors**: `err-not-found`
- **Side Effects**: Resets daily counters, updates streak based on goal achievement

#### toggle-wellness-system
```clarity
(define-public (toggle-wellness-system (enabled bool)))
```
Admin function to enable/disable wellness system.
- **Parameters**: `enabled`: Boolean to enable or disable system
- **Returns**: `(ok true)` on success
- **Errors**: `err-owner-only`
- **Restricted**: Contract owner only

### Read-Only Functions

#### get-user-profile
```clarity
(define-read-only (get-user-profile (user principal)))
```
Retrieves user's profile data.

#### get-daily-goals
```clarity
(define-read-only (get-daily-goals (user principal)))
```
Retrieves user's daily goals.

#### get-screen-session
```clarity
(define-read-only (get-screen-session (user principal) (session-id uint)))
```
Retrieves specific screen time session details.

#### get-mindfulness-activity
```clarity
(define-read-only (get-mindfulness-activity (user principal) (activity-id uint)))
```
Retrieves specific mindfulness activity details.

#### has-achievement
```clarity
(define-read-only (has-achievement (user principal) (achievement (string-ascii 50))))
```
Checks if user has earned a specific achievement.

#### get-total-users
```clarity
(define-read-only (get-total-users))
```
Returns total number of registered users.

#### calculate-wellness-score
```clarity
(define-read-only (calculate-wellness-score (user principal)))
```
Calculates user's current wellness score without updating profile.

#### get-user-counters
```clarity
(define-read-only (get-user-counters (user principal)))
```
Returns user's session and activity counters.

#### is-wellness-enabled
```clarity
(define-read-only (is-wellness-enabled))
```
Checks if wellness system is currently enabled.

## Deployment Guide

### Development Network (Devnet)

1. Start the development environment:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deployments generate --devnet
clarinet deployments apply --devnet
```

### Testnet Deployment

1. Configure Testnet settings in `settings/Testnet.toml`:
```toml
[network]
name = "testnet"
```

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Review the generated plan in `deployments/testnet.plan.yaml`

4. Deploy to Testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure Mainnet settings in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Carefully review the deployment plan

4. Deploy to Mainnet:
```bash
clarinet deployments apply --mainnet
```

**Important**: Ensure you have sufficient STX tokens for deployment fees and test thoroughly on devnet and testnet before mainnet deployment.

## Security Notes

### Access Control
- Contract owner has exclusive access to `toggle-wellness-system` function
- All user functions are sender-restricted through `tx-sender`
- User data is isolated per principal address

### Data Validation
- Duration values must be greater than zero
- Balance targets must not exceed 100
- User registration prevents duplicate accounts
- Goal validation ensures valid parameters

### Best Practices

1. **User Registration**: Always register before calling other functions
2. **Daily Resets**: Implement off-chain scheduling to call `reset-daily-stats` daily
3. **Goal Setting**: Set realistic goals based on individual habits
4. **Data Privacy**: All data is public on-chain; consider privacy implications
5. **Transaction Fees**: Users pay gas fees for all state-changing operations

### Limitations

- No token transfers or financial functionality (wellness points are non-transferable)
- Achievement unlocking is permanent and cannot be revoked
- Daily stats must be manually reset (no automatic time-based resets)
- Session history grows unbounded (consider archival strategies)
- No built-in data migration or upgrade path

### Auditing

This contract has not undergone a formal security audit. Users should:
- Review the source code thoroughly
- Test extensively on devnet/testnet
- Consider engaging professional auditors before mainnet deployment
- Monitor contract interactions regularly

## Development

### Project Structure
```
DetoxTech/
├── README.md
└── DetoxTech_contract/
    ├── contracts/
    │   └── DetoxTech.clar
    ├── settings/
    │   ├── Devnet.toml
    │   ├── Testnet.toml
    │   └── Mainnet.toml
    ├── Clarinet.toml
    ├── package.json
    └── tsconfig.json
```

### Testing

Run contract checks:
```bash
clarinet check
```

Run unit tests:
```bash
clarinet test
```

Open Clarinet console for interactive testing:
```bash
clarinet console
```

### Contributing

When contributing to this project:
1. Test all changes thoroughly on devnet
2. Follow Clarity best practices
3. Document new functions and features
4. Update tests for new functionality
5. Maintain backward compatibility when possible

## License

Please refer to the project's license file for usage terms and conditions.

## Support

For issues, questions, or contributions, please refer to the project's repository issue tracker.

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
