# 🚀 Quick Setup Guide

## Step 1: Create `.env.local` File

Create a file named `.env.local` in the root of the `voting-dapp` directory with the following content:

```env
NEXT_PUBLIC_ONCHAINKIT_API_KEY=your_api_key_here
NEXT_PUBLIC_CONTRACT_ADDRESS=your_contract_address_here
```

## Step 2: Get Your OnchainKit API Key

1. Visit [Coinbase Developer Platform](https://portal.cdp.coinbase.com/)
2. Sign in with your Coinbase account
3. Create a new project
4. Copy your API key
5. Paste it in `.env.local` as `NEXT_PUBLIC_ONCHAINKIT_API_KEY`

## Step 3: Add Your Contract Address

1. Copy your deployed VotingContract address from Base Sepolia
2. Paste it in `.env.local` as `NEXT_PUBLIC_CONTRACT_ADDRESS`
3. Make sure it starts with `0x`

Example:
```env
NEXT_PUBLIC_ONCHAINKIT_API_KEY=abc123def456
NEXT_PUBLIC_CONTRACT_ADDRESS=0x1234567890abcdef1234567890abcdef12345678
```

## Step 4: Run the Application

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000) in your browser.

## Step 5: Connect Your Wallet

1. Click "Connect Wallet" in the top right
2. Choose either:
   - **Coinbase Wallet** (Base Smart Wallet)
   - **MetaMask**
3. Make sure you're on **Base Sepolia** network
4. Approve the connection

## Step 6: Get Test ETH

If you need Base Sepolia ETH for gas:
1. Visit [Base Sepolia Faucet](https://www.coinbase.com/faucets/base-ethereum-sepolia-faucet)
2. Enter your wallet address
3. Request test ETH

## Step 7: Start Using the DApp!

### As a Voter:
- Browse proposals
- Vote Yes/No on active proposals
- Track results in real-time

### As a Proposer (need approval first):
- Ask the contract owner to approve your address
- Create new proposals
- Set duration in days

### As the Owner:
- Admin panel appears automatically
- Approve/remove proposers
- Manage access control

## 🎉 You're All Set!

The application features:
- ✅ Real-time updates
- ✅ Beautiful UI with animations
- ✅ Full mobile responsiveness
- ✅ Toast notifications
- ✅ Event listening
- ✅ Automatic wallet detection

## 🆘 Need Help?

Check the main [README.md](./README.md) for:
- Detailed documentation
- Troubleshooting guide
- Project structure
- Tech stack info

---

**Happy Voting! 🗳️**
