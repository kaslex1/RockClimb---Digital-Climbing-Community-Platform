# RockClimb 🧗

A blockchain-based digital climbing community platform built on Stacks that enables climbers to share routes, log ascents, and earn rewards for community contributions.

## Overview

RockClimb creates a decentralized climbing community where users can document climbing routes, track their ascents, and earn Summit Tokens (RST) for their achievements. The platform combines route documentation, ascent tracking, and a reward system to incentivize quality contributions and active participation in the climbing community.

## Features

### 🎯 Core Functionality

- **Route Documentation**: Add detailed climbing routes with grade, location, and protection info
- **Ascent Logging**: Track your climbing attempts with style, conditions, and completion status
- **Route Reviews**: Rate and review routes with grade accuracy opinions
- **Climber Profiles**: Build your climbing profile with discipline preferences and statistics
- **Milestone System**: Unlock achievements for dedication and progression
- **Token Rewards**: Earn RST tokens for adding routes, logging ascents, and milestones

### 💰 Token Economics

**Token Details:**
- Name: RockClimb Summit Token
- Symbol: RST
- Decimals: 6
- Max Supply: 46,000 RST

**Reward Structure:**
- Log Completed Ascent: 2.4 RST
- Log Failed Attempt: 0.6 RST (25% of completed)
- Add Climbing Route: 3.1 RST
- Claim Milestone: 9.7 RST

## Smart Contract Functions

### Public Functions

#### `add-climbing-route`
Document a new climbing route.

```clarity
(add-climbing-route 
  (route-name (string-ascii 26))
  (location (string-ascii 22))
  (climb-type (string-ascii 12))
  (grade uint)
  (height uint)
  (protection (string-ascii 16)))
```

**Parameters:**
- `route-name`: Name of the route (max 26 characters)
- `location`: Climbing location/crag name (max 22 characters)
- `climb-type`: Type of climb (e.g., "sport", "trad", "bouldering", "alpine", "multi-pitch")
- `grade`: YDS grade × 10 (e.g., 5.10a = 510, 5.12d = 512)
- `height`: Route height in meters
- `protection`: Protection type ("bolted", "trad", "mixed", "none")

**Returns:** Route ID

**Rewards:** 3.1 RST tokens

**Grade Examples:**
- 5.7 = 507
- 5.10a = 510
- 5.11c = 511
- 5.13b = 513

---

#### `log-ascent`
Log a climbing attempt or successful ascent.

```clarity
(log-ascent
  (route-id uint)
  (ascent-style (string-ascii 8))
  (attempts uint)
  (climb-time uint)
  (conditions (string-ascii 8))
  (climb-notes (string-ascii 90))
  (completed bool))
```

**Parameters:**
- `route-id`: ID of the route climbed
- `ascent-style`: Style of ascent ("onsight", "flash", "redpoint", "toprope")
- `attempts`: Number of attempts on the route
- `climb-time`: Time spent climbing (minutes)
- `conditions`: Weather/conditions ("dry", "wet", "windy", "cold")
- `climb-notes`: Personal notes about the climb
- `completed`: Whether the ascent was successful

**Ascent Styles:**
- **onsight**: First try, no prior knowledge
- **flash**: First try with beta/information
- **redpoint**: Successful after previous attempts
- **toprope**: Top-rope ascent

**Returns:** Ascent ID

**Rewards:** 
- Completed: 2.4 RST tokens + updates max grade
- Failed: 0.6 RST tokens (encourages logging all attempts)

---

#### `write-review`
Write a review for a climbing route.

```clarity
(write-review
  (route-id uint)
  (rating uint)
  (review-text (string-ascii 90))
  (grade-opinion (string-ascii 8)))
```

**Parameters:**
- `route-id`: ID of the route to review
- `rating`: Overall rating (1-10)
- `review-text`: Written review (max 90 characters)
- `grade-opinion`: Grade accuracy ("soft", "accurate", "stiff")

**Grade Opinions:**
- **soft**: Easier than stated grade
- **accurate**: Grade is correct
- **stiff**: Harder than stated grade

**Restrictions:**
- Can only review each route once

---

#### `vote-beta`
Vote for a helpful review (beta = climbing information/advice).

```clarity
(vote-beta
  (route-id uint)
  (reviewer principal))
```

**Parameters:**
- `route-id`: ID of the route
- `reviewer`: Principal of the review author

**Restrictions:**
- Cannot vote for your own reviews

---

#### `update-climb-discipline`
Update your preferred climbing discipline.

```clarity
(update-climb-discipline (new-climb-discipline (string-ascii 12)))
```

**Supported Disciplines:**
- sport
- trad
- bouldering
- alpine
- multi-pitch

---

#### `claim-milestone`
Claim achievement milestones for exceptional dedication.

```clarity
(claim-milestone (milestone (string-ascii 12)))
```

**Available Milestones:**
- `"crusher-70"`: Log 70 ascents
- `"setter-13"`: Add 13 climbing routes

**Rewards:** 9.7 RST tokens per milestone

---

#### `update-username`
Set or update your climber username.

```clarity
(update-username (new-username (string-ascii 24)))
```

### Read-Only Functions

#### `get-climber-profile`
Get a climber's profile information.

```clarity
(get-climber-profile (climber principal))
```

**Returns:**
- username
- climb-discipline
- ascents-logged
- routes-added
- max-grade (highest grade climbed × 10)
- climber-level (1-5)
- join-date

---

#### `get-climbing-route`
Get route details by ID.

```clarity
(get-climbing-route (route-id uint))
```

**Returns:**
- route-name
- location
- climb-type
- grade (YDS × 10)
- height (meters)
- protection
- setter
- ascent-count
- average-rating

---

#### `get-ascent-log`
Get ascent log details by ID.

```clarity
(get-ascent-log (ascent-id uint))
```

**Returns:**
- route-id
- climber
- ascent-style
- attempts
- climb-time
- conditions
- climb-notes
- ascent-date
- completed

---

#### `get-route-review`
Get a specific review for a route.

```clarity
(get-route-review (route-id uint) (reviewer principal))
```

**Returns:**
- rating
- review-text
- grade-opinion
- review-date
- beta-votes

---

#### `get-milestone`
Check if a climber has claimed a specific milestone.

```clarity
(get-milestone (climber principal) (milestone (string-ascii 12)))
```

---

#### Token Functions
- `get-name`: Returns token name
- `get-symbol`: Returns token symbol
- `get-decimals`: Returns token decimals
- `get-balance`: Returns balance for a user

## Climber Progression System

### Climber Levels
Your climber level increases based on:
- Completed ascent grades (grade/200 per ascent)
- Example: Completing a 5.11a (grade 511) adds 2.5 to your level

### Max Grade Tracking
The system automatically tracks your highest successfully completed grade:
- Updates when you complete a harder route
- Displayed as YDS × 10 (e.g., 512 = 5.12d)

### Profile Statistics
Each climber profile tracks:
- Total ascents logged (completed + failed)
- Total routes added to database
- Maximum grade achieved
- Current climber level (1-5)
- Join date

## YDS Grade System

The Yosemite Decimal System (YDS) is used for route difficulty:

| Grade | Stored As | Description |
|-------|-----------|-------------|
| 5.5   | 505       | Beginner |
| 5.7   | 507       | Novice |
| 5.9   | 509       | Intermediate |
| 5.10a | 510       | Advanced beginner |
| 5.11a | 511       | Intermediate+ |
| 5.12a | 512       | Advanced |
| 5.13a | 513       | Expert |
| 5.14a | 514       | Elite |
| 5.15a | 515       | World class |

**Note:** Grades are stored as integers (multiplied by 10) for on-chain storage efficiency.

## Usage Examples

### Adding a Climbing Route

```clarity
(contract-call? .rock-climb add-climbing-route
  "Midnight Lightning"
  "Camp 4, Yosemite"
  "bouldering"
  u514
  u5
  "none")
```

### Logging a Successful Ascent

```clarity
(contract-call? .rock-climb log-ascent
  u1
  "redpoint"
  u3
  u25
  "dry"
  "Crux was harder than expected, but the holds were solid. Great route!"
  true)
```

### Logging a Failed Attempt

```clarity
(contract-call? .rock-climb log-ascent
  u2
  "onsight"
  u1
  u15
  "wet"
  "Too slippery today, will come back when dry."
  false)
```

### Writing a Route Review

```clarity
(contract-call? .rock-climb write-review
  u1
  u9
  "Classic route! Perfect hand jams throughout. Highly recommend for trad beginners."
  "accurate")
```

### Voting for Helpful Beta

```clarity
(contract-call? .rock-climb vote-beta
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Claiming a Milestone

```clarity
(contract-call? .rock-climb claim-milestone "crusher-70")
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Resource not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-unauthorized | Unauthorized action |
| u104 | err-invalid-input | Invalid input parameters |

## Security Considerations

1. **One Review Per Route**: Users can only review each route once
2. **Self-Vote Prevention**: Cannot vote for your own reviews
3. **Grade Validation**: Minimum grade of 5.0 (500) enforced
4. **Input Validation**: All inputs validated for proper ranges and lengths
5. **Token Supply Cap**: Maximum supply enforced at 46,000 RST
6. **Milestone Protection**: Milestones can only be claimed once

## Token Economics Analysis

**Maximum Token Distribution:**
- Completed ascents: Unlimited × 2.4 RST = Primary distribution
- Failed attempts: Unlimited × 0.6 RST = Secondary distribution
- Route documentation: Unlimited × 3.1 RST = Tertiary distribution
- Milestones: 2 milestones × 9.7 RST = 19.4 RST per climber max
- **Total Supply Cap**: 46,000 RST (46,000,000,000 micro-tokens)

**Incentive Structure:**
- Rewards both successful climbs (2.4 RST) and failed attempts (0.6 RST)
- Higher reward for route documentation (3.1 RST) encourages community building
- Failed attempts get 25% reward to encourage honest logging
- Substantial milestone rewards for long-term engagement

## Development

### Prerequisites
- Stacks blockchain node
- Clarinet CLI for testing

### Testing
Run the test suite with:
```bash
clarinet test
```

### Deployment
Deploy to testnet/mainnet using:
```bash
clarinet deploy
```

## Roadmap

### Phase 2
- [ ] Photo uploads (IPFS integration)
- [ ] GPS coordinate tracking
- [ ] Route difficulty consensus mechanism
- [ ] Climbing gym integration

### Phase 3
- [ ] Beta video submissions
- [ ] Partner matching for climbing sessions
- [ ] Gear recommendations based on route type
- [ ] Weather integration for optimal climbing conditions

### Phase 4
- [ ] NFT achievements for notable ascents
- [ ] Sponsorship marketplace
- [ ] Competition hosting
- [ ] Virtual climbing challenges
- [ ] Climbing trip planning tools

## Use Cases

### For Climbers
- Track personal progression and max grades
- Discover new routes at local crags
- Share experiences and beta with community
- Earn rewards for documenting climbs
- Build verifiable climbing resume

### For Route Developers
- Document new routes for community
- Receive recognition for first ascents
- Get feedback through reviews and ratings
- Earn tokens for contributions

### For Climbing Areas
- Comprehensive route databases
- Community-driven quality ratings
- Grade consensus through reviews
- Historical ascent data

## Community Guidelines

### When Adding Routes
- Verify route doesn't already exist
- Use accurate grade information
- Include specific location details
- Specify protection type correctly

### When Logging Ascents
- Be honest about completion status
- Document conditions accurately
- Share helpful beta in notes
- Respect local climbing ethics

### When Writing Reviews
- Be constructive and helpful
- Rate grade accuracy honestly
- Share specific beta when useful
- Respect different climbing styles

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Support

For questions or support, please open an issue in the repository.

---

**Built with 🧗 for the climbing community on Stacks blockchain**
