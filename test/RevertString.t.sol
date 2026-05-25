pragma solidity ^0.8.13;
import "forge-std/Test.sol";
// import {Test} from "../lib/forge-std/src/Test.sol";
import {RevertString} from "../src/RevertString.sol";


contract RevertStringTest is Test {
    RevertString public revertString;

    function setUp() public {
        revertString = new RevertString();
    }

    function test_ReverseString() public view{
        string memory input = "abcde";
        string memory expected = "edcba";
        assertEq(revertString.reverseString(input), expected);
    }
}