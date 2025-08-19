# NFTMarket + TheGraph 部署指南

## 1. 环境配置

### 1.1 配置环境变量
编辑 `.env` 文件，填入以下信息：

```bash
# 1. 获取Sepolia RPC URL
# 访问 https://infura.io 或 https://alchemy.com 获取免费的RPC URL
RPC_URL=https://sepolia.infura.io/v3/YOUR_PROJECT_ID

# 2. 设置部署私钥
# 确保该账户有足够的Sepolia ETH用于部署
PRIVATE_KEY=0x...

# 3. Etherscan API Key (可选，用于合约验证)
# 访问 https://etherscan.io/apis 获取
ETHERSCAN_API_KEY=YOUR_API_KEY

# 4. TheGraph配置
# 访问 https://thegraph.com/studio 获取
GRAPH_ACCESS_TOKEN=YOUR_ACCESS_TOKEN
SUBGRAPH_NAME=your-username/nft-market
```

### 1.2 获取测试ETH
访问 [Sepolia Faucet](https://sepoliafaucet.com/) 获取测试ETH

## 2. 合约部署

### 2.1 安装依赖
```bash
# 安装Foundry (如果未安装)
curl -L https://foundry.paradigm.xyz | bash
foundryup

# 安装TheGraph CLI
npm install -g @graphprotocol/graph-cli
```

### 2.2 编译合约
```bash
forge build
```

### 2.3 运行测试
```bash
forge test
```

### 2.4 部署到Sepolia
```bash
# 部署合约
forge script script/DeployNFTMarket.s.sol:DeployNFTMarket --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast

# 验证合约 (可选)
forge verify-contract <CONTRACT_ADDRESS> src/NFTMarket.sol:NFTMarket --chain sepolia --etherscan-api-key $ETHERSCAN_API_KEY
```

### 2.5 更新环境变量
部署成功后，将合约地址填入 `.env` 文件：
```bash
NFT_MARKET_ADDRESS=0x...
BASE_ERC20_ADDRESS=0x...
BASE_ERC721_ADDRESS=0x...
```

## 3. TheGraph部署

### 3.1 更新subgraph配置
编辑 `subgraph/subgraph.yaml`，更新：
- `address`: NFTMarket合约地址
- `startBlock`: 部署区块号

### 3.2 安装依赖
```bash
cd subgraph
npm install
```

### 3.3 生成代码
```bash
npm run codegen
```

### 3.4 构建subgraph
```bash
npm run build
```

### 3.5 部署到TheGraph Studio
```bash
# 登录
graph auth --studio $GRAPH_ACCESS_TOKEN

# 部署
npm run deploy
```

## 4. 测试验证

### 4.1 合约交互测试
```bash
# 铸造NFT
cast send $BASE_ERC721_ADDRESS "mint(address,uint256)" $YOUR_ADDRESS 1 --rpc-url $RPC_URL --private-key $PRIVATE_KEY

# 授权NFTMarket
cast send $BASE_ERC721_ADDRESS "approve(address,uint256)" $NFT_MARKET_ADDRESS 1 --rpc-url $RPC_URL --private-key $PRIVATE_KEY

# 上架NFT
cast send $NFT_MARKET_ADDRESS "list(address,uint256,address,uint256,uint256)" $BASE_ERC721_ADDRESS 1 0x0000000000000000000000000000000000000000 1000000000000000000 $(($(date +%s) + 86400)) --rpc-url $RPC_URL --private-key $PRIVATE_KEY
```

### 4.2 GraphQL查询测试
访问TheGraph Studio查询面板，测试以下查询：

```graphql
{
  lists(first: 10) {
    id
    nft
    tokenId
    seller
    price
    active
    blockTimestamp
  }
  
  solds(first: 10) {
    id
    buyer
    fee
    list {
      seller
      price
    }
  }
  
  marketStats(id: "market-stats") {
    totalListings
    totalSales
    totalVolume
    activeListings
  }
}
```

## 5. 常见问题

### 5.1 部署失败
- 检查私钥格式是否正确
- 确保账户有足够的ETH
- 检查RPC URL是否可用

### 5.2 TheGraph同步问题
- 确保合约地址和起始区块正确
- 检查事件是否正确触发
- 查看TheGraph Studio的同步状态

### 5.3 查询无数据
- 确保有交易触发了相关事件
- 检查subgraph是否同步完成
- 验证mapping逻辑是否正确