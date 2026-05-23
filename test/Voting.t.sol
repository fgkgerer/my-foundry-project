pragma solidity ^0.8.13;
import "forge-std/Test.sol";
// import {Test} from "../lib/forge-std/src/Test.sol";
import {Voting} from "../src/Voting.sol";


contract VotingTest is Test {
    Voting public voting;

    function setUp() public {
        string[] memory candidates = new string[](3);
        candidates[0] = "Alice";
        candidates[1] = "Bob";
        candidates[2] = "Charlie";
        voting = new Voting(candidates);
    }

    function test_Vote() public {
        voting.vote("Alice");
        assertEq(voting.getVotes("Alice"), 1);
    }

    function test_ResetVotes() public {
        voting.vote("Bob");
        voting.resetVotes();
        assertEq(voting.getVotes("Bob"), 0);
    }
}