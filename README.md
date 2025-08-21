 LearnEarn Smart Contract

A Clarity smart contract for the Stacks blockchain that enables educational institutions and educators to reward students with STX tokens for completing courses and achieving learning milestones.

 Overview

LearnEarn creates a decentralized educational rewards system where:
 Authorized educators can create courses with configurable STX rewards
 Students earn tokens upon successful course completion
 All achievements and rewards are transparently recorded onchain
 Contract administrators maintain oversight of the educator network

 Features

 🎓 Course Management
 Create courses with custom titles and reward amounts
 Set courses as active or inactive
 Track completion statistics and engagement metrics

 👨‍🏫 Educator Authorization
 Granular permission system for educator accounts
 Ownercontrolled authorization and revocation
 Prevent selfauthorization to maintain integrity

 🏆 Student Rewards
 STX token rewards for course completion
 Scorebased achievement tracking (0100 scale)
 Comprehensive student statistics and progress tracking
 Onetime reward claiming to prevent doublespending

 📊 Analytics & Transparency
 Realtime contract balance monitoring
 Total rewards distributed tracking
 Individual student performance analytics
 Course completion rates and educator metrics

 Smart Contract Architecture

 Data Structures

Courses
clarity
{
  educator: principal,
  title: (stringascii 100),
  rewardamount: uint,
  totalcompletions: uint,
  isactive: bool
}


Course Completions
clarity
{
  completiondate: uint,
  score: uint,
  rewardclaimed: bool
}


Student Statistics
clarity
{
  coursescompleted: uint,
  totalrewardsearned: uint,
  totalscore: uint
}


 Error Codes

 Code  Constant  Description 

 100  ERRNOTAUTHORIZED  Insufficient permissions for operation 
 101  ERRCOURSENOTFOUND  Course ID does not exist 
 102  ERRALREADYCOMPLETED  Student has already completed this course 
 103  ERRINSUFFICIENTFUNDS  Contract lacks sufficient STX balance 
 104  ERRINVALIDINPUT  Invalid input parameters provided 
 105  ERRTRANSFERFAILED  STX transfer operation failed 

 Public Functions

 Administrative Functions

 addeducator(educator: principal)
Authorizes a new educator account (owner only).

 removeeducator(educator: principal)
Revokes educator authorization (owner only).

 Course Management Functions

 createcourse(title: stringascii, rewardamount: uint)
Creates a new course with specified reward amount (authorized educators only).

 deactivatecourse(courseid: uint)
Deactivates an existing course (course creator only).

 completecourse(courseid: uint, student: principal, score: uint)
Records student course completion with score (course educator only).

 Student Functions

 claimreward(courseid: uint)
Claims STX reward for completed course (students only).

 fundcontract()
Allows anyone to fund the contract with STX tokens.

 ReadOnly Functions

 getcourse(courseid: uint)  Retrieve course information
 getcompletion(courseid: uint, student: principal)  Check completion status
 getstudentstats(student: principal)  Retrieve student analytics
 iseducatorauthorized(educator: principal)  Check educator authorization
 getcontractbalance()  View available STX rewards
 gettotalrewardsdistributed()  Total rewards paid out
 getcontractowner()  Contract owner address
 hascompletedcourse(courseid: uint, student: principal)  Simple completion check

 Deployment Instructions

 Prerequisites

 Clarinet(https://github.com/hirosystems/clarinet) installed
 Stacks wallet with STX for deployment
 Node.js and npm (for local development)

 Local Development

1. Clone the repository:
bash
git clone 
cd learnearncontract


2. Initialize Clarinet project:
bash
clarinet new learnearn
cd learnearn


3. Copy the contract to contracts/LearnEarn.clar

4. Validate the contract:
bash
clarinet check


5. Run local tests:
bash
clarinet test


 Deployment

 Testnet Deployment
bash
clarinet deploy testnet


 Mainnet Deployment
bash
clarinet deploy mainnet


 Usage Examples

 Setting Up the System

1. Deploy Contract: Deploy to desired network
2. Fund Contract: Send STX to contract address
3. Authorize Educators: Owner adds educator addresses
4. Create Courses: Educators set up courses with rewards

 Student Workflow

1. Complete Course: Educator marks student completion with score
2. Claim Reward: Student calls claimreward to receive STX
3. Track Progress: View statistics and achievements

 Sample Interactions

clarity
Owner authorizes educator
(contractcall? .LearnEarn addeducator 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

Educator creates course
(contractcall? .LearnEarn createcourse "Blockchain Fundamentals" u1000000)

Educator records completion
(contractcall? .LearnEarn completecourse u1 'SP1STUDENT123... u95)

Student claims reward
(contractcall? .LearnEarn claimreward u1)


 Security Considerations

 Access Controls
 Owneronly administrative functions
 Educator authorization required for course operations
 Studentspecific reward claiming

 Economic Security
 Prevents doubleclaiming of rewards
 Requires contract funding before reward distribution
 Tracks all token movements transparently

 Input Validation
 Score validation (0100 range)
 Course ID existence verification
 Principal address validation
 Prevention of selfcompletion exploits

 Gas Optimization

The contract is optimized for:
 Efficient data storage using maps
 Minimal computational complexity in public functions
 Batched operations where possible
 Readonly function design for frequent queries

 Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests for new functionality
4. Ensure clarinet check passes without warnings
5. Submit a pull request with detailed description

 License

This project is licensed under the MIT License. See LICENSE file for details.

 Support

For technical support or questions:
 Create an issue in the repository
 Join our community Discord
 Review the Clarity documentation



Disclaimer: This smart contract handles financial transactions. Please conduct thorough testing and security audits before mainnet deployment. The developers are not responsible for any loss of funds due to contract bugs or misuse.