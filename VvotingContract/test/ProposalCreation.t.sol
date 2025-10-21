// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/VotingContract.sol";

contract ProposalCreationTest is Test {
    VotingContract public votingContract;
    address public owner;
    address public approvedProposer;
    address public nonApprovedProposer;

    event ProposalCreated(uint256 proposalId, string description, uint256 endTime);

    function setUp() public {
        owner = address(this);
        approvedProposer = makeAddr("approvedProposer");
        nonApprovedProposer = makeAddr("nonApprovedProposer");
        
        votingContract = new VotingContract();
        votingContract.approveProposer(approvedProposer);
    }

    // ============ Create Proposal Success Tests ============
    
    function test_CreateProposal_Success() public {
        vm.prank(approvedProposer);
        
        string memory description = "Test Proposal";
        uint256 duration = 1 days;
        uint256 expectedEndTime = block.timestamp + duration;
        
        vm.expectEmit(true, false, false, true);
        emit ProposalCreated(0, description, expectedEndTime);
        
        uint256 proposalId = votingContract.createProposal(description, duration);
        
        assertEq(proposalId, 0);
        assertEq(votingContract.getProposalCount(), 1);
        
        (
            string memory desc,
            uint256 yesVotes,
            uint256 noVotes,
            bool active,
            uint256 endTime,
            bool approved
        ) = votingContract.getProposal(0);
        
        assertEq(desc, description);
        assertEq(yesVotes, 0);
        assertEq(noVotes, 0);
        assertTrue(active);
        assertEq(endTime, expectedEndTime);
        assertFalse(approved);
    }

    function test_CreateProposal_MultipleProposals() public {
        vm.startPrank(approvedProposer);
        
        uint256 id1 = votingContract.createProposal("Proposal 1", 1 days);
        uint256 id2 = votingContract.createProposal("Proposal 2", 2 days);
        uint256 id3 = votingContract.createProposal("Proposal 3", 3 days);
        
        vm.stopPrank();
        
        assertEq(id1, 0);
        assertEq(id2, 1);
        assertEq(id3, 2);
        assertEq(votingContract.getProposalCount(), 3);
    }

    function test_CreateProposal_WithZeroDuration() public {
        vm.prank(approvedProposer);
        
        uint256 proposalId = votingContract.createProposal("Zero Duration", 0);
        
        (, , , , uint256 endTime, ) = votingContract.getProposal(proposalId);
        assertEq(endTime, block.timestamp);
    }

    function test_CreateProposal_WithLongDuration() public {
        vm.prank(approvedProposer);
        
        uint256 duration = 365 days;
        uint256 proposalId = votingContract.createProposal("Long Duration", duration);
        
        (, , , , uint256 endTime, ) = votingContract.getProposal(proposalId);
        assertEq(endTime, block.timestamp + duration);
    }

    function test_CreateProposal_WithEmptyDescription() public {
        vm.prank(approvedProposer);
        
        uint256 proposalId = votingContract.createProposal("", 1 days);
        
        (string memory desc, , , , , ) = votingContract.getProposal(proposalId);
        assertEq(desc, "");
    }

    function test_CreateProposal_WithLongDescription() public {
        vm.prank(approvedProposer);
        
        string memory longDesc = "This is a very long description that contains a lot of text to test if the contract can handle long strings properly without any issues";
        uint256 proposalId = votingContract.createProposal(longDesc, 1 days);
        
        (string memory desc, , , , , ) = votingContract.getProposal(proposalId);
        assertEq(desc, longDesc);
    }

    // ============ Create Proposal Failure Tests ============
    
    function test_CreateProposal_RevertWhenNotApprovedProposer() public {
        vm.prank(nonApprovedProposer);
        
        vm.expectRevert("Not an approved Proposer");
        votingContract.createProposal("Test", 1 days);
    }

    function test_CreateProposal_RevertWhenProposerRemoved() public {
        votingContract.removeProposer(approvedProposer);
        
        vm.prank(approvedProposer);
        vm.expectRevert("Not an approved Proposer");
        votingContract.createProposal("Test", 1 days);
    }

    function test_CreateProposal_OwnerCannotCreateWithoutApproval() public {
        vm.expectRevert("Not an approved Proposer");
        votingContract.createProposal("Owner Proposal", 1 days);
    }

    // ============ Modifier Tests ============
    
    function test_OnlyApprovedProposerModifier_BlocksNonApproved() public {
        address randomUser = makeAddr("randomUser");
        
        vm.prank(randomUser);
        vm.expectRevert("Not an approved Proposer");
        votingContract.createProposal("Test", 1 days);
    }

    function test_OnlyApprovedProposerModifier_AllowsApproved() public {
        vm.prank(approvedProposer);
        votingContract.createProposal("Test", 1 days);
        // No revert means success
    }

    // ============ Edge Cases ============
    
    function test_CreateProposal_SequentialIds() public {
        vm.startPrank(approvedProposer);
        
        for (uint256 i = 0; i < 10; i++) {
            uint256 id = votingContract.createProposal("Proposal", 1 days);
            assertEq(id, i);
        }
        
        vm.stopPrank();
    }
}
