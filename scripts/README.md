# NFT Market 自动化脚本

这是一套全自动化的JavaScript脚本，用于在NFT市场进行上架和购买操作。脚本支持铸造新NFT、授权、上架、购买等完整流程。

## 功能特性

- 🎨 **自动铸造NFT**: 可以铸造新的NFT或使用现有NFT
- 🔐 **自动授权**: 自动授权NFT给市场合约
- 📋 **自动上架**: 设置价格和截止时间后自动上架
- 💰 **余额检查**: 自动检查ETH、代币和NFT余额
- ✅ **状态验证**: 验证上架状态和交易结果
- 🤖 **完全自动化**: 一键完成整个上架流程

## 安装依赖

```bash
cd scripts
npm install
```

## 环境变量配置

在运行脚本之前，请确保设置了以下环境变量：

```bash
export PRIVATE_KEY="your_private_key_here"
export RPC_URL="https://eth-sepolia.api.onfinality.io/public"  # 可选，有默认值
```

## 使用方法

### 1. 基本用法（铸造新NFT并上架）

```bash
node listNFT.js
```

默认参数：
- 价格：100 BASE tokens
- 有效期：7天
- 使用默认的tokenURI

### 2. 自定义参数上架新NFT

```bash
node listNFT.js --price 50 --days 3 --tokenURI "https://your-metadata-url.com"
```

### 3. 上架现有NFT

```bash
node listNFT.js --tokenId 1 --price 200 --days 14
```

### 4. 使用npm scripts

```bash
# 上架新NFT（默认参数）
npm run list-new

# 上架现有NFT
npm run list-existing
```

## 参数说明

| 参数 | 说明 | 默认值 | 示例 |
|------|------|--------|------|
| `--price` | NFT价格（BASE tokens） | 100 | `--price 50` |
| `--days` | 上架有效天数 | 7 | `--days 14` |
| `--tokenId` | 使用现有NFT的ID | null（铸造新NFT） | `--tokenId 1` |
| `--tokenURI` | NFT元数据URI | 默认IPFS链接 | `--tokenURI "https://..."` |

## 合约地址

脚本使用以下Sepolia测试网合约地址：

- **NFT Market**: `0x795fca927abf788ea74c14eadb1e0e646a274c93`
- **Base ERC20**: `0x73738f6645748bed9680aeb39bb4f5ab2aa3559b`
- **Base ERC721**: `0x82ce773c2c9b4feb8294fb036bc52ee7f2c66f46`

## 脚本执行流程

1. **初始化**: 连接到Sepolia网络，初始化合约实例
2. **余额检查**: 检查钱包的ETH、代币和NFT余额
3. **NFT准备**: 铸造新NFT或验证现有NFT所有权
4. **授权**: 授权NFT给市场合约（如果尚未授权）
5. **上架**: 调用市场合约的list函数上架NFT
6. **验证**: 检查上架状态，确认交易成功
7. **总结**: 显示完整的上架信息和交易详情

## 输出示例

```
🚀 NFT Listing Bot initialized
📍 Wallet Address: 0x302919d2a33c48e2bc82de4077a5427a3ef7e685
🌐 Network: Sepolia Testnet
🤖 Starting automated NFT listing process...
==================================================
💰 Wallet Balances:
   ETH: 0.123456789 ETH
   Token: 1000000.0 BASE
   NFTs: 2

🎨 Minting new NFT...
📄 Token URI: https://gateway.pinata.cloud/ipfs/bafkreidb6munmoilyyhaimrsyge5eedvsmdgfz2qs7zkj5vmdvfsgwqo3u
⏳ Transaction sent: 0x1234567890abcdef...
✅ NFT minted successfully!
🆔 New Token ID: 3

🔐 Approving NFT for market contract...
⏳ Approval transaction sent: 0xabcdef1234567890...
✅ NFT approved successfully!

📋 Listing NFT on marketplace...
💰 Price: 100 BASE tokens
⏰ Deadline: 8/26/2025, 9:53:11 PM
⏳ Listing transaction sent: 0xfedcba0987654321...
✅ NFT listed successfully!
🆔 Listing ID: 0x789abc...

📋 Listing Details:
   Seller: 0x302919d2a33c48e2bc82de4077a5427a3ef7e685
   Price: 100.0 BASE
   Deadline: 8/26/2025, 9:53:11 PM
   Token URI: https://gateway.pinata.cloud/ipfs/bafkreidb6munmoilyyhaimrsyge5eedvsmdgfz2qs7zkj5vmdvfsgwqo3u
   Status: Active ✅

==================================================
🎉 Automated NFT listing completed successfully!
📊 Summary:
   Token ID: 3
   Listing ID: 0x789abc...
   Transaction: 0xfedcba0987654321...
   Price: 100 BASE tokens
   Expires: 8/26/2025, 9:53:11 PM
```

## 错误处理

脚本包含完善的错误处理机制：

- ✅ 检查环境变量是否设置
- ✅ 验证NFT所有权
- ✅ 检查授权状态
- ✅ 验证交易结果
- ✅ 提供详细的错误信息

## 注意事项

1. **私钥安全**: 请妥善保管私钥，不要在代码中硬编码
2. **测试网络**: 当前配置为Sepolia测试网，请确保使用测试网ETH
3. **Gas费用**: 每次操作需要消耗一定的ETH作为Gas费
4. **网络延迟**: 交易确认可能需要几秒到几分钟时间
5. **合约地址**: 请确认合约地址正确，避免资产损失

## 技术栈

- **ethers.js v6**: 以太坊交互库
- **Node.js**: JavaScript运行环境
- **Sepolia**: 以太坊测试网络

---

# NFT 购买脚本 (buyNFT.js)

自动化购买NFT的脚本，支持余额检查、授权和购买验证等功能。

## 购买脚本功能

- 💰 **余额检查**: 自动检查ETH、代币和NFT余额
- 📋 **上架信息**: 获取NFT的详细上架信息
- 🔐 **自动授权**: 自动授权代币给市场合约
- 🛒 **自动购买**: 执行购买交易并验证结果
- ✅ **购买验证**: 确认NFT所有权转移和上架状态更新

## 购买脚本使用方法

### 1. 基本购买命令

```bash
node buyNFT.js <tokenId>
```

### 2. 使用环境变量

```bash
PRIVATE_KEY=your_private_key node buyNFT.js 1755613417
```

### 3. 使用npm scripts

```bash
# 购买NFT
npm run buy 1755613417
# 或者
npm run buy-nft 1755613417
```

## 购买脚本输出示例

```
🛒 NFT Buying Bot initialized
📍 Wallet Address: 0x302919d2a33c48e2bc82de4077a5427a3ef7e685
🌐 Network: Sepolia Testnet
🤖 Starting automated NFT purchase process...
==================================================
💰 Wallet Balances:
   ETH: 3.039177305862039995 ETH
   Token: 1000000.0 BASE
   NFTs: 4

📋 Getting listing info for Token ID: 1755613417
📊 Listing Details:
   Seller: 0x1234567890123456789012345678901234567890
   Price: 100.0 BASE
   Deadline: 8/26/2025, 10:13:27 PM
   Token URI: https://gateway.pinata.cloud/ipfs/...
   Status: Active ✅

🔐 Checking token approval...
✅ Token approval confirmed: 1000000.0 BASE

🛒 Purchasing NFT...
✅ NFT purchased successfully!
   Transaction Hash: 0xabcdef...
   Gas Used: 150000

🔍 Verifying purchase...
📊 Purchase Verification:
   New Owner: 0x302919d2a33c48e2bc82de4077a5427a3ef7e685
   Your Address: 0x302919d2a33c48e2bc82de4077a5427a3ef7e685
   Ownership Match: ✅
   Listing Active: ✅ Deactivated

🎉 Purchase completed successfully!
```

---

# 代币转账脚本 (transferToken.js)

自动化 BASE 代币转账脚本，支持从一个钱包向另一个钱包转账代币。

## 功能特性

- ✅ **余额检查**: 自动检查发送方和接收方余额
- ✅ **安全验证**: 转账前验证余额是否充足
- ✅ **自动转账**: 执行代币转账交易
- ✅ **结果验证**: 转账完成后验证结果
- ✅ **详细日志**: 提供完整的转账过程日志

## 使用方法

### 基本命令
```bash
# 转账 100 个 BASE 代币
FROM_PRIVATE_KEY=source_wallet_key TO_ADDRESS=target_address node transferToken.js 100

# 转账 200 个 BASE 代币
FROM_PRIVATE_KEY=source_wallet_key TO_ADDRESS=target_address node transferToken.js 200
```

### 环境变量
- `FROM_PRIVATE_KEY`: 发送方钱包私钥（必需）
- `TO_ADDRESS`: 接收方钱包地址（必需）
- `RPC_URL`: 自定义 RPC 端点（可选）

### npm scripts
```bash
# 使用 npm 运行
npm run transfer
npm run transfer-token
```

## 转账脚本输出示例

```
💸 Token Transfer Bot initialized
📤 From Address: 0x302919d2a33c48e2bc82de4077a5427a3ef7e685
📥 To Address: 0x0C970AE3955c58A436AD900B63888AE626e4Fe6e
🌐 Network: Sepolia Testnet
🤖 Starting automated token transfer process...
==================================================
💰 Current Balances:
   From (0x302919d2a33c48e2bc82de4077a5427a3ef7e685): 1000000.0 BASE
   To (0x0C970AE3955c58A436AD900B63888AE626e4Fe6e): 0.0 BASE

💸 Transferring 100 BASE tokens...
📝 Transaction submitted: 0x1234567890abcdef...
⏳ Waiting for confirmation...
✅ Transfer completed!
   Transaction Hash: 0x1234567890abcdef...
   Block Number: 12345678
   Gas Used: 65000

🔍 Verifying transfer...
💰 Current Balances:
   From (0x302919d2a33c48e2bc82de4077a5427a3ef7e685): 999900.0 BASE
   To (0x0C970AE3955c58A436AD900B63888AE626e4Fe6e): 100.0 BASE

📊 Transfer Verification:
   Expected Amount: 100 BASE
   Recipient Balance: 100.0 BASE

🎉 Transfer completed successfully!
==================================================
```

---

# TheGraph 查询

项目包含完整的TheGraph查询语句，用于在Playground中查询NFT市场数据。

## 查询文件

查看 `thegraph-queries.md` 文件获取完整的GraphQL查询语句，包括：

- 📊 所有NFT上架信息查询
- 👤 特定用户的上架NFT查询
- 💰 所有NFT销售记录查询
- 📈 特定NFT的交易历史查询
- 🔍 活跃的NFT上架查询
- 💲 价格范围内的NFT查询
- ⏰ 最近的市场活动查询
- 🛒 用户购买历史查询
- 📊 市场统计信息查询
- 📅 特定时间段的交易查询

## 使用TheGraph Playground

1. 访问 [thegraph.com](https://thegraph.com/)
2. 找到你的子图项目
3. 复制 `thegraph-queries.md` 中的查询语句
4. 在Playground中执行查询
5. 查看返回的NFT市场数据

## 支持与反馈

如果遇到问题或有改进建议，请提交Issue或Pull Request。