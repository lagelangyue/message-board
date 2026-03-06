# MessageBoard - 链上留言板

一个简单、安全、gas 友好的 Solidity 留言板合约，支持：

- 任何人发布留言（限 280 字符）
- 用户删除自己的留言
- 按用户查看所有留言
- 通过全局唯一 ID 查询单条留言
- 事件监听（MessagePosted）

## 技术栈

- Solidity ^0.8.18
- Foundry（测试、部署、脚本）
- 部署网络：Sepolia 测试网

## 合约地址（Sepolia）

**0x57B1eD92BDe4763d6cd42050F5B484FA5D9706d9**  
[在 Sepolia Etherscan 查看](https://sepolia.etherscan.io/address/0x57B1eD92BDe4763d6cd42050F5B484FA5D9706d9#code)

## 快速开始

### 安装 Foundry

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```
