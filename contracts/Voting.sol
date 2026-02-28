// SPDX-License-Identifier: MIT
pragma solidity ^0.8.31;

contract Voting {

    // Simpan jumlah suara tiap kandidat
    mapping(string => uint256) public votes;

    // Cek apakah alamat wallet sudah voting
    mapping(address => bool) public hasVoted;

    // Event untuk log voting
    event Voted(address voter, string candidate);

    // Fungsi untuk vote
    function vote(string memory candidate) public {
        require(!hasVoted[msg.sender], "You have already voted!");

        votes[candidate] += 1;
        hasVoted[msg.sender] = true;

        emit Voted(msg.sender, candidate);
    }

    // Fungsi untuk lihat jumlah suara kandidat
    function getVotes(string memory candidate) public view returns (uint256) {
        return votes[candidate];
    }
}
