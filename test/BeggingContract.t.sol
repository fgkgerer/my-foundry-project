// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {BeggingContract} from "../src/BeggingContract.sol";
import {console2} from "forge-std/console2.sol";


//forge test --match-path test/BeggingContract.t.sol -vv

//forge test --match-test testDonate -vv //备选方案（按函数名运行）
/**
--match-path test/BeggingContract.t.sol：指定只运行 test 文件夹下的 BeggingContract.t.sol 这个文件。
-vv：增加测试输出的详细程度，显示更多的日志信息，帮助调试和分析测试结果。

如果你懒得打文件名，也可以直接指定运行以 test_Int 开头的函数：

 */
contract BeggingContractTest is Test {
    BeggingContract public beggingContract;

    function setUp() public {
        // beggingContract = new BeggingContract(address(this));
        // console2.log("BeggingContract deployed at:", address(beggingContract),address(this));
        //0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
         beggingContract = new BeggingContract(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266, 10);    }

    function testDonate() public {
        //指定当前block.timestamp为一个特定的时间点，确保测试的可重复性和稳定性。
        // vm.warp(block.timestamp + 11 days);
        uint256 donationAmount = 1 ether;
        beggingContract.donate{value: donationAmount}();
        assertEq(beggingContract.getDonation(address(this)), donationAmount);
    }

    function testWithdraw() public {
        console2.log("Testing withdraw function...");
        //第一次以合约所有者查询余额
           address ower = address(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
            uint256 initialBalance = ower.balance;
         console2.log("Initial Balance:", initialBalance);

       //第二次以当前的捐赠者身份捐款,外部调用
             vm.prank(address(this));
        uint256 donationAmount = 10 ether;
        beggingContract.donate{value: donationAmount}();
    
       //第三次以合约所有者身份提现
         vm.prank(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266);
        beggingContract.withdraw();
        uint256 finalBalance = ower.balance;
       
        console2.log("Final Balance:", finalBalance);
        assertEq(finalBalance, initialBalance + donationAmount);
    }

    function testGetDonation() public {
        uint256 donationAmount = 1 ether;
        beggingContract.donate{value: donationAmount}();
        assertEq(beggingContract.getDonation(address(this)), donationAmount);
    }

    function testBeg() public view{
        string memory expectedMessage = "Please give me some money!";
        assertEq(beggingContract.beg(), expectedMessage);
    }
}
