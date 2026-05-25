// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {console2} from "forge-std/console2.sol";



contract BeggingContract is Ownable{
    //一个 mapping 来记录每个捐赠者的捐赠金额。
    mapping(address => uint256) public donations;
    // address owner;
    // constructor() {
    //     owner = msg.sender;
    // }
        constructor(address initialOwner) Ownable(initialOwner) {}


    //donate 事件
    event Donated(address indexed from, uint256 amount);
    //withdraw 事件
    event Withdraw(address indexed to, uint256 amount);

    //一个 donate 函数，允许用户向合约发送以太币，并记录捐赠信息。
    function donate() public payable {
        require(msg.value > 0, "Donation must be greater than 0");
        donations[msg.sender] += msg.value;
        // console2.log("msg.sender:",msg.sender,"donated:",msg.value);
        emit Donated(msg.sender, msg.value);
    }

    //一个 withdraw 函数，允许合约所有者提取所有资金。
    function withdraw() public payable onlyOwner{
         // 1. 先记录金额
        uint256 amountToWithdraw = address(this).balance;
        console2.log("Withdrawing funds to owner:", owner(), "Amount:", amountToWithdraw);
        (bool success, ) = payable(owner()).call{value: amountToWithdraw}("");
        require(success, "Failed to withdraw Ether");
        console2.log("XXXXXX");
        emit Withdraw(owner(), amountToWithdraw);
    }

    //一个 getDonation 函数，允许查询某个地址的捐赠金额。
    function getDonation(address donor) public view returns (uint256) {
        return donations[donor];
    }

    function beg() public pure returns (string memory) {
        return "Please give me some money!";
    }
    
}