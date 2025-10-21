// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract VotingContract {
    struct Proposal{
        string description;
        uint256 yesVotes;
        uint256 noVotes;
        bool active;
        uint256 endTime;
        bool approved;

    }

    Proposal[] public proposals;

    mapping(uint256 => mapping(address => bool)) public hasVoted;
    mapping(address => bool) public isApprovedProposer;
    address public owner;

    event ProposalCreated(uint256  proposalId, string description, uint256 endTime);
    event VoteCast(uint256 proposalId, address voter);
    event ProposalClosed(uint256 proposalId, bool approved);
    event ProposerApproved(address proposer);
    event ProposerRemoved(address proposer);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Not authorized");
        _;
    }

    modifier onlyApprovedProposer() {
        require(isApprovedProposer[msg.sender], "Not an approved Proposer");
        _;
    }

    function approveProposer (address _proposer) public onlyOwner{
        isApprovedProposer[_proposer] = true;
        emit ProposerApproved(_proposer);
    }

    function removeProposer (address _proposer) public onlyOwner{
        isApprovedProposer[_proposer] = false;
        emit ProposerRemoved(_proposer);
    }

    function createProposal (string memory _description, uint256 _duration) public onlyApprovedProposer returns(uint256){
        uint _endTime = block.timestamp + _duration;
        Proposal memory newProposal = Proposal({
            description: _description,
            yesVotes: 0,
            noVotes: 0,
            active: true,
            endTime: _endTime,
            approved: false
        });
        
        proposals.push(newProposal);
        uint256 proposalId = proposals.length - 1;
        emit ProposalCreated(proposalId, _description, _endTime);
        return proposalId;
    }

    function vote (uint256 _proposalId, bool _vote) public {
        require(_proposalId < proposals.length, "Proposal does not exist");
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.active, "Proposal is not active");
        require(block.timestamp < proposal.endTime, "Voting ended");
        require(!hasVoted[_proposalId][msg.sender], "Already voted");
        
        hasVoted[_proposalId][msg.sender] = true;
        if(_vote){
            proposal.yesVotes++;
        }else{
            proposal.noVotes++;
        }
        
        emit VoteCast(_proposalId, msg.sender);
    }

    function closeProposal (uint256 _proposalId) public  {
        require(_proposalId < proposals.length, "Proposal does not exist");
        Proposal storage proposal = proposals[_proposalId];
        require(proposal.active, "Proposal is not active");
        require(block.timestamp >= proposal.endTime, "Voting ongoing");
        
        proposal.active = false;
        proposal.approved = proposal.yesVotes > proposal.noVotes;
               
        emit ProposalClosed(_proposalId, proposal.approved);

    }

    function getProposal (uint256 _proposalId) public view returns(
        string memory description,
        uint256 yesVotes,
        uint256 noVotes,
        bool active,
        uint256 endTime,
        bool approved
        ){
          require(_proposalId < proposals.length, "Proposal does not exist");
          Proposal storage proposal = proposals[_proposalId];
          return (
            proposal.description,
            proposal.yesVotes,
            proposal.noVotes,
            proposal.active,
            proposal.endTime,
            proposal.approved
            ); 
        }    

    function getProposalCount() public view returns(uint256){
        return proposals.length;
    }
}