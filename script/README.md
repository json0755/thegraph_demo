# NFTMarket 脚本使用指南

本目录包含了用于演示NFTMarket合约功能的Foundry脚本。

## 脚本列表

### 1. DeployNFTMarket.s.sol
部署所有合约到区块链网络。

### 2. ListNFTDemo.s.sol
演示NFT上架的完整流程，包括：
- 检查并mint NFT
- 授权NFTMarket合约
- 上架NFT
- 验证上架信息

### 3. BuyNFT.s.sol
演示购买NFT的完整流程，包括：
- 检查NFT上架信息
- 验证买家资产
- 授权代币支付
- 购买NFT
- 验证购买结果

### 4. ListNFT.s.sol
完整版的NFT上架脚本，包含更多详细信息和错误处理。

## 使用前准备

### 1. 环境配置
确保`.env`文件包含以下变量：
```bash
# 网络配置
RPC_URL=https://sepolia.infura.io/v3/your-api-key
PRIVATE_KEY=0x你的私钥
ETHERSCAN_API_KEY=你的etherscan-api-key

# 合约地址（部署后更新）
NFT_MARKET_ADDRESS=0x795fca927abf788ea74c14eadb1e0e646a274c93
BASE_ERC20_ADDRESS=0x73738f6645748bed9680aeb39bb4f5ab2aa3559b
BASE_ERC721_ADDRESS=0x82ce773c2c9b4feb8294fb036bc52ee7f2c66f46
```

### 2. 账户准备
- **卖家账户**：需要有一些ETH用于支付gas费用
- **买家账户**：需要有ETH和足够的ERC20代币

## 使用步骤

### 步骤1: 部署合约（如果还未部署）
```bash
forge script script/DeployNFTMarket.s.sol --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast --verify
```

### 步骤2: 上架NFT
```bash
# 使用简化版脚本
forge script script/ListNFTDemo.s.sol --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast

# 或使用完整版脚本
forge script script/ListNFT.s.sol --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast
```

### 步骤3: 购买NFT（使用不同的私钥）
```bash
# 确保买家有足够的ERC20代币
forge script script/BuyNFT.s.sol --rpc-url $RPC_URL --private-key $BUYER_PRIVATE_KEY --broadcast
```

## 本地测试

### 启动本地测试网
```bash
# 启动anvil本地节点
anvil
```

### 在本地测试网运行
```bash
# 部署合约
forge script script/DeployNFTMarket.s.sol --fork-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast

# 上架NFT
forge script script/ListNFTDemo.s.sol --fork-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast

# 购买NFT（使用不同账户）
forge script script/BuyNFT.s.sol --fork-url http://localhost:8545 --private-key 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d --broadcast
```

## 脚本参数说明

### NFT参数
- `TOKEN_ID`: NFT的ID，默认为1
- `PRICE`: NFT价格，默认为100个ERC20代币
- `DEADLINE`: 上架截止时间，默认为7-30天后

### 修改参数
你可以在脚本中修改这些参数：
```solidity
uint256 tokenId = 1;                    // 修改NFT ID
uint256 price = 50 * 10**18;            // 修改价格为50个代币
uint256 deadline = block.timestamp + 14 days; // 修改为14天有效期
```

## 常见问题

### 1. "You don't own this NFT"
- 确保使用正确的私钥
- 确保NFT已经mint给当前账户

### 2. "The contract is not authorized"
- 需要先调用`approve`授权NFTMarket合约
- 脚本会自动处理授权

### 3. "Token balance is insufficient"
- 买家需要有足够的ERC20代币
- 可以从部署者账户转移一些代币给买家

### 4. "Token authorization is insufficient"
- 买家需要授权NFTMarket合约花费代币
- 脚本会自动处理授权

## 查看结果

### Etherscan
脚本执行后，可以在Etherscan上查看：
- 交易记录
- 事件日志
- 合约状态变化

### 事件监听
成功的操作会触发以下事件：
- `Listed`: NFT上架事件
- `Sold`: NFT售出事件
- `Transfer`: NFT转移事件（ERC721标准）

## 高级用法

### 批量操作
可以修改脚本来批量mint和上架多个NFT：
```solidity
for (uint256 i = 1; i <= 10; i++) {
    nftContract.mint(msg.sender, i);
    nftContract.approve(address(nftMarket), i);
    nftMarket.list(address(nftContract), i, price, deadline);
}
```

### 自定义参数
可以通过环境变量传递自定义参数：
```bash
export TOKEN_ID=5
export PRICE=200
forge script script/ListNFTDemo.s.sol --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast
```

## 安全提醒

1. **私钥安全**：永远不要在代码中硬编码私钥
2. **测试先行**：在主网部署前先在测试网测试
3. **Gas费用**：注意Gas价格，避免过高费用
4. **合约验证**：确保合约地址正确
5. **授权管理**：定期检查和撤销不必要的授权