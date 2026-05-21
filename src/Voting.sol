// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

/**
    创建一个名为Voting的合约，包含以下功能：
    一个mapping来存储候选人的得票数
    一个vote函数，允许用户投票给某个候选人
    一个getVotes函数，返回某个候选人的得票数
    一个resetVotes函数，重置所有候选人的得票数
 */
contract Voting {

    //候选人名单数组
    string[] public candidates;
    mapping(string => uint256) public votesReceived;
    // 3. 记录哪些地址已经投过票（防止重复投票的防刷票机制）
    mapping(address => bool) public hasVoted; 

    // 构造函数：在部署合约时，初始化候选人名单
    constructor(string[] memory _candidates) {
        candidates = _candidates;
    }
    function vote(string memory _candidate) public {
            // 检查1：确保该地址还没有投过票
            require(!hasVoted[msg.sender], "You have already voted!");
            // 检查2：确保投票给的是有效的候选人
            require(isValidCandidate(_candidate), "Invalid candidate!");
              // 执行投票：票数 +1
            votesReceived[_candidate] += 1;
            
            // 标记该地址已投票
            hasVoted[msg.sender] = true;
    }

    function getVotes(string memory _candidate) public view returns (uint256) {
        return votesReceived[_candidate];
    }

    function resetVotes() public {
        for (uint256 i = 0; i < candidates.length; i++) {
            votesReceived[candidates[i]] = 0;
        }
    }

    // 辅助函数：检查候选人是否有效
    function isValidCandidate(string memory _candidate) internal view returns(bool) {
        for (uint256 i = 0; i < candidates.length; i++) {
            if (keccak256(abi.encodePacked(candidates[i])) == keccak256(abi.encodePacked(_candidate))) {
                return true;
            }

        }
        return false;
    }
}