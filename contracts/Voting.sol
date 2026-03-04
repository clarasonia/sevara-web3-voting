// SPDX-License-Identifier: MIT
pragma solidity ^0.8.31;

contract Voting {
    // ─────────────────────────────────────────
    //  State Variables
    // ─────────────────────────────────────────

    address public owner;
    bool public votingOpen;

    struct Candidate {
        string name;
        uint256 voteCount;
    }

    Candidate[] public candidates;
    mapping(string => bool) private candidateExists;
    mapping(address => bool) public hasVoted;

    // ─────────────────────────────────────────
    //  Events
    // ─────────────────────────────────────────

    event Voted(address indexed voter, string candidate);
    event VotingStarted();
    event VotingClosed();
    event CandidateAdded(string candidate);

    // ─────────────────────────────────────────
    //  Modifiers
    // ─────────────────────────────────────────

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this.");
        _;
    }

    modifier whenOpen() {
        require(votingOpen, "Voting is currently closed.");
        _;
    }

    // ─────────────────────────────────────────
    //  Constructor
    // ─────────────────────────────────────────

    constructor(string[] memory _candidates) {
        owner = msg.sender;
        votingOpen = false;

        for (uint256 i = 0; i < _candidates.length; i++) {
            _addCandidate(_candidates[i]);
        }
    }

    // ─────────────────────────────────────────
    //  Admin Functions
    // ─────────────────────────────────────────

    function startVoting() public onlyOwner {
        require(!votingOpen, "Voting is already open.");
        votingOpen = true;
        emit VotingStarted();
    }

    function closeVoting() public onlyOwner {
        require(votingOpen, "Voting is already closed.");
        votingOpen = false;
        emit VotingClosed();
    }

    function addCandidate(string memory _name) public onlyOwner {
        require(!votingOpen, "Cannot add candidates while voting is open.");
        _addCandidate(_name);
    }

    function _addCandidate(string memory _name) internal {
        require(bytes(_name).length > 0, "Candidate name cannot be empty.");
        require(!candidateExists[_name], "Candidate already exists.");
        candidates.push(Candidate({ name: _name, voteCount: 0 }));
        candidateExists[_name] = true;
        emit CandidateAdded(_name);
    }

    // ─────────────────────────────────────────
    //  Voting Function
    // ─────────────────────────────────────────

    function vote(string memory _candidate) public whenOpen {
        require(!hasVoted[msg.sender], "You have already voted.");
        require(candidateExists[_candidate], "Invalid candidate.");

        for (uint256 i = 0; i < candidates.length; i++) {
            if (keccak256(bytes(candidates[i].name)) == keccak256(bytes(_candidate))) {
                candidates[i].voteCount += 1;
                break;
            }
        }

        hasVoted[msg.sender] = true;
        emit Voted(msg.sender, _candidate);
    }

    // ─────────────────────────────────────────
    //  View Functions
    // ─────────────────────────────────────────

    function getVotes(string memory _candidate) public view returns (uint256) {
        require(candidateExists[_candidate], "Invalid candidate.");
        for (uint256 i = 0; i < candidates.length; i++) {
            if (keccak256(bytes(candidates[i].name)) == keccak256(bytes(_candidate))) {
                return candidates[i].voteCount;
            }
        }
        return 0;
    }

    function getAllResults() public view returns (string[] memory names, uint256[] memory voteCounts) {
        names = new string[](candidates.length);
        voteCounts = new uint256[](candidates.length);
        for (uint256 i = 0; i < candidates.length; i++) {
            names[i] = candidates[i].name;
            voteCounts[i] = candidates[i].voteCount;
        }
    }

    function getWinner() public view returns (string memory winnerName, uint256 winnerVotes) {
        require(!votingOpen, "Voting is still open.");
        require(candidates.length > 0, "No candidates registered.");

        uint256 highestVotes = 0;
        uint256 winnerIndex = 0;

        for (uint256 i = 0; i < candidates.length; i++) {
            if (candidates[i].voteCount > highestVotes) {
                highestVotes = candidates[i].voteCount;
                winnerIndex = i;
            }
        }

        winnerName = candidates[winnerIndex].name;
        winnerVotes = candidates[winnerIndex].voteCount;
    }

    function getCandidateCount() public view returns (uint256) {
        return candidates.length;
    }
}
