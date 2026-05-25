pragma solidity ^0.8.13;
import "forge-std/Test.sol";
// import {Test} from "../lib/forge-std/src/Test.sol";
import {RevertIntToLm} from "../src/RevertIntToLm.sol";
import "forge-std/console2.sol";


//forge test --match-path test/RevertIntToLm.t.sol -vv

//forge test --match-test test_IntToRoman -vv //备选方案（按函数名运行）
/**
--match-path test/RevertIntToLm.t.sol：指定只运行 test 文件夹下的 RevertIntToLm.t.sol 这个文件。
-vv：增加测试输出的详细程度，显示更多的日志信息，帮助调试和分析测试结果。

如果你懒得打文件名，也可以直接指定运行以 test_Int 开头的函数：

 */
contract RevertIntToLmTest is Test {
    RevertIntToLm public revertIntToLm;

    function setUp() public {
        revertIntToLm = new RevertIntToLm();
    }

    function test_IntToRoman() public view{
        uint256 input = 1008958;
        // string memory expected = "LVIII";
        string memory result = revertIntToLm.intToRoman(input);
        console2.log(unicode"转换后的结果是:", result);
        // assertEq(result, expected);
    }
}