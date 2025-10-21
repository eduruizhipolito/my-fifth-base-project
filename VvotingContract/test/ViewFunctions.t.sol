// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/VotingContract.sol";

contract ViewFunctionsTest is Test {
    VotingContract public votingContract;
    address public owner;
    address public proposer;
    address public voter1;
    address public voter2;

    function setUp() public {
        owner = address(this);
        proposer = makeAddr("proposer");
        voter1 = makeAddr("voter1");
        voter2 = makeAddr("voter2");
        
        votingContract = new VotingContract();
        votingContract.approveProposer(proposer);
    }

    // ============ GetProposal Tests ============
    
    function test_GetProposal_ReturnsCorrectInitialValues() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test Proposal", 7 days);
        
        (
            string memory description,
            uint256 yesVotes,
            uint256 noVotes,
            bool active,
            uint256 endTime,
            bool approved
        ) = votingContract.getProposal(proposalId);
        
        assertEq(description, "Test Proposal");
        assertEq(yesVotes, 0);
        assertEq(noVotes, 0);
        assertTrue(active);
        assertEq(endTime, block.timestamp + 7 days);
        assertFalse(approved);
    }

    function test_GetProposal_ReturnsUpdatedVotes() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter2);
        votingContract.vote(proposalId, false);
        
        (, uint256 yesVotes, uint256 noVotes, , , ) = votingContract.getProposal(proposalId);
        
        assertEq(yesVotes, 1);
        assertEq(noVotes, 1);
    }

    function test_GetProposal_ReturnsClosedState() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(proposalId);
        
        (, , , bool active, , bool approved) = votingContract.getProposal(proposalId);
        
        assertFalse(active);
        assertTrue(approved);
    }

    function test_GetProposal_MultipleProposals() public {
        vm.startPrank(proposer);
        uint256 id1 = votingContract.createProposal("Proposal 1", 1 days);
        uint256 id2 = votingContract.createProposal("Proposal 2", 2 days);
        uint256 id3 = votingContract.createProposal("Proposal 3", 3 days);
        vm.stopPrank();
        
        (string memory desc1, , , , uint256 end1, ) = votingContract.getProposal(id1);
        (string memory desc2, , , , uint256 end2, ) = votingContract.getProposal(id2);
        (string memory desc3, , , , uint256 end3, ) = votingContract.getProposal(id3);
        
        assertEq(desc1, "Proposal 1");
        assertEq(desc2, "Proposal 2");
        assertEq(desc3, "Proposal 3");
        assertEq(end1, block.timestamp + 1 days);
        assertEq(end2, block.timestamp + 2 days);
        assertEq(end3, block.timestamp + 3 days);
    }

    function test_GetProposal_RevertWhenProposalDoesNotExist() public {
        vm.expectRevert("Proposal does not exist");
        votingContract.getProposal(0);
    }

    function test_GetProposal_RevertWhenIdTooLarge() public {
        vm.prank(proposer);
        votingContract.createProposal("Test", 1 days);
        
        vm.expectRevert("Proposal does not exist");
        votingContract.getProposal(999);
    }

    function test_GetProposal_EmptyDescription() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("", 1 days);
        
        (string memory description, , , , , ) = votingContract.getProposal(proposalId);
        assertEq(description, "");
    }

    function test_GetProposal_LongDescription() public {
        string memory longDesc = "This is a very long description with lots of text to test the contract's ability to handle large strings without any issues whatsoever";
        
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal(longDesc, 1 days);
        
        (string memory description, , , , , ) = votingContract.getProposal(proposalId);
        assertEq(description, longDesc);
    }

    // ============ GetProposalCount Tests ============
    
    function test_GetProposalCount_InitiallyZero() public {
        assertEq(votingContract.getProposalCount(), 0);
    }

    function test_GetProposalCount_IncrementsWithProposals() public {
        vm.startPrank(proposer);
        
        votingContract.createProposal("Proposal 1", 1 days);
        assertEq(votingContract.getProposalCount(), 1);
        
        votingContract.createProposal("Proposal 2", 1 days);
        assertEq(votingContract.getProposalCount(), 2);
        
        votingContract.createProposal("Proposal 3", 1 days);
        assertEq(votingContract.getProposalCount(), 3);
        
        vm.stopPrank();
    }

    function test_GetProposalCount_DoesNotDecreaseWhenClosed() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        assertEq(votingContract.getProposalCount(), 1);
        
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(proposalId);
        
        assertEq(votingContract.getProposalCount(), 1);
    }

    function test_GetProposalCount_ManyProposals() public {
        vm.startPrank(proposer);
        
        for (uint256 i = 0; i < 100; i++) {
            votingContract.createProposal("Test", 1 days);
        }
        
        vm.stopPrank();
        
        assertEq(votingContract.getProposalCount(), 100);
    }

    // ============ Public State Variable Access Tests ============
    
    function test_PublicProposalsArray_CanAccessDirectly() public {
        vm.prank(proposer);
        votingContract.createProposal("Direct Access Test", 5 days);
        
        (
            string memory description,
            uint256 yesVotes,
            uint256 noVotes,
            bool active,
            uint256 endTime,
            bool approved
        ) = votingContract.proposals(0);
        
        assertEq(description, "Direct Access Test");
        assertEq(yesVotes, 0);
        assertEq(noVotes, 0);
        assertTrue(active);
        assertEq(endTime, block.timestamp + 5 days);
        assertFalse(approved);
    }

    function test_PublicHasVotedMapping_CanAccessDirectly() public {
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Test", 1 days);
        
        assertFalse(votingContract.hasVoted(proposalId, voter1));
        
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        assertTrue(votingContract.hasVoted(proposalId, voter1));
    }

    function test_PublicIsApprovedProposerMapping_CanAccessDirectly() public {
        assertFalse(votingContract.isApprovedProposer(voter1));
        
        votingContract.approveProposer(voter1);
        
        assertTrue(votingContract.isApprovedProposer(voter1));
    }

    function test_PublicOwnerVariable_CanAccessDirectly() public {
        assertEq(votingContract.owner(), owner);
    }

    // ============ Complex Scenario Tests ============
    
    function test_CompleteProposalLifecycle() public {
        // Create proposal
        vm.prank(proposer);
        uint256 proposalId = votingContract.createProposal("Complete Lifecycle", 2 days);
        
        // Check initial state
        (
            string memory desc1,
            uint256 yes1,
            uint256 no1,
            bool active1,
            uint256 end1,
            bool approved1
        ) = votingContract.getProposal(proposalId);
        
        assertEq(desc1, "Complete Lifecycle");
        assertEq(yes1, 0);
        assertEq(no1, 0);
        assertTrue(active1);
        assertEq(end1, block.timestamp + 2 days);
        assertFalse(approved1);
        
        // Vote
        vm.prank(voter1);
        votingContract.vote(proposalId, true);
        
        vm.prank(voter2);
        votingContract.vote(proposalId, true);
        
        // Check after voting
        (, uint256 yes2, uint256 no2, , , ) = votingContract.getProposal(proposalId);
        assertEq(yes2, 2);
        assertEq(no2, 0);
        
        // Close proposal
        vm.warp(block.timestamp + 2 days);
        votingContract.closeProposal(proposalId);
        
        // Check final state
        (
            ,
            uint256 yes3,
            uint256 no3,
            bool active3,
            ,
            bool approved3
        ) = votingContract.getProposal(proposalId);
        
        assertEq(yes3, 2);
        assertEq(no3, 0);
        assertFalse(active3);
        assertTrue(approved3);
    }

    function test_MultipleProposalsIndependentState() public {
        vm.startPrank(proposer);
        uint256 id1 = votingContract.createProposal("Proposal 1", 1 days);
        uint256 id2 = votingContract.createProposal("Proposal 2", 2 days);
        vm.stopPrank();
        
        // Vote on first proposal
        vm.prank(voter1);
        votingContract.vote(id1, true);
        
        // Close first proposal
        vm.warp(block.timestamp + 1 days);
        votingContract.closeProposal(id1);
        
        // Check states are independent
        (, , , bool active1, , bool approved1) = votingContract.getProposal(id1);
        (, , , bool active2, , bool approved2) = votingContract.getProposal(id2);
        
        assertFalse(active1);
        assertTrue(approved1);
        assertTrue(active2);
        assertFalse(approved2);
    }
}
