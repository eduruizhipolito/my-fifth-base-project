'use client';

import { useState } from 'react';
import { useAccount } from 'wagmi';
import { useVotingContract } from '@/hooks/useVotingContract';
import { Shield, UserPlus, UserMinus } from 'lucide-react';
import { toast } from 'sonner';

export function AdminPanel() {
  const { address } = useAccount();
  const { owner, approveProposer, removeProposer } = useVotingContract();
  
  const [proposerAddress, setProposerAddress] = useState('');
  const [isProcessing, setIsProcessing] = useState(false);

  const isOwner = address && owner && address.toLowerCase() === owner.toLowerCase();

  const handleApprove = async () => {
    if (!proposerAddress || !proposerAddress.startsWith('0x')) {
      toast.error('Please enter a valid address');
      return;
    }

    setIsProcessing(true);
    try {
      await approveProposer(proposerAddress as `0x${string}`);
      toast.success('Proposer approved successfully!');
      setProposerAddress('');
    } catch (error: any) {
      console.error('Approve error:', error);
      toast.error(error?.message || 'Failed to approve proposer');
    } finally {
      setIsProcessing(false);
    }
  };

  const handleRemove = async () => {
    if (!proposerAddress || !proposerAddress.startsWith('0x')) {
      toast.error('Please enter a valid address');
      return;
    }

    setIsProcessing(true);
    try {
      await removeProposer(proposerAddress as `0x${string}`);
      toast.success('Proposer removed successfully!');
      setProposerAddress('');
    } catch (error: any) {
      console.error('Remove error:', error);
      toast.error(error?.message || 'Failed to remove proposer');
    } finally {
      setIsProcessing(false);
    }
  };

  if (!address) {
    return null;
  }

  if (!isOwner) {
    return null;
  }

  return (
    <div className="bg-gradient-to-br from-purple-900/20 to-indigo-900/20 border border-purple-500/30 rounded-2xl p-6 shadow-xl">
      <div className="flex items-center gap-3 mb-6">
        <Shield className="w-6 h-6 text-purple-400" />
        <h3 className="text-2xl font-bold text-white">Admin Panel</h3>
        <span className="px-3 py-1 bg-purple-500/20 text-purple-400 rounded-full text-xs font-semibold">
          Owner Only
        </span>
      </div>

      <div className="space-y-4">
        <div>
          <label htmlFor="proposerAddress" className="block text-sm font-semibold text-gray-300 mb-2">
            Proposer Address
          </label>
          <input
            id="proposerAddress"
            type="text"
            value={proposerAddress}
            onChange={(e) => setProposerAddress(e.target.value)}
            placeholder="0x..."
            className="w-full bg-gray-800 border border-gray-700 rounded-xl px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-purple-500 focus:border-transparent transition-all font-mono text-sm"
            disabled={isProcessing}
          />
        </div>

        <div className="flex gap-3">
          <button
            onClick={handleApprove}
            disabled={isProcessing || !proposerAddress}
            className="flex-1 bg-gradient-to-r from-green-600 to-emerald-600 hover:from-green-700 hover:to-emerald-700 text-white font-semibold py-3 px-4 rounded-xl transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-2 shadow-lg hover:shadow-xl"
          >
            <UserPlus className="w-5 h-5" />
            Approve
          </button>
          <button
            onClick={handleRemove}
            disabled={isProcessing || !proposerAddress}
            className="flex-1 bg-gradient-to-r from-red-600 to-rose-600 hover:from-red-700 hover:to-rose-700 text-white font-semibold py-3 px-4 rounded-xl transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-2 shadow-lg hover:shadow-xl"
          >
            <UserMinus className="w-5 h-5" />
            Remove
          </button>
        </div>
      </div>
    </div>
  );
}
