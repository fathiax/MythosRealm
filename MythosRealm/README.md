# MythosRealm Smart Contract

## Ancient Legends Meet Blockchain Technology

MythosRealm is a decentralized quest platform where seekers uncover sacred prophecies, solve ancient riddles, and claim legendary STX treasures from the temple vault.

##  Overview

In MythosRealm, legend keepers inscribe mythical challenges with cryptic riddles. Brave seekers embark on quests by submitting their prophecies, paying essence to join. When the ritual time concludes, prophecies are judged against the true answer, and victorious heroes claim their share of the legendary treasure vault.

##  Core Features

### For Legend Keepers
- **Inscribe Legends**: Create mythical challenges with ancient riddles and hidden prophecies
- **Set Ritual Duration**: Define how long seekers have to submit their answers
- **Automated Sealing**: Legends automatically seal when the ritual time expires

### For Seekers
- **Embark on Quests**: Join active legends by submitting your prophecy
- **Build Victory Chains**: Track consecutive successful quests
- **Claim Treasures**: Victorious heroes earn their share of the treasure vault

### Statistics Tracking
- Legends attempted and conquered
- Total treasures claimed
- Current victory chain and greatest chain achieved
- Champion status across the realm

## 🔧 Key Functions

### Quest Management
- `inscribe-mythical-legend` - Create a new legendary challenge
- `embark-on-quest` - Submit your prophecy to an active legend
- `seal-mythical-legend` - Close submissions when ritual time expires
- `judge-prophecy` - Verify if a seeker's prophecy matches the truth
- `claim-legendary-treasure` - Victorious heroes collect their rewards

### Oracle Powers
- `set-essence-cost` - Adjust the essence required to participate
- `emergency-seal-legend` - Manually seal and resolve a legend
- `withdraw-temple-vault` - Access accumulated temple reserves

##  Economics

- **Essence Cost**: 1 STX per quest participation (configurable)
- **Treasure Distribution**: 50% of the vault divided among victorious heroes
- **Temple Vault**: Accumulates essence from all participants

##  Read-Only Functions

Check quest status and statistics:
- `get-mythical-legend` - View legend details
- `get-legend-scroll` - Public legend information
- `get-seeker-prophecy` - Check a seeker's submission
- `get-mythical-seeker` - View seeker statistics
- `is-legend-active` - Check if a legend accepts prophecies
- `can-claim-treasure` - Verify eligibility to claim rewards

##  Getting Started

1. **Create a Legend**: Call `inscribe-mythical-legend` with your riddle and answer
2. **Seekers Join**: Participants call `embark-on-quest` with their prophecies
3. **Seal & Judge**: After ritual duration, seal the legend and judge prophecies
4. **Claim Rewards**: Victorious heroes call `claim-legendary-treasure`

##  Security Features

- Automatic validation of legend timing
- Prevention of duplicate quest attempts
- Secure treasure distribution logic
- Emergency oracle controls for edge cases

##  Legend Lifecycle

```
INSCRIBED → ACTIVE → SEALED → RESOLVED → TREASURES CLAIMED
```

Each phase ensures fair participation and reward distribution across the mythical realm.

---

**Enter the realm. Solve the riddles. Claim your legend.**