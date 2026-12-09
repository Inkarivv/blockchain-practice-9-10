
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Voting {

    address public owner;

    struct Candidate {
        uint id;
        string name;
        uint voteCount;
    }

    Candidate[] public candidates;

    mapping(address => bool) public hasVoted;

    bool public votingStarted;
    bool public votingEnded;

    constructor() {
        owner = msg.sender;
    }

    // Проверка владельца контракта
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can do this");
        _;
    }

    // Добавление кандидата
    function addCandidate(string memory _name)
        public
        onlyOwner
    {
        require(!votingStarted, "Voting already started");
        require(bytes(_name).length > 0, "Name cannot be empty");

        candidates.push(
            Candidate({
                id: candidates.length,
                name: _name,
                voteCount: 0
            })
        );
    }

    // Начало голосования
    function startVoting() public onlyOwner {
        require(!votingStarted, "Voting already started");
        require(candidates.length >= 2, "Need at least 2 candidates");

        votingStarted = true;
    }

    // Голосование
    function vote(uint _candidateId) public {
        require(votingStarted, "Voting has not started");
        require(!votingEnded, "Voting has ended");
        require(!hasVoted[msg.sender], "You have already voted");
        require(_candidateId < candidates.length, "Invalid candidate");

        candidates[_candidateId].voteCount++;

        hasVoted[msg.sender] = true;
    }

    // Завершение голосования
    function endVoting() public onlyOwner {
        require(votingStarted, "Voting has not started");
        require(!votingEnded, "Voting already ended");

        votingEnded = true;
    }

    // Получение информации о кандидате
    function getCandidate(uint _id)
        public
        view
        returns (uint, string memory, uint)
    {
        require(_id < candidates.length, "Invalid candidate");

        Candidate memory c = candidates[_id];

        return (c.id, c.name, c.voteCount);
    }

    // Количество кандидатов
    function getCandidatesCount() public view returns (uint) {
        return candidates.length;
    }

    // Определение победителя
    function getWinner() public view returns (string memory, uint) {
        require(votingEnded, "Voting is not finished");
        require(candidates.length > 0, "No candidates");

        uint maxVotes = 0;
        uint winnerIndex = 0;

        for (uint i = 0; i < candidates.length; i++) {
            if (candidates[i].voteCount > maxVotes) {
                maxVotes = candidates[i].voteCount;
                winnerIndex = i;
            }
        }

        return (
            candidates[winnerIndex].name,
            candidates[winnerIndex].voteCount
        );
    }
}
