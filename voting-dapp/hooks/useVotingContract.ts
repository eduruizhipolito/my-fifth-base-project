import { useReadContract, useWriteContract, useWatchContractEvent } from 'wagmi';
import { VOTING_CONTRACT_ABI, CONTRACT_ADDRESS } from '@/lib/contract';
import { useEffect, useState } from 'react';

export interface Proposal {
  id: number;
  description: string;
  yesVotes: bigint;
  noVotes: bigint;
  active: boolean;
  endTime: bigint;
  approved: boolean;
}

export function useVotingContract() {
  const { writeContractAsync } = useWriteContract();

  // Read functions
  const { data: proposalCount, refetch: refetchCount } = useReadContract({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    functionName: 'getProposalCount',
  });

  const { data: owner } = useReadContract({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    functionName: 'owner',
  });

  // Write functions
  const createProposal = async (description: string, duration: bigint) => {
    return await writeContractAsync({
      address: CONTRACT_ADDRESS,
      abi: VOTING_CONTRACT_ABI,
      functionName: 'createProposal',
      args: [description, duration],
    });
  };

  const vote = async (proposalId: bigint, support: boolean) => {
    return await writeContractAsync({
      address: CONTRACT_ADDRESS,
      abi: VOTING_CONTRACT_ABI,
      functionName: 'vote',
      args: [proposalId, support],
    });
  };

  const closeProposal = async (proposalId: bigint) => {
    return await writeContractAsync({
      address: CONTRACT_ADDRESS,
      abi: VOTING_CONTRACT_ABI,
      functionName: 'closeProposal',
      args: [proposalId],
    });
  };

  const approveProposer = async (proposerAddress: `0x${string}`) => {
    return await writeContractAsync({
      address: CONTRACT_ADDRESS,
      abi: VOTING_CONTRACT_ABI,
      functionName: 'approveProposer',
      args: [proposerAddress],
    });
  };

  const removeProposer = async (proposerAddress: `0x${string}`) => {
    return await writeContractAsync({
      address: CONTRACT_ADDRESS,
      abi: VOTING_CONTRACT_ABI,
      functionName: 'removeProposer',
      args: [proposerAddress],
    });
  };

  return {
    proposalCount,
    owner,
    createProposal,
    vote,
    closeProposal,
    approveProposer,
    removeProposer,
    refetchCount,
  };
}

export function useProposal(proposalId: number) {
  const { data, refetch } = useReadContract({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    functionName: 'getProposal',
    args: [BigInt(proposalId)],
  });

  const proposal: Proposal | null = data
    ? {
        id: proposalId,
        description: data[0],
        yesVotes: data[1],
        noVotes: data[2],
        active: data[3],
        endTime: data[4],
        approved: data[5],
      }
    : null;

  return { proposal, refetch };
}

export function useHasVoted(proposalId: number, address: `0x${string}` | undefined) {
  const { data: hasVoted } = useReadContract({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    functionName: 'hasVoted',
    args: address ? [BigInt(proposalId), address] : undefined,
  });

  return hasVoted ?? false;
}

export function useIsApprovedProposer(address: `0x${string}` | undefined) {
  const { data: isApproved } = useReadContract({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    functionName: 'isApprovedProposer',
    args: address ? [address] : undefined,
  });

  return isApproved ?? false;
}

export function useContractEvents(onEvent: () => void) {
  useWatchContractEvent({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    eventName: 'ProposalCreated',
    onLogs: () => onEvent(),
  });

  useWatchContractEvent({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    eventName: 'VoteCast',
    onLogs: () => onEvent(),
  });

  useWatchContractEvent({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    eventName: 'ProposalClosed',
    onLogs: () => onEvent(),
  });

  useWatchContractEvent({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    eventName: 'ProposerApproved',
    onLogs: () => onEvent(),
  });

  useWatchContractEvent({
    address: CONTRACT_ADDRESS,
    abi: VOTING_CONTRACT_ABI,
    eventName: 'ProposerRemoved',
    onLogs: () => onEvent(),
  });
}
