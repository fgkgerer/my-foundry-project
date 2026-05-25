// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {console2} from "forge-std/console2.sol";




contract BeggingContract is Ownable, ReentrancyGuard {
    //一个 mapping 来记录每个捐赠者的捐赠金额。
    mapping(address => uint256) public donations;

    //时间限制：添加一个时间限制，只有在特定时间段内才能捐赠。
    uint public immutable DEADLINE;

    struct Donor {
        address donorAddress;
        uint256 amount;
    }

    //存放前三名
    Donor[3] public topDonors;


    // address owner;
    // constructor() {
    //     owner = msg.sender;
    // }
        constructor(address initialOwner, uint256 durationDays) Ownable(initialOwner) {
        require(durationDays >= 1 && durationDays <= 90, "Duration: 1-90 days");
        //设置截止时间为当前时间加上30天
        DEADLINE = block.timestamp + (durationDays * 1 days);
        }


    //Donation 捐赠事件
    event Donation(address indexed from, uint256 amount);
    //withdraw 事件
    event Withdraw(address indexed to, uint256 amount);

    //一个 donate 函数，允许用户向合约发送以太币，并记录捐赠信息。
    function donate() public payable {
        console2.log("Received donation:", block.timestamp, "DEADLINE:", DEADLINE);
        require(block.timestamp <= DEADLINE, "Fundraising ended");
        require(msg.value > 0, "Donation must be greater than 0");
        donations[msg.sender] += msg.value;
        // console2.log("msg.sender:",msg.sender,"donated:",msg.value);
        emit Donation(msg.sender, msg.value);

        //更新前三名，先判断length是否小于3，如果是，直接添加；如果不是，比较当前捐赠金额与前三名的金额，更新前三名
        // if (topDonors.length < 3) {
        //     topDonors[topDonors.length] = Donor(msg.sender, donations[msg.sender]);
        // } else {
            for (uint256 i = 0; i < topDonors.length; i++) {
                if (donations[msg.sender] > topDonors[i].amount) {
                    //将当前捐赠者插入到正确的位置
                    for (uint256 j = topDonors.length - 1; j > i; j--) {
                        topDonors[j] = topDonors[j - 1];
                    }
                    topDonors[i] = Donor(msg.sender, donations[msg.sender]);
                    break;
                }
            }
        // }
    }

    //一个 withdraw 函数，允许合约所有者提取所有资金。
    function withdraw() public nonReentrant onlyOwner{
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

    //返回前三名topDonors
    function getTopDonors() public view returns (Donor[3] memory) {
        return topDonors;
    }


    function beg() public pure returns (string memory) {
        return "Please give me some money!";
    }
    
}