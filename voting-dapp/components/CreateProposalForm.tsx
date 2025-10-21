'use client';

import { useState } from 'react';
import { useAccount } from 'wagmi';
import { useVotingContract, useIsApprovedProposer } from '@/hooks/useVotingContract';
import { PlusCircle, Clock } from 'lucide-react';
import { toast } from 'sonner';

interface CreateProposalFormProps {
  onSuccess: () => void;
}

export function CreateProposalForm({ onSuccess }: CreateProposalFormProps) {
  const { address } = useAccount();
  const { createProposal } = useVotingContract();
  const isApprovedProposer = useIsApprovedProposer(address);
  
  const [description, setDescription] = useState('');
  const [duration, setDuration] = useState('7');
  const [isCreating, setIsCreating] = useState(false);
  const [showForm, setShowForm] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();

    if (!address) {
      toast.error('Please connect your wallet');
      return;
    }

    if (!isApprovedProposer) {
      toast.error('You are not an approved proposer');
      return;
    }

    if (!description.trim()) {
      toast.error('Please enter a description');
      return;
    }

    setIsCreating(true);
    try {
      const durationInSeconds = BigInt(Number(duration) * 24 * 60 * 60);
      await createProposal(description, durationInSeconds);
      toast.success('Proposal created successfully!');
      setDescription('');
      setDuration('7');
      setShowForm(false);
      onSuccess();
    } catch (error: any) {
      console.error('Create proposal error:', error);
      toast.error(error?.message || 'Failed to create proposal');
    } finally {
      setIsCreating(false);
    }
  };

  if (!address) {
    return (
      <div className="bg-gradient-to-br from-gray-900 to-gray-800 border border-gray-700 rounded-2xl p-8 text-center">
        <p className="text-gray-400">Connect your wallet to create proposals</p>
      </div>
    );
  }

  if (!isApprovedProposer) {
    return (
      <div className="bg-gradient-to-br from-gray-900 to-gray-800 border border-gray-700 rounded-2xl p-8 text-center">
        <p className="text-gray-400">You need to be an approved proposer to create proposals</p>
      </div>
    );
  }

  if (!showForm) {
    return (
      <button
        onClick={() => setShowForm(true)}
        className="w-full bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 text-white font-semibold py-4 px-6 rounded-2xl transition-all duration-300 flex items-center justify-center gap-2 shadow-lg hover:shadow-xl"
      >
        <PlusCircle className="w-5 h-5" />
        Create New Proposal
      </button>
    );
  }

  return (
    <div className="bg-gradient-to-br from-gray-900 to-gray-800 border border-gray-700 rounded-2xl p-6 shadow-xl">
      <h3 className="text-2xl font-bold text-white mb-6 flex items-center gap-2">
        <PlusCircle className="w-6 h-6 text-blue-400" />
        Create New Proposal
      </h3>

      <form onSubmit={handleSubmit} className="space-y-6">
        <div>
          <label htmlFor="description" className="block text-sm font-semibold text-gray-300 mb-2">
            Description
          </label>
          <textarea
            id="description"
            value={description}
            onChange={(e) => setDescription(e.target.value)}
            placeholder="Enter proposal description..."
            className="w-full bg-gray-800 border border-gray-700 rounded-xl px-4 py-3 text-white placeholder-gray-500 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all min-h-[120px]"
            disabled={isCreating}
          />
        </div>

        <div>
          <label htmlFor="duration" className="block text-sm font-semibold text-gray-300 mb-2 flex items-center gap-2">
            <Clock className="w-4 h-4" />
            Duration (days)
          </label>
          <input
            id="duration"
            type="number"
            min="1"
            value={duration}
            onChange={(e) => setDuration(e.target.value)}
            className="w-full bg-gray-800 border border-gray-700 rounded-xl px-4 py-3 text-white focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent transition-all"
            disabled={isCreating}
          />
        </div>

        <div className="flex gap-3">
          <button
            type="button"
            onClick={() => setShowForm(false)}
            className="flex-1 bg-gray-700 hover:bg-gray-600 text-white font-semibold py-3 px-6 rounded-xl transition-all duration-300"
            disabled={isCreating}
          >
            Cancel
          </button>
          <button
            type="submit"
            disabled={isCreating || !description.trim()}
            className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600 hover:from-blue-700 hover:to-purple-700 text-white font-semibold py-3 px-6 rounded-xl transition-all duration-300 disabled:opacity-50 disabled:cursor-not-allowed shadow-lg hover:shadow-xl"
          >
            {isCreating ? 'Creating...' : 'Create Proposal'}
          </button>
        </div>
      </form>
    </div>
  );
}
