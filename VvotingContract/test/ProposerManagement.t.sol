// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/VotingContract.sol";

contract ProposerManagementTest is Test {
    VotingContract public votingContract;
    address public owner;
    address public proposer1;
    address public proposer2;
    address public nonOwner;

    event ProposerApproved(address proposer);
    event ProposerRemoved(address proposer);

    function setUp() public {
        owner = address(this);
        proposer1 = makeAddr("proposer1");
        proposer2 = makeAddr("proposer2");
        nonOwner = makeAddr("nonOwner");
        
        votingContract = new VotingContract();
    }

    // ============ Constructor Tests ============
    
    function test_ConstructorSetsOwner() public {
        assertEq(votingContract.owner(), owner);
    }

    // ============ Approve Proposer Tests ============
    
    function test_ApproveProposer_Success() public {
        vm.expectEmit(true, false, false, false);
        emit ProposerApproved(proposer1);
        
        votingContract.approveProposer(proposer1);
        
        assertTrue(votingContract.isApprovedProposer(proposer1));
    }

    function test_ApproveProposer_MultipleProposers() public {
        votingContract.approveProposer(proposer1);
        votingContract.approveProposer(proposer2);
        
        assertTrue(votingContract.isApprovedProposer(proposer1));
        assertTrue(votingContract.isApprovedProposer(proposer2));
    }

    function test_ApproveProposer_RevertWhenNotOwner() public {
        vm.prank(nonOwner);
        vm.expectRevert("Not authorized");
        votingContract.approveProposer(proposer1);
    }

    function test_ApproveProposer_CanReapproveRemovedProposer() public {
        votingContract.approveProposer(proposer1);
        votingContract.removeProposer(proposer1);
        votingContract.approveProposer(proposer1);
        
        assertTrue(votingContract.isApprovedProposer(proposer1));
    }

    function test_ApproveProposer_ZeroAddress() public {
        votingContract.approveProposer(address(0));
        assertTrue(votingContract.isApprovedProposer(address(0)));
    }

    // ============ Remove Proposer Tests ============
    
    function test_RemoveProposer_Success() public {
        votingContract.approveProposer(proposer1);
        
        vm.expectEmit(true, false, false, false);
        emit ProposerRemoved(proposer1);
        
        votingContract.removeProposer(proposer1);
        
        assertFalse(votingContract.isApprovedProposer(proposer1));
    }

    function test_RemoveProposer_RevertWhenNotOwner() public {
        votingContract.approveProposer(proposer1);
        
        vm.prank(nonOwner);
        vm.expectRevert("Not authorized");
        votingContract.removeProposer(proposer1);
    }

    function test_RemoveProposer_RemoveNonApprovedProposer() public {
        votingContract.removeProposer(proposer1);
        assertFalse(votingContract.isApprovedProposer(proposer1));
    }

    function test_RemoveProposer_MultipleRemovals() public {
        votingContract.approveProposer(proposer1);
        votingContract.approveProposer(proposer2);
        
        votingContract.removeProposer(proposer1);
        votingContract.removeProposer(proposer2);
        
        assertFalse(votingContract.isApprovedProposer(proposer1));
        assertFalse(votingContract.isApprovedProposer(proposer2));
    }

    // ============ Modifier Tests ============
    
    function test_OnlyOwnerModifier_BlocksNonOwner() public {
        vm.startPrank(nonOwner);
        
        vm.expectRevert("Not authorized");
        votingContract.approveProposer(proposer1);
        
        vm.expectRevert("Not authorized");
        votingContract.removeProposer(proposer1);
        
        vm.stopPrank();
    }

    function test_OnlyOwnerModifier_AllowsOwner() public {
        votingContract.approveProposer(proposer1);
        votingContract.removeProposer(proposer1);
        // No revert means success
    }
}
