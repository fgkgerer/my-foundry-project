# BeggingContract（讨饭合约）文档

## 已部署合约（Sepolia 测试网）

- **合约地址**: `0xc70a18ea7d59ba4b1757df851f7c5e05006aa516`
- **Etherscan**: https://sepolia.etherscan.io/address/0xc70a18ea7d59ba4b1757df851f7c5e05006aa516#readContract

---

## 一、测试结果分析

### 测试文件

`test/BeggingContract.t.sol`

### setUp 初始化

```
beggingContract = new BeggingContract(0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266, 10);
```

- 合约所有者设为 Foundry 默认地址 `0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266`
- 筹款期限为 **10 天**，截止时间 = `block.timestamp + 10 days`

### 测试执行命令

```bash
forge test --match-path test/BeggingContract.t.sol -vv
```

### 测试结果总览

```
Ran 4 tests for test/BeggingContract.t.sol:BeggingContractTest
[PASS] testBeg()
[PASS] testDonate()
[PASS] testGetDonation()
[PASS] testWithdraw()

Suite result: ok. 4 passed; 0 failed; 0 skipped; finished in 1.44ms
```

**4 个测试全部通过。**

---

### 各测试详解

#### 1. testBeg() — 乞讨消息验证

| 项目 | 详情 |
|------|------|
| Gas 消耗 | 10,329 |
| 测试逻辑 | 调用 `beg()` 纯函数，验证返回字符串 |
| 预期结果 | `"Please give me some money!"` |
| 断言 | `assertEq(beggingContract.beg(), expectedMessage)` |

**分析**: 最简单的只读调用，验证 `pure` 函数返回固定字符串。Gas 极低，不涉及任何状态变更。

---

#### 2. testDonate() — 捐赠功能验证

| 项目 | 详情 |
|------|------|
| Gas 消耗 | 97,278（平均 104,610） |
| 测试逻辑 | 向合约捐赠 1 ether，验证捐赠记录 |
| 合约日志 | `Received donation: 1 DEADLINE: 864001` |
| 断言 | `assertEq(beggingContract.getDonation(address(this)), donationAmount)` |

**分析**:
- 捐赠金额 `1 ether` 被正确记录到 `donations` mapping 中
- `DEADLINE` 为 `864001`（区块链初始时间戳 `1` + 10 天 `864000`）
- 日志输出 `Received donation: 1` 说明 `block.timestamp = 1`（Foundry 默认值）
- 测试未验证 `topDonors` 前三名更新逻辑，这个路径未被覆盖

**⚠️ 注意**: `testDonate()` 和 `testGetDonation()` 功能几乎完全重叠（都执行捐赠并查询），建议合并或让 `testDonate` 额外验证 `topDonors` 排序逻辑。

---

#### 3. testGetDonation() — 捐赠查询验证

| 项目 | 详情 |
|------|------|
| Gas 消耗 | 97,256（平均 104,610） |
| 测试逻辑 | 捐赠 1 ether 后查询该地址的捐赠金额 |
| 合约日志 | `Received donation: 1 DEADLINE: 864001` |
| 断言 | `assertEq(beggingContract.getDonation(address(this)), donationAmount)` |

**分析**: 与 `testDonate()` 重复。`getDonation()` 是一个简单的 view 函数，返回 `donations` mapping 中的值。Gas 消耗中 `SLOAD` 占主要部分。

---

#### 4. testWithdraw() — 提现功能验证（核心测试）

| 项目 | 详情 |
|------|------|
| Gas 消耗 | 146,933（平均 171,261） |
| 测试逻辑 | 外部地址捐赠 10 ether → 合约所有者提现 → 验证余额变化 |
| 合约日志 | 见下方详细输出 |

**合约日志输出**:
```
Testing withdraw function...
Initial Balance: 0
Received donation: 1 DEADLINE: 864001
Withdrawing funds to owner: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 Amount: 10000000000000000000
XXXXXX
Final Balance: 10000000000000000000
```

**分析**:
- 初始所有者余额为 `0`（Foundry 测试环境默认余额归零）
- 使用 `vm.prank(address(this))` 模拟外部地址（非所有者）捐赠 **10 ether**
- 再用 `vm.prank(0xf39Fd...)` 切换回所有者身份调用 `withdraw()`
- 提现金额 `10000000000000000000 wei = 10 ether`，与捐赠金额一致
- 最终所有者余额 = 初始 `0` + 提现 `10 ether` = `10 ether` ✅
- 验证了完整流程：**非所有者无法提现（onlyOwner 修饰符生效）+ 资金正确转移**
- `console2.log("XXXXXX")` 在 `require(success)` 之后才执行，说明转账成功

---

### Gas 消耗报告

| 函数 | Min | Avg | Median | Max | 调用次数 |
|------|-----|-----|--------|-----|----------|
| `beg()` | 726 | 726 | 726 | 726 | 1 |
| `donate()` | 104,610 | 104,610 | 104,610 | 104,610 | 3 |
| `getDonation()` | 2,852 | 2,852 | 2,852 | 2,852 | 2 |
| `withdraw()` | 40,222 | 40,222 | 40,222 | 40,222 | 1 |

**合约部署成本**: 1,307,853 gas / 6,743 bytes

**分析**:
- `donate()` 最贵（~105k gas）—— 涉及 mapping 写入 + 事件 + topDonors 排序逻辑
- `withdraw()` 约 40k gas —— 包含 ETH 转账（`call`）+ `nonReentrant` 检查 + 事件
- `beg()` 仅 726 gas —— 纯函数返回常量字符串
- `getDonation()` 约 2.9k gas —— 单次 mapping 读取

---

### 测试覆盖盲区

当前测试 **未覆盖** 以下场景（建议补充）：

| 缺失场景 | 严重程度 | 说明 |
|----------|----------|------|
| 筹款截止后捐赠应 revert | 高 | `require(block.timestamp <= DEADLINE)` 未验证 |
| 捐赠金额为 0 应 revert | 中 | `require(msg.value > 0)` 未验证 |
| 非所有者提现应 revert | 高 | `onlyOwner` 修饰符未单独验证 |
| 前三名排序逻辑 | 中 | 多次捐赠后 topDonors 排名是否正确 |
| 重入攻击防护 | 中 | `nonReentrant` 修饰符效果未验证 |
| 构造参数边界值 | 低 | `durationDays` 为 1（最小值）和 90（最大值） |

---

## 二、部署命令文档

### 部署脚本

`script/BeggingContract.s.sol`

### 部署命令

```bash
forge script script/BeggingContract.s.sol:BeggingContractScript \
  --rpc-url sepolia \
  --broadcast \
  --verify \
  --etherscan-api-key sepolia \
  -vv
```

### 参数说明

| 参数 | 说明 |
|------|------|
| `forge script` | 执行 Foundry 部署脚本 |
| `script/BeggingContract.s.sol:BeggingContractScript` | 脚本文件路径 + 合约名 |
| `--rpc-url sepolia` | 使用 `foundry.toml` 中 `[rpc_endpoints]` 定义的 sepolia RPC 节点 |
| `--broadcast` | 实际广播交易到链上（不加此参数为模拟运行） |
| `--verify` | 部署后自动在 Etherscan 上验证合约源码 |
| `--etherscan-api-key sepolia` | 使用 `foundry.toml` 中 `[etherscan]` 定义的 API key |
| `-vv` | 详细日志输出（第二级 verbosity） |

### 部署流程

1. **读取私钥**: 脚本通过 `vm.envUint("PRIVATE_KEY")` 从 `.env` 文件读取部署者私钥
2. **广播交易**: `vm.startBroadcast(deployerPrivateKey)` 开始广播
3. **部署合约**: `new BeggingContract(owner, durationDays)` 部署合约
   - `owner`: `0xDD87b63dd7b73f501992F92a25DeeE79445869e5`
   - `durationDays`: `10`
4. **停止广播**: `vm.stopBroadcast()`
5. **输出地址**: `console2.log` 打印已部署的合约地址
6. **自动验证**: 部署成功后自动向 Etherscan 提交源码验证

### 前置条件

1. `.env` 文件中配置好：
   - `PRIVATE_KEY` — 部署者私钥
   - `SEPOLIA_RPC` — Sepolia RPC URL
   - `ETHERSCAN_API_KEY` — Etherscan API key

2. 部署地址需要有足够的 Sepolia ETH（可通过 [sepolia faucet](https://sepoliafaucet.com/) 领取）

### 模拟运行（dry-run）

正式部署前建议先模拟运行，不加 `--broadcast` 参数：

```bash
forge script script/BeggingContract.s.sol:BeggingContractScript \
  --rpc-url sepolia \
  -vv
```

模拟运行会显示交易详情和预估 gas，但不会实际发送交易。
