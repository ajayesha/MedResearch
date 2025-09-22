# MedResearch Platform

A decentralized platform for supporting healthcare innovation and medical research, built on the Stacks blockchain. MedResearch enables transparent, secure funding of medical research studies through community donations and smart contract automation.

## 🏥 Overview

MedResearch revolutionizes medical research funding by creating a transparent, decentralized platform where:

- **Researchers** can initiate studies and set funding milestones
- **Donors** can contribute directly to research they believe in
- **Communities** can track funding progress and study outcomes
- **Smart contracts** ensure secure, automated fund distribution

## 🌟 Key Features

### For Researchers
- **Study Initiation**: Create detailed research proposals with funding goals
- **Milestone Management**: Set funding targets and research timelines
- **Grant Distribution**: Automated release of funds upon study completion
- **Recruitment Control**: Ability to halt donations when needed

### For Donors
- **Transparent Donations**: Track exactly where your funds go
- **Study Selection**: Choose specific research areas to support
- **Donation History**: Complete record of your research contributions
- **Community Impact**: See collective funding progress and statistics

### Platform Features
- **Facility Fee**: 1% platform fee to support infrastructure
- **Emergency Controls**: Director oversight for platform security
- **Study Statistics**: Real-time metrics on donor participation
- **Automated Compliance**: Smart contract enforcement of funding rules

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for donations and gas fees
- Basic understanding of blockchain transactions

### For Researchers

#### 1. Initiate a Research Study
```clarity
(initiate-research-study 
    "Cancer Immunotherapy Research"           ;; Study title (max 100 chars)
    "Novel CAR-T cell therapy for..."         ;; Abstract (max 500 chars)
    u1000000                                  ;; Funding milestone (1M microSTX)
    u52560                                    ;; Duration (~1 year in blocks)
)
```

**Parameters:**
- `study-title`: Brief, descriptive title of your research
- `research-abstract`: Detailed description of methodology and goals
- `funding-milestone`: Target funding amount in microSTX (1 STX = 1,000,000 microSTX)
- `research-duration`: Study duration in blocks (~10 min/block)

#### 2. Monitor Your Study
Check funding progress and donor statistics:
```clarity
(get-study-details study-id)      ;; Get complete study information
(get-study-statistics study-id)   ;; Get donor metrics
(get-study-donors study-id)       ;; Get list of contributors
```

#### 3. Release Research Grants
After study completion (when current block ≥ conclusion block):
```clarity
(release-research-grants study-id)
```

### For Donors

#### 1. Find Research to Support
Browse active studies and check their details:
```clarity
(get-study-details study-id)              ;; Get study information
(is-study-accepting-donations study-id)   ;; Check if donations are active
```

#### 2. Make a Donation
Support research with STX tokens:
```clarity
(donate-to-study study-id donation-amount)
```
- Donation amount in microSTX (1 STX = 1,000,000 microSTX)
- 1% facility fee automatically deducted
- Remaining 99% goes directly to research funding

#### 3. Track Your Impact
View your donation history and contributions:
```clarity
(get-donor-records your-principal)                    ;; Your complete donation history
(get-donor-contribution study-id your-principal)      ;; Your contribution to specific study
```

## 📊 Contract Functions Reference

### Read-Only Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `get-study-details` | Retrieve complete study information | `study-id: uint` |
| `get-donor-contribution` | Get donor's contribution to specific study | `study-id: uint, donor: principal` |
| `get-study-statistics` | Get study metrics (donors, median donation, etc.) | `study-id: uint` |
| `get-donor-records` | Get donor's complete contribution history | `donor: principal` |
| `get-study-donors` | Get list of all study contributors | `study-id: uint` |
| `get-facility-endowment` | Get platform's accumulated fees | None |
| `is-study-accepting-donations` | Check if study is actively fundraising | `study-id: uint` |
| `calculate-facility-fee` | Calculate 1% platform fee for amount | `amount: uint` |

### Public Functions

| Function | Description | Who Can Call |
|----------|-------------|--------------|
| `initiate-research-study` | Create new research study | Any researcher |
| `donate-to-study` | Contribute STX to research | Any donor |
| `release-research-grants` | Claim study funds (after completion) | Study investigator only |
| `halt-study-recruitment` | Stop accepting new donations | Study investigator only |
| `withdraw-facility-fees` | Withdraw platform fees | Platform director only |
| `emergency-terminate-study` | Emergency study shutdown | Platform director only |

## 🔒 Security & Governance

### Access Controls
- **Study Investigators**: Can only manage their own studies
- **Platform Director**: Can withdraw fees and handle emergencies
- **Donors**: Can contribute to any active study

### Safety Mechanisms
- **Funding Limits**: Studies cannot exceed their stated milestones
- **Time Limits**: Donations automatically close after study deadline
- **Emergency Controls**: Platform director can terminate problematic studies
- **Balance Checks**: All transfers verify sufficient wallet balances

### Fee Structure
- **Facility Fee**: 1% of all donations (100 basis points out of 10,000)
- **Network Fees**: Standard Stacks transaction fees apply
- **No Hidden Costs**: All fees calculated transparently

## 📈 Use Cases

### Medical Research Institutions
- Fund specific research projects
- Engage community supporters
- Maintain transparent funding records
- Access decentralized funding sources

### Individual Researchers
- Bootstrap early-stage research
- Build community around their work
- Demonstrate public support for grants
- Create funding diversity

### Philanthropists & Donors
- Support specific research areas
- Track research impact directly
- Participate in scientific advancement
- Build donation portfolio

### Research Communities
- Pool resources for shared goals
- Coordinate funding campaigns
- Track collective impact
- Support emerging researchers

## 🛠️ Development & Integration

### Contract Deployment
The contract can be deployed to Stacks mainnet or testnet using standard deployment tools.

### Integration Examples

#### Web3 Frontend Integration
```javascript
// Example using @stacks/transactions
import { makeContractCall } from '@stacks/transactions';

const donateToStudy = await makeContractCall({
    contractAddress: 'SP2...',
    contractName: 'medresearch',
    functionName: 'donate-to-study',
    functionArgs: [uintCV(studyId), uintCV(donationAmount)],
    senderKey: privateKey,
    network: network
});
```

#### Mobile App Integration
Use Stacks mobile SDKs to integrate donation functionality directly into healthcare apps.

## 🤝 Contributing

We welcome contributions to improve MedResearch! Areas for enhancement:

- **Frontend Development**: Build user-friendly interfaces
- **Mobile Apps**: Create native mobile experiences  
- **Analytics**: Develop funding analytics and reporting
- **Integrations**: Connect with existing research platforms
- **Documentation**: Improve guides and tutorials

## 📋 Roadmap

### Phase 1 (Current)
- ✅ Core funding smart contract
- ✅ Basic study management
- ✅ Donation tracking

### Phase 2 (Planned)
- 🔄 Web interface for researchers and donors
- 🔄 Study discovery and search
- 🔄 Enhanced analytics dashboard

### Phase 3 (Future)
- 📅 Integration with research institutions
- 📅 Multi-token support (other cryptocurrencies)
- 📅 Governance token for platform decisions
- 📅 Research outcome tracking

## ⚠️ Important Considerations

### For Researchers
- **Funding Goals**: Set realistic milestones based on actual research needs
- **Timeline Planning**: Account for blockchain confirmation times
- **Community Building**: Engage donors through updates and transparency
- **Regulatory Compliance**: Ensure your research meets all legal requirements

### For Donors
- **Due Diligence**: Research studies before donating
- **Risk Awareness**: Understand that research may not always succeed
- **Tax Implications**: Consult tax professionals about crypto donations
- **Long-term Perspective**: Medical research takes time to show results

### Platform Limitations
- **No Refunds**: Donations are final once confirmed
- **Study Control**: Investigators control study parameters
- **Network Dependency**: Relies on Stacks blockchain availability
- **Gas Costs**: Transaction fees apply to all operations

## 📞 Support & Community

- **Documentation**: [Link to expanded docs]
- **Community Forum**: [Link to community discussions]
- **Developer Support**: [Link to technical support]
- **Security Issues**: [Responsible disclosure process]
