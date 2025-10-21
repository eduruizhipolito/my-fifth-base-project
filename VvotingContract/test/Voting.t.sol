// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/VotingContract.sol";

contract VotingTest is Test {
    VotingContract public votingContract;
    address public owner;
    address public proposer;
    address public voter1;
    address public voter2;
    address public voter3;

    event VoteCast(uint256 proposalId, address voter);

    function setUp() public {
        owner = address(this);
        proposer = makeAddr("proposer");
        voter1 = makeAddr("voter1");
        voter2 = makeAddr("voter2");
        voter3 = makeAddr("voter3");
        
        votingContract = new VotingContract();
        votingContract.approveProposer(proposer);
    }

    // ============ Vote Success Tests ============
    
    function test_Vote_YesVote() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.expectEmit(true, true, false, false);
        emit VoteCast(proposalId, voter1);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        (, uint256 yesVotes, uint256 noVotes, , , ) = votingContract.getProposal(proposalId);
        assertEq(yesVotes, 1);
        assertEq(noVotes, 0);
        assertTrue(votingContract.hasVoted(proposalId, voter1));
    }

    function test_Vote_NoVote() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.expectEmit(true, true, false, false);
        emit VoteCast(proposalId, voter1);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, false);
        
        (, uint256 yesVotes, uint256 noVotes, , , ) = votingContract.getProposal(proposalId);
        assertEq(yesVotes, 0);
        assertEq(noVotes, 1);
        assertTrue(votingContract.hasVoted(proposalId, voter1));
    }

    function test_Vote_MultipleVoters() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter2);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter3);
        votingContract.vote(proposalId, false);
        
        (, uint256 yesVotes, uint256 noVotes, , , ) = votingContract.getProposal(proposalId);
        assertEq(yesVotes, 2);
        assertEq(noVotes, 1);
    }

    function test_Vote_SameVoterOnDifferentProposals() public {
        vm.startPrank(proposer);
        uint256 proposalId1 = votingContract.createProposal("Proposal 1", 1 days);
        uint256 proposalId2 = votingContract.createProposal("Proposal 2", 1 days);
        vm.stopPrank();
        
        vm.startPrank(voter1);
        votingContract.vote(proposalId1, true);
        votingContract.vote(proposalId2, false);
        vm.stopPrank();
        
        assertTrue(votingContract.hasVoted(proposalId1, voter1));
        assertTrue(votingContract.hasVoted(proposalId2, voter1));
        
        (, uint256 yes1, uint256 no1, , , ) = votingContract.getProposal(proposalId1);
        (, uint256 yes2, uint256 no2, , , ) = votingContract.getProposal(proposalId2);
        
        assertEq(yes1, 1);
        assertEq(no1, 0);
        assertEq(yes2, 0);
        assertEq(no2, 1);
    }

    function test_Vote_ProposerCanVote() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(proposer);
        votingContract.vote(proposalId, true);
        
        assertTrue(votingContract.hasVoted(proposalId, proposer));
    }

    function test_Vote_OwnerCanVote() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        votingContract.vote(proposalId, true);
        
        assertTrue(votingContract.hasVoted(proposalId, owner));
    }

    // ============ Vote Failure Tests ============
    
    function test_Vote_RevertWhenProposalDoesNotExist() public {
        vm.prank(voter1);
        vm.expectRevert("Proposal does not exist");
        votingContract.vote(999, true);
    }

    function test_Vote_RevertWhenProposalNotActive() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 seconds);
        
        vm.warp(block.timestamp + 2 seconds);
        votingContract.closeProposal(proposalId);
        
        vm.prank(voter1);
        vm.expectRevert("Proposal is not active");
        votingContract.vote(proposalId, true);
    }

    function test_Vote_RevertWhenVotingEnded() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 1 days + 1);
        
        vm.prank(voter1);
        vm.expectRevert("Voting ended");
        votingContract.vote(proposalId, true);
    }

    function test_Vote_RevertWhenAlreadyVoted() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.startPrank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.expectRevert("Already voted");
        votingContract.vote(proposalId, false);
        vm.stopPrank();
    }

    function test_Vote_RevertWhenVotingAtExactEndTime() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 1 days);
        
        vm.prank(voter1);
        vm.expectRevert("Voting ended");
        votingContract.vote(proposalId, true);
    }

    // ============ Edge Cases ============
    
    function test_Vote_LastSecondBeforeDeadline() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 1 days - 1);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        assertTrue(votingContract.hasVoted(proposalId, voter1));
    }

    function test_Vote_ImmediatelyAfterCreation() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        assertTrue(votingContract.hasVoted(proposalId, voter1));
    }

    function test_Vote_ManyVoters() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        uint256 numVoters = 50;
        for (uint256 i = 0; i < numVoters; i++) {
            address voter = makeAddr(string(abi.encodePacked("voter", i)));
            vm.prank(voter);
            votingContract.vote(proposalId, i % 2 == 0); // Alternate yes/no
        }
        
        (, uint256 yesVotes, uint256 noVotes, , , ) = votingContract.getProposal(proposalId);
        assertEq(yesVotes, 25);
        assertEq(noVotes, 25);
    }

    function test_Vote_ZeroDurationProposal() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 0);
        
        // Voting should fail immediately as endTime equals block.timestamp
        vm.prank(voter1);
        vm.expectRevert("Voting ended");
        votingContract.vote(proposalId, true);
    }

    // ============ HasVoted Mapping Tests ============
    
    function test_HasVoted_InitiallyFalse() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        assertFalse(votingContract.hasVoted(proposalId, voter1));
    }

    function test_HasVoted_TrueAfterVoting() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        assertTrue(votingContract.hasVoted(proposalId, voter1));
    }

    function test_HasVoted_IndependentAcrossProposals() public {
        vm.startPrank(proposer);
        uint256 proposalId1 = votingContract.createProposal("Proposal 1", 1 days);
        uint256 proposalId2 = votingContract.createProposal("Proposal 2", 1 days);
        vm.stopPrank();
        
        vm.prank(voter1);
        votingContract.vote(proposalId1, true);
        
        assertTrue(votingContract.hasVoted(proposalId1, voter1));
        assertFalse(votingContract.hasVoted(proposalId2, voter1));
    }
}
