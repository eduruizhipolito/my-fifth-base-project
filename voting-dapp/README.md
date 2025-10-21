# 🗳️ Voting DApp - Decentralized Governance Platform

A full-featured, modern decentralized voting platform built on **Base Sepolia** using the latest **Base OnchainKit**, **Wagmi**, and **Next.js 15**.

## ✨ Features

### 🔐 Wallet Integration
- **Base Smart Wallet** support via OnchainKit
- **MetaMask** integration
- Automatic wallet detection and context switching
- Beautiful wallet UI with identity information

### 📊 Proposal Management
- Create proposals with custom durations
- Vote Yes/No on active proposals
- Real-time vote counting with progress bars
- Automatic proposal closing when voting ends
- Filter proposals (All/Active/Closed)

### 👑 Admin Features
- Owner-only admin panel
- Approve/remove proposers
- Full access control management

### 🎨 Modern UI/UX
- Futuristic design with gradients and glassmorphism
- Fully responsive (mobile, tablet, desktop)
- Smooth animations and transitions
- Real-time event updates
- Toast notifications for all actions
- Dark mode optimized

### 📡 Real-time Updates
- Live contract event listening
- Automatic UI refresh on blockchain events
- WebSocket-based updates

## 🚀 Getting Started

### Prerequisites
- Node.js 18+ installed
- A wallet (Coinbase Wallet or MetaMask)
- Base Sepolia testnet ETH

### Installation

1. **Clone and navigate to the project:**
```bash
cd voting-dapp
```

2. **Install dependencies:**
```bash
npm install
```

3. **Create `.env.local` file:**
```bash
# Copy this content to .env.local
NEXT_PUBLIC_ONCHAINKIT_API_KEY=your_api_key_here
NEXT_PUBLIC_CONTRACT_ADDRESS=your_deployed_contract_address
```

**Get your OnchainKit API Key:**
- Visit [Coinbase Developer Platform](https://portal.cdp.coinbase.com/)
- Create a new project
- Copy your API key

**Contract Address:**
- Use your deployed VotingContract address on Base Sepolia

4. **Run the development server:**
```bash
npm run dev
```

5. **Open your browser:**
Navigate to [http://localhost:3000](http://localhost:3000)

## 📁 Project Structure

```
voting-dapp/
├── app/
│   ├── layout.tsx          # Root layout with providers
│   ├── page.tsx             # Main application page
│   └── globals.css          # Global styles
├── components/
│   ├── providers/
│   │   └── Providers.tsx    # Wagmi + OnchainKit providers
│   ├── WalletConnect.tsx    # Wallet connection UI
│   ├── ProposalCard.tsx     # Individual proposal display
│   ├── CreateProposalForm.tsx # Proposal creation form
│   └── AdminPanel.tsx       # Admin controls
├── hooks/
│   └── useVotingContract.ts # Contract interaction hooks
├── lib/
│   ├── contract.ts          # Contract ABI and address
│   └── wagmi.ts             # Wagmi configuration
└── README.md
```

## 🎯 How to Use

### For Voters
1. **Connect Wallet** - Click "Connect Wallet" and choose Base Wallet or MetaMask
2. **Browse Proposals** - View all active and closed proposals
3. **Vote** - Click "Vote Yes" or "Vote No" on active proposals
4. **Track Results** - See real-time vote counts and percentages

### For Proposers
1. **Get Approved** - Ask the contract owner to approve your address
2. **Create Proposal** - Fill in description and duration (in days)
3. **Submit** - Your proposal will appear immediately

### For Owners
1. **Access Admin Panel** - Automatically visible if you're the owner
2. **Approve Proposers** - Enter address and click "Approve"
3. **Remove Proposers** - Enter address and click "Remove"

## 🔧 Smart Contract Functions

### Read Functions
- `getProposalCount()` - Get total number of proposals
- `getProposal(id)` - Get proposal details
- `hasVoted(id, address)` - Check if address has voted
- `isApprovedProposer(address)` - Check proposer status
- `owner()` - Get contract owner

### Write Functions
- `createProposal(description, duration)` - Create new proposal
- `vote(proposalId, support)` - Cast vote
- `closeProposal(proposalId)` - Close expired proposal
- `approveProposer(address)` - Approve proposer (owner only)
- `removeProposer(address)` - Remove proposer (owner only)

## 🎨 Design Features

- **Gradient Backgrounds** - Blue to purple gradients throughout
- **Glassmorphism** - Frosted glass effect on cards
- **Smooth Animations** - Hover effects and transitions
- **Responsive Grid** - Adapts to all screen sizes
- **Icon System** - Lucide React icons
- **Toast Notifications** - Sonner for user feedback

## 🛠️ Tech Stack

- **Framework:** Next.js 15 (App Router)
- **Styling:** Tailwind CSS 3
- **Blockchain:** Base Sepolia (Ethereum L2)
- **Wallet:** OnchainKit + Wagmi
- **Smart Contracts:** Solidity
- **Icons:** Lucide React
- **Notifications:** Sonner
- **TypeScript:** Full type safety

## 📝 Environment Variables

```env
# Required
NEXT_PUBLIC_ONCHAINKIT_API_KEY=     # Your OnchainKit API key
NEXT_PUBLIC_CONTRACT_ADDRESS=       # Deployed contract address (0x...)
```

## 🔗 Useful Links

- [Base Documentation](https://docs.base.org)
- [OnchainKit Docs](https://onchainkit.xyz)
- [Wagmi Documentation](https://wagmi.sh)
- [Base Sepolia Faucet](https://www.coinbase.com/faucets/base-ethereum-sepolia-faucet)

## 🐛 Troubleshooting

### Wallet won't connect
- Make sure you're on Base Sepolia network
- Check that your wallet extension is installed and unlocked

### Transactions failing
- Ensure you have enough Base Sepolia ETH for gas
- Check that you're approved as a proposer (for creating proposals)
- Verify the proposal is still active (for voting)

### Contract not loading
- Verify `NEXT_PUBLIC_CONTRACT_ADDRESS` is set correctly
- Ensure the contract is deployed on Base Sepolia
- Check browser console for errors

## 📄 License

MIT

## 🤝 Contributing

Contributions welcome! Feel free to open issues or submit PRs.

---

Built with ❤️ on Base
