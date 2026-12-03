// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Voting {
    address public admin;
    bool public votingOpen = true;

    struct Candidate { string name; uint256 votes; }
    Candidate[] public candidates;
    mapping(address => bool) public hasVoted;

    event Voted(address indexed voter, uint256 candidateId);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin");
        _;
    }

    constructor(string[] memory names) {
        admin = msg.sender;
        for (uint i = 0; i < names.length; i++) {
            candidates.push(Candidate(names[i], 0));
        }
    }

    function vote(uint256 id) external {
        require(votingOpen, "Voting closed");
        require(!hasVoted[msg.sender], "Already voted");
        require(id < candidates.length, "Bad candidate");
        hasVoted[msg.sender] = true;
        candidates[id].votes++;
        emit Voted(msg.sender, id);
    }

    function closeVoting() external onlyAdmin { votingOpen = false; }

    function candidatesCount() external view returns (uint256) {
        return candidates.length;
    }

    function getWinner() external view returns (string memory) {
        uint256 best = 0;
        for (uint i = 1; i < candidates.length; i++) {
            if (candidates[i].votes > candidates[best].votes) best = i;
        }
        return candidates[best].name;
    }
}