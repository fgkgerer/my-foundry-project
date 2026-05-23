pragma solidity ^0.8.13;
import "forge-std/Test.sol";
// import {Test} from "../lib/forge-std/src/Test.sol";
import {MergeSortedArray} from "../src/MergeSortedArray.sol";


contract MergeSortedArrayTest is Test {
    MergeSortedArray public mergeSortedArray;

    function setUp() public {
        mergeSortedArray = new MergeSortedArray();
    }

    function test_MergeSortedArrays() public view{
        uint256[] memory arr1 = new uint256[](3);
        arr1[0] = 1;
        arr1[1] = 3;
        arr1[2] = 5;

        uint256[] memory arr2 = new uint256[](3);
        arr2[0] = 2;
        arr2[1] = 4;
        arr2[2] = 6;

        uint256[] memory expected = new uint256[](6);
        expected[0] = 1;
        expected[1] = 2;
        expected[2] = 3;
        expected[3] = 4;
        expected[4] = 5;
        expected[5] = 6;

        assertEq(mergeSortedArray.mergeSortedArrays(arr1, arr2  ), expected);
    }
}