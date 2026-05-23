// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

/**
    反转字符串 (Reverse String)
    题目描述：反转一个字符串。输入 "abcde"，输出 "edcba"
 */
contract RevertString {

    function reverseString(string memory s) public pure returns (string memory) {
        bytes memory b = bytes(s);
        bytes memory result = new bytes(b.length);
        for (uint256 i = 0; i < b.length; i++) {
            result[i] = b[b.length - 1 - i];
        }
        return string(result);
    }
}