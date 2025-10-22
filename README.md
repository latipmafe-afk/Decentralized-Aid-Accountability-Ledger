# 🏛️ Decentralized Aid Accountability Ledger

A comprehensive blockchain-based platform for transparent humanitarian aid management. This enhanced smart contract provides end-to-end tracking of organizations, projects, donations, disbursements, milestones, and audits.

## 🚀 Enhanced Features

- **🏢 Organization Management**: Register and verify humanitarian organizations
- **📊 Project Lifecycle**: Complete project management with milestones
- **💰 Donation Tracking**: Transparent donation management with donor profiles
- **📋 Milestone System**: Track project progress through defined milestones
- **💸 Fund Disbursement**: Controlled fund distribution with receipt tracking
- **🔍 Audit System**: Regular audits with findings and recommendations
- **📈 Reputation System**: Organization and donor reputation scoring
- **🎯 Impact Metrics**: Project efficiency and success rate analytics

## 📊 Core Components

### Organizations
Humanitarian organizations can:
- Register with verification requirements
- Get verified by contract administrators
- Create and manage multiple projects
- Build reputation through successful project delivery
- Track total funds received and project count

### Projects
Projects include:
- Target fundraising amounts
- Completion deadlines
- Beneficiary counts and locations
- Milestone-based progress tracking
- Real-time funding and disbursement status

### Donations
Donor features:
- Anonymous or public donation options
- Donor profile with reputation scoring
- Portfolio tracking across multiple projects
- Donation history and impact metrics

### Milestones & Disbursements
- Milestone-based fund release
- Evidence-backed milestone completion
- Controlled disbursement with receipt tracking
- Purpose-specific fund allocation

## 🔧 Contract Functions

### Organization Functions

#### `register-organization`
Register a new humanitarian organization.
```clarity
(register-organization name registration-number description)
```
- **name**: Organization name (max 256 chars)
- **registration-number**: Official registration ID (max 128 chars)
- **description**: Organization mission and details (max 512 chars)

#### `verify-organization`
Verify an organization (contract owner only).
```clarity
(verify-organization org-id)
```

### Project Functions

#### `create-project`
Create a new aid project.
```clarity
(create-project org-id name description target-amount completion-deadline beneficiaries-count location)
```
- **org-id**: Organization ID
- **name**: Project name
- **description**: Project details
- **target-amount**: Fundraising target (1,000-100,000,000 µSTX)
- **completion-deadline**: Project deadline (block height)
- **beneficiaries-count**: Number of beneficiaries
- **location**: Project location

#### `donate-to-project`
Donate to an active project.
```clarity
(donate-to-project project-id amount anonymous)
```
- **project-id**: Target project ID
- **amount**: Donation amount
- **anonymous**: Whether to hide donor identity

### Milestone Functions

#### `create-milestone`
Define project milestones.
```clarity
(create-milestone project-id milestone-id description target-amount deadline)
```

#### `complete-milestone`
Mark milestone as completed with evidence.
```clarity
(complete-milestone project-id milestone-id evidence-hash)
```

### Disbursement Functions

#### `disburse-funds`
Disburse funds for completed milestones.
```clarity
(disburse-funds project-id amount recipient purpose milestone-id receipt-hash)
```

### Audit Functions

#### `conduct-audit`
Conduct project audits (contract owner only).
```clarity
(conduct-audit project-id audit-type findings recommendation audit-status)
```

### Query Functions

#### `get-platform-stats`
Retrieve overall platform statistics.

#### `calculate-project-efficiency`
Calculate project fund utilization efficiency.

#### `get-organization-reputation`
Get organization reputation score.

## 🛠️ Usage Examples

### Registering an Organization
```bash
clarinet console
(contract-call? .accountability-tracker register-organization 
  "Global Relief Foundation"
  "REG-12345-NGO"
  "Providing emergency aid and disaster relief worldwide")
```

### Creating a Project
```bash
(contract-call? .accountability-tracker create-project 
  u1
  "Hurricane Relief 2024"
  "Emergency shelter and food for hurricane victims"
  u5000000
  u150000
  u500
  "Caribbean Islands")
```

### Making a Donation
```bash
(contract-call? .accountability-tracker donate-to-project u1 u10000 false)
```

### Creating a Milestone
```bash
(contract-call? .accountability-tracker create-milestone 
  u1
  u1
  "Emergency shelter setup completed"
  u2000000
  u145000)
```

### Disbursing Funds
```bash
(contract-call? .accountability-tracker disburse-funds 
  u1
  u500000
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
  "Shelter materials procurement"
  u1
  "receipt123hash456")
```

## 🔧 Development Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet)
- Node.js (for testing)

### Installation
```bash
git clone <repository>
cd Decentralized-Aid-Accountability-Ledger
clarinet check
```

### Testing
```bash
npm install
npm test
```

## 📖 Contract Details

- **Contract Name**: `accountability-tracker`
- **Network**: Stacks Blockchain
- **Language**: Clarity
- **Audit Duration**: 5000 blocks (~35 days)
- **Min Donation**: 1,000 µSTX
- **Max Donation**: 100,000,000 µSTX
- **Lines of Code**: 504

## 🛡️ Security Features

- ✅ Organization verification system
- ✅ Role-based access control
- ✅ Milestone-based fund release
- ✅ Audit trail for all transactions
- ✅ Receipt verification for disbursements
- ✅ Project suspension capabilities
- ✅ Reputation-based trust system

## 📊 Status System

### Project Status
- **0 - Pending**: Newly created project
- **1 - Active**: Accepting donations and disbursing funds
- **2 - Completed**: Successfully finished project
- **3 - Suspended**: Temporarily halted due to issues

### Audit Status
- **0 - Pending**: Audit scheduled but not conducted
- **1 - Passed**: Audit completed successfully
- **2 - Failed**: Audit identified issues requiring attention

## 🤔 How It Works

### Complete Lifecycle
1. **🏢 Organization Registration**: NGOs register and get verified
2. **📊 Project Creation**: Verified organizations create aid projects
3. **💰 Fundraising**: Donors contribute to projects with full transparency
4. **📋 Milestone Tracking**: Projects progress through defined milestones
5. **💸 Fund Disbursement**: Funds released based on milestone completion
6. **🔍 Regular Audits**: Periodic audits ensure accountability
7. **📈 Impact Measurement**: Track and report project success metrics

### Transparency Mechanisms
- All transactions recorded immutably on blockchain
- Public access to project progress and financials
- Donor anonymity options while maintaining transparency
- Evidence-based milestone completion
- Audit findings and recommendations publicly available

### Reputation System
- Organizations build reputation through successful project delivery
- Donors gain reputation through consistent charitable giving
- Reputation scores influence trust and project visibility
- Performance metrics tracked for continuous improvement

## 📊 Analytics & Metrics

Track comprehensive metrics:
- Total organizations and verification status
- Project success rates and completion times
- Fund utilization efficiency ratios
- Donor engagement and retention rates
- Geographic impact distribution
- Audit findings and compliance rates
- Milestone achievement timelines

## 🌍 Impact Features

- **Geographic Tracking**: Projects tagged with locations
- **Beneficiary Counting**: Track number of people helped
- **Efficiency Metrics**: Calculate cost per beneficiary
- **Timeline Analysis**: Monitor project completion rates
- **Transparency Scores**: Rate organizations on openness

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests: `clarinet check`
5. Submit a pull request

## 📄 License

This project is open source. See LICENSE file for details.

## 🆘 Support

For questions or issues:
- Create an issue on GitHub
- Join our community discussions
- Check the documentation

---

*Revolutionizing humanitarian aid through blockchain transparency and accountability* 🌍💪
