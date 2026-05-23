// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

/**
    合并两个有序数组 (Merge Sorted Array)
题目描述：将两个有序数组合并为一个有序数组。
 */
contract MergeSortedArray {

    function mergeSortedArrays(uint256[] memory arr1, uint256[] memory arr2) public pure returns (uint256[] memory) {
        uint256[] memory merged = new uint256[](arr1.length + arr2.length);
        uint256 i = 0;
        uint256 j = 0;
        uint256 k = 0;

        while (i < arr1.length && j < arr2.length) {
            if (arr1[i] < arr2[j]) {
                merged[k] = arr1[i];
                i++;
            } else {
                merged[k] = arr2[j];
                j++;
            }
            k++;
        }

        while (i < arr1.length) {
            merged[k] = arr1[i];
            i++;
            k++;
        }

        while (j < arr2.length) {
            merged[k] = arr2[j];
            j++;
            k++;
        }

        return merged;
    }
}