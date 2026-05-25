// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {BeggingContract} from "../src/BeggingContract.sol";
import {console2} from "forge-std/console2.sol";

contract BeggingContractScript is Script {
    BeggingContract public beggingContract;

    function setUp() public {}

    function run() public {
         // 从环境变量读取私钥 export PRIVATE_KEY=0x.....
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
    // 开始广播交易
        vm.startBroadcast(deployerPrivateKey);
        

        beggingContract = new BeggingContract(0xDD87b63dd7b73f501992F92a25DeeE79445869e5, 10);

        // 停止广播
        vm.stopBroadcast();
          
        // 输出部署地址
        console2.log("BeggingContract deployed at:", address(beggingContract));
    }
}
