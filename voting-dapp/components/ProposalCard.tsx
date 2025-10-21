'use client';

import { useState } from 'react';
import { useAccount } from 'wagmi';
import { Proposal, useHasVoted, useVotingContract } from '@/hooks/useVotingContract';
import { CheckCircle, XCircle, Clock, TrendingUp, TrendingDown } from 'lucide-react';
import { toast } from 'sonner';

interface ProposalCardProps {
  proposal: Proposal;
  onUpdate: () => void;
}

export function ProposalCard({ proposal, onUpdate }: ProposalCardProps) {
  const { address } = useAccount();
  const { vote, closeProposal } = useVotingContract();
  const hasVoted = useHasVoted(proposal.id, address);
  const [isVoting, setIsVoting] = useState(false);
  const [isClosing, setIsClosing] = useState(false);

  const totalVotes = Number(proposal.yesVotes) + Number(proposal.noVotes);
  const yesPercentage = totalVotes > 0 ? (Number(proposal.yesVotes) / totalVotes) * 100 : 0;
  const noPercentage = totalVotes > 0 ? (Number(proposal.noVotes) / totalVotes) * 100 : 0;

  const timeRemaining = Number(proposal.endTime) * 1000 - Date.now();
  const isExpired = timeRemaining <= 0;
  const canClose = isExpired && proposal.active;

  const formatTimeRemaining = () => {
    if (timeRemaining <= 0) return 'Voting ended';
    const days = Math.floor(timeRemaining / (1000 * 60 * 60 * 24));
    const hours = Math.floor((timeRemaining % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
    const minutes = Math.floor((timeRemaining % (1000 * 60 * 60)) / (1000 * 60));

    if (days > 0) return `${days}d ${hours}h remaining`;
    if (hours > 0) return `${hours}h ${minutes}m remaining`;
    return `${minutes}m remaining`;
  };

  const handleVote = async (support: boolean) => {
    if (!address) {
      toast.error('Please connect your wallet');
      return;
    }

    setIsVoting(true);
    try {
      await vote(BigInt(proposal.id), support);
      toast.success(`Voted ${support ? 'Yes' : 'No'} successfully!`);
      onUpdate();
    } catch (error: any) {
      console.error('Vote error:', error);
      toast.error(error?.message || 'Failed to vote');
    } finally {
      setIsVoting(false);
    }
  };

  const handleClose = async () => {
    if (!address) {
      toast.error('Please connect your wallet');
      return;
    }

    setIsClosing(true);
    try {
      await closeProposal(BigInt(proposal.id));
      toast.success('Proposal closed successfully!');
      onUpdate();
    } catch (error: any) {
      console.error('Close error:', error);
      toast.error(error?.message || 'Failed to close proposal');
    } finally {
      setIsClosing(false);
    }
  };

  return (
    <div className="bg-gradient-to-br from-gray-900 to-gray-800 border border-gray-700 rounded-2xl p-6 shadow-xl hover:shadow-2xl transition-all duration-300 hover:scale-[1.02]">
      {/* Header */}
      <div className="flex items-start justify-between mb-4">
        <div className="flex-1">
          <div className="flex items-center gap-2 mb-2">
            <span className="text-sm font-mono text-gray-400">#{proposal.id}</span>
            {proposal.active ? (
              <span className="px-3 py-1 bg-green-500/20 text-green-400 rounded-full text-xs font-semibold flex items-center gap-1">
                <div className="w-2 h-2 bg-green-400 rounded-full animate-pulse" />
                Active
              </span>
            ) : (
              <span className={`px-3 py-1 rounded-full text-xs font-semibold ${
                proposal.approved
                  ? 'bg-blue-500/20 text-blue-400'
                  : 'bg-red-500/20 text-red-400'
              }`}>
                {proposal.approved ? 'Approved' : 'Rejected'}
              </span>
            )}
          </div>
          <h3 className="text-xl font-bold text-white mb-2">{proposal.description}</h3>
        </div>
      </div>

      {/* Time Remaining */}
      <div className="flex items-center gap-2 mb-4 text-gray-400">
        <Clock className="w-4 h-4" />
        <span className="text-sm">{formatTimeRemaining()}</span>
      </div>

      {/* Vote Stats */}
      <div className="space-y-3 mb-6">
        <div>
          <div className="flex justify-between text-sm mb-1">
            <span className="text-green-400 flex items-center gap-1">
              <TrendingUp className="w-4 h-4" />
              Yes: {proposal.yesVotes.toString()}
            </span>
            <span className="text-green-400 font-semibold">{yesPercentage.toFixed(1)}%</span>
          </div>
          <div className="h-2 bg-gray-700 rounded-full overflow-hidden">
            <div
              className="h-full bg-gradient-to-r from-green-500 to-emerald-400 transition-all duration-500"
              style={{ width: `${yesPercentage}%` }}
            />
          </div>
        </div>

        <div>
          <div className="flex justify-between text-sm mb-1">
            <span className="text-red-400 flex items-center gap-1">
              <TrendingDown className="w-4 h-4" />
              No: {proposal.noVotes.toString()}
            </span>
            <span className="text-red-400 font-semibold">{noPercentage.toFixed(1)}%</span>
          </div>
          <div className="h-2 bg-gray-700 rounded-full overflow-hidden">
            <div
              className="h-full bg-gradient-to-r from-red-500 to-rose-400 transition-all duration-500"
              style={{ width: `${noPercentage}%` }}
            />
          </div>
        </div>
      </div>

      {/* Actions */}
      <div className="flex gap-3">
        {proposal.active && !isExpired && !hasVoted && (
          <>
            <button
              onClick={() => handleVote(true)}
              disabled={isVoting}
              className="flex-1 bg-gradient-to-r from-green-600 to-emerald-600 hover:from-green-700 hover:to-emerald-700 text-white font-semibold py-3 px-4 rounded-xl transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-2 shadow-lg hover:shadow-xl"
            >
              <CheckCircle className="w-5 h-5" />
              {isVoting ? 'Voting...' : 'Vote Yes'}
            </button>
            <button
              onClick={() => handleVote(false)}
              disabled={isVoting}
              className="flex-1 bg-gradient-to-r from-red-600 to-rose-600 hover:from-red-700 hover:to-rose-700 text-white font-semibold py-3 px-4 rounded-xl transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center gap-2 shadow-lg hover:shadow-xl"
            >
              <XCircle className="w-5 h-5" />
              {isVoting ? 'Voting...' : 'Vote No'}
            </button>
          </>
        )}

        {hasVoted && proposal.active && (
          <div className="flex-1 bg-gray-700/50 text-gray-400 font-semibold py-3 px-4 rounded-xl text-center">
            You have already voted
          </div>
        )}

        {canClose && (
          <button
            onClick={handleClose}
            disabled={isClosing}
            className="flex-1 bg-gradient-to-r from-purple-600 to-indigo-600 hover:from-purple-700 hover:to-indigo-700 text-white font-semibold py-3 px-4 rounded-xl transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed shadow-lg hover:shadow-xl"
          >
            {isClosing ? 'Closing...' : 'Close Proposal'}
          </button>
        )}

        {!proposal.active && (
          <div className={`flex-1 py-3 px-4 rounded-xl text-center font-semibold ${
            proposal.approved
              ? 'bg-blue-500/20 text-blue-400'
              : 'bg-red-500/20 text-red-400'
          }`}>
            {proposal.approved ? '✓ Approved' : '✗ Rejected'}
          </div>
        )}
      </div>
    </div>
  );
}
