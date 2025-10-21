// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/VotingContract.sol";

contract ProposalClosingTest is Test {
    VotingContract public votingContract;
    address public owner;
    address public proposer;
    address public voter1;
    address public voter2;
    address public voter3;

    event ProposalClosed(uint256 proposalId, bool approved);

    function setUp() public {
        owner = address(this);
        proposer = makeAddr("proposer");
        voter1 = makeAddr("voter1");
        voter2 = makeAddr("voter2");
        voter3 = makeAddr("voter3");
        
        votingContract = new VotingContract();
        votingContract.approveProposer(proposer);
    }

    // ============ Close Proposal Success Tests ============
    
    function test_CloseProposal_ApprovedWhenMoreYesVotes() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter2);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter3);
        votingContract.vote(proposalId, false);
        
        vm.warp(block.timestamp + 1 days);
        
        vm.expectEmit(true, false, false, true);
        emit ProposalClosed(proposalId, true);
        
        votingContract.closeProposal(proposalId);
        
        (, , , bool active, , bool approved) = votingContract.getProposal(proposalId);
        assertFalse(active);
        assertTrue(approved);
    }

    function test_CloseProposal_RejectedWhenMoreNoVotes() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, false);
        
        vm.prank(voter2);
        votingContract.vote(proposalId, false);
        
        vm.prank(voter3);
        votingContract.vote(proposalId, true);
        
        vm.warp(block.timestamp + 1 days);
        
        vm.expectEmit(true, false, false, true);
        emit ProposalClosed(proposalId, false);
        
        votingContract.closeProposal(proposalId);
        
        (, , , bool active, , bool approved) = votingContract.getProposal(proposalId);
        assertFalse(active);
        assertFalse(approved);
    }

    function test_CloseProposal_RejectedWhenEqualVotes() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter2);
        votingContract.vote(proposalId, false);
        
        vm.warp(block.timestamp + 1 days);
        
        votingContract.closeProposal(proposalId);
        
        (, , , , , bool approved) = votingContract.getProposal(proposalId);
        assertFalse(approved); // Equal votes = not approved (not greater than)
    }

    function test_CloseProposal_RejectedWhenNoVotes() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 1 days);
        
        votingContract.closeProposal(proposalId);
        
        (, , , , , bool approved) = votingContract.getProposal(proposalId);
        assertFalse(approved);
    }

    function test_CloseProposal_AnyoneCanClose() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 1 days);
        
        vm.prank(voter1);
        votingContract.closeProposal(proposalId);
        
        (, , , bool active, , ) = votingContract.getProposal(proposalId);
        assertFalse(active);
    }

    function test_CloseProposal_AtExactEndTime() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 1 days);
        
        votingContract.closeProposal(proposalId);
        
        (, , , bool active, , ) = votingContract.getProposal(proposalId);
        assertFalse(active);
    }

    function test_CloseProposal_LongAfterEndTime() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 365 days);
        
        votingContract.closeProposal(proposalId);
        
        (, , , bool active, , ) = votingContract.getProposal(proposalId);
        assertFalse(active);
    }

    // ============ Close Proposal Failure Tests ============
    
    function test_CloseProposal_RevertWhenProposalDoesNotExist() public {
        vm.expectRevert("Proposal does not exist");
        votingContract.closeProposal(999);
    }

    function test_CloseProposal_RevertWhenAlreadyClosed() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(proposalId);
        
        vm.expectRevert("Proposal is not active");
        votingContract.closeProposal(proposalId);
    }

    function test_CloseProposal_RevertWhenVotingOngoing() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.expectRevert("Voting ongoing");
        votingContract.closeProposal(proposalId);
    }

    function test_CloseProposal_RevertOneSecondBeforeEnd() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.warp(block.timestamp + 1 days - 1);
        
        vm.expectRevert("Voting ongoing");
        votingContract.closeProposal(proposalId);
    }

    // ============ Edge Cases ============
    
    function test_CloseProposal_MultipleProposals() public {
        vm.startPrank(proposer);
        uint256 id1 = votingContract.createProposal("Proposal 1", 1 days);
        uint256 id2 = votingContract.createProposal("Proposal 2", 2 days);
        uint256 id3 = votingContract.createProposal("Proposal 3", 3 days);
        vm.stopPrank();
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(id1);
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(id2);
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(id3);
        
        (, , , bool active1, , ) = votingContract.getProposal(id1);
        (, , , bool active2, , ) = votingContract.getProposal(id2);
        (, , , bool active3, , ) = votingContract.getProposal(id3);
        
        assertFalse(active1);
        assertFalse(active2);
        assertFalse(active3);
    }

    function test_CloseProposal_WithOnlyYesVotes() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(proposalId);
        
        (, uint256 yesVotes, uint256 noVotes, , , bool approved) = votingContract.getProposal(proposalId);
        assertEq(yesVotes, 1);
        assertEq(noVotes, 0);
        assertTrue(approved);
    }

    function test_CloseProposal_WithOnlyNoVotes() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, false);
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(proposalId);
        
        (, uint256 yesVotes, uint256 noVotes, , , bool approved) = votingContract.getProposal(proposalId);
        assertEq(yesVotes, 0);
        assertEq(noVotes, 1);
        assertFalse(approved);
    }

    function test_CloseProposal_ZeroDurationProposal() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 0);
        
        // Can close immediately since endTime equals block.timestamp
        votingContract.closeProposal(proposalId);
        
        (, , , bool active, , ) = votingContract.getProposal(proposalId);
        assertFalse(active);
    }

    function test_CloseProposal_PreservesVoteCounts() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter2);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter3);
        votingContract.vote(proposalId, false);
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(proposalId);
        
        (, uint256 yesVotes, uint256 noVotes, , , ) = votingContract.getProposal(proposalId);
        assertEq(yesVotes, 2);
        assertEq(noVotes, 1);
    }
}
