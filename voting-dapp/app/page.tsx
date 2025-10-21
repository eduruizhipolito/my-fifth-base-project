'use client';

import { useState, useEffect } from 'react';
import { useAccount } from 'wagmi';
import { useVotingContract, useProposal, useContractEvents } from '@/hooks/useVotingContract';
import { WalletConnect } from '@/components/WalletConnect';
import { ProposalCard } from '@/components/ProposalCard';
import { CreateProposalForm } from '@/components/CreateProposalForm';
import { AdminPanel } from '@/components/AdminPanel';
import { Vote, Sparkles, Activity } from 'lucide-react';

export default function Home() {
  const { address, isConnected } = useAccount();
  const { proposalCount, refetchCount } = useVotingContract();
  const [proposals, setProposals] = useState<number[]>([]);
  const [filter, setFilter] = useState<'all' | 'active' | 'closed'>('all');

  // Listen to contract events and refresh
  useContractEvents(() => {
    refetchCount();
  });

  useEffect(() => {
    if (proposalCount !== undefined) {
      const count = Number(proposalCount);
      setProposals(Array.from({ length: count }, (_, i) => count - 1 - i));
    }
  }, [proposalCount]);

  const handleProposalUpdate = () => {
    refetchCount();
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-gray-950 via-black to-gray-900">
      {/* Header */}
      <header className="border-b border-gray-800 bg-black/50 backdrop-blur-xl sticky top-0 z-50">
        <div className="container mx-auto px-4 py-4">
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="bg-gradient-to-r from-blue-600 to-purple-600 p-3 rounded-2xl shadow-lg">
                <Vote className="w-6 h-6 text-white" />
              </div>
              <div>
                <h1 className="text-2xl font-bold bg-gradient-to-r from-blue-400 to-purple-400 bg-clip-text text-transparent">
                  Voting DApp
                </h1>
                <p className="text-sm text-gray-400">Decentralized Governance</p>
              </div>
            </div>
            <WalletConnect />
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="container mx-auto px-4 py-8">
        {!isConnected ? (
          <div className="flex flex-col items-center justify-center min-h-[60vh] text-center">
            <div className="bg-gradient-to-br from-gray-900 to-gray-800 border border-gray-700 rounded-3xl p-12 max-w-md shadow-2xl">
              <Sparkles className="w-16 h-16 text-blue-400 mx-auto mb-6" />
              <h2 className="text-3xl font-bold text-white mb-4">
                Welcome to Voting DApp
              </h2>
              <p className="text-gray-400 mb-8">
                Connect your wallet to participate in decentralized governance
              </p>
              <div className="flex justify-center">
                <WalletConnect />
              </div>
            </div>
          </div>
        ) : (
          <div className="space-y-8">
            {/* Stats */}
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              <div className="bg-gradient-to-br from-blue-900/20 to-blue-800/20 border border-blue-500/30 rounded-2xl p-6">
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-gray-400 text-sm font-semibold mb-1">Total Proposals</p>
                    <p className="text-3xl font-bold text-white">{proposalCount?.toString() || '0'}</p>
                  </div>
                  <Vote className="w-12 h-12 text-blue-400 opacity-50" />
                </div>
              </div>

              <div className="bg-gradient-to-br from-green-900/20 to-emerald-800/20 border border-green-500/30 rounded-2xl p-6">
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-gray-400 text-sm font-semibold mb-1">Your Address</p>
                    <p className="text-sm font-mono text-white truncate max-w-[200px]">
                      {address}
                    </p>
                  </div>
                  <Activity className="w-12 h-12 text-green-400 opacity-50" />
                </div>
              </div>

              <div className="bg-gradient-to-br from-purple-900/20 to-indigo-800/20 border border-purple-500/30 rounded-2xl p-6">
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-gray-400 text-sm font-semibold mb-1">Network</p>
                    <p className="text-xl font-bold text-white">Base Sepolia</p>
                  </div>
                  <Sparkles className="w-12 h-12 text-purple-400 opacity-50" />
                </div>
              </div>
            </div>

            {/* Admin Panel */}
            <AdminPanel />

            {/* Create Proposal */}
            <CreateProposalForm onSuccess={handleProposalUpdate} />

            {/* Filter Tabs */}
            <div className="flex gap-2 bg-gray-900/50 p-2 rounded-2xl border border-gray-800 w-fit">
              <button
                onClick={() => setFilter('all')}
                className={`px-6 py-2 rounded-xl font-semibold transition-all ${
                  filter === 'all'
                    ? 'bg-gradient-to-r from-blue-600 to-purple-600 text-white shadow-lg'
                    : 'text-gray-400 hover:text-white'
                }`}
              >
                All
              </button>
              <button
                onClick={() => setFilter('active')}
                className={`px-6 py-2 rounded-xl font-semibold transition-all ${
                  filter === 'active'
                    ? 'bg-gradient-to-r from-green-600 to-emerald-600 text-white shadow-lg'
                    : 'text-gray-400 hover:text-white'
                }`}
              >
                Active
              </button>
              <button
                onClick={() => setFilter('closed')}
                className={`px-6 py-2 rounded-xl font-semibold transition-all ${
                  filter === 'closed'
                    ? 'bg-gradient-to-r from-gray-600 to-gray-700 text-white shadow-lg'
                    : 'text-gray-400 hover:text-white'
                }`}
              >
                Closed
              </button>
            </div>

            {/* Proposals List */}
            <div className="space-y-6">
              <h2 className="text-2xl font-bold text-white flex items-center gap-2">
                <Vote className="w-6 h-6 text-blue-400" />
                Proposals
              </h2>

              {proposals.length === 0 ? (
                <div className="bg-gradient-to-br from-gray-900 to-gray-800 border border-gray-700 rounded-2xl p-12 text-center">
                  <Vote className="w-16 h-16 text-gray-600 mx-auto mb-4" />
                  <p className="text-gray-400 text-lg">No proposals yet</p>
                  <p className="text-gray-500 text-sm mt-2">Be the first to create one!</p>
                </div>
              ) : (
                <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
                  {proposals.map((id) => (
                    <ProposalItem
                      key={id}
                      proposalId={id}
                      filter={filter}
                      onUpdate={handleProposalUpdate}
                    />
                  ))}
                </div>
              )}
            </div>
          </div>
        )}
      </main>

      {/* Footer */}
      <footer className="border-t border-gray-800 bg-black/50 backdrop-blur-xl mt-16">
        <div className="container mx-auto px-4 py-6 text-center text-gray-400">
          <p>Built with ❤️ on Base Sepolia</p>
        </div>
      </footer>
    </div>
  );
}

function ProposalItem({
  proposalId,
  filter,
  onUpdate,
}: {
  proposalId: number;
  filter: string;
  onUpdate: () => void;
}) {
  const { proposal } = useProposal(proposalId);

  if (!proposal) return null;

  if (filter === 'active' && !proposal.active) return null;
  if (filter === 'closed' && proposal.active) return null;

  return <ProposalCard proposal={proposal} onUpdate={onUpdate} />;
}
