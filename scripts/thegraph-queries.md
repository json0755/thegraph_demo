# TheGraph 查询语句

本文档包含用于在 TheGraph Playground 中查询 NFT 市场数据的 GraphQL 查询语句。

## 🔗 TheGraph Playground 链接

访问 [TheGraph Playground](https://thegraph.com/hosted-service/subgraph/your-subgraph-name) 来执行这些查询。

## 📊 查询语句

### 1. 查询所有NFT上架信息

```graphql
query GetAllListings {
  listings(first: 10, orderBy: timestamp, orderDirection: desc) {
    id
    seller
    nftAddress
    tokenId
    tokenURL
    payToken
    price
    deadline
    active
    timestamp
    blockNumber
    transactionHash
  }
}
```

### 2. 查询特定用户的上架NFT

```graphql
query GetUserListings($seller: String!) {
  listings(where: { seller: $seller }, orderBy: timestamp, orderDirection: desc) {
    id
    seller
    nftAddress
    tokenId
    tokenURL
    payToken
    price
    deadline
    active
    timestamp
    blockNumber
    transactionHash
  }
}
```

**变量示例：**
```json
{
  "seller": "0x302919d2a33c48e2bc82de4077a5427a3ef7e685"
}
```

### 3. 查询所有NFT销售记录

```graphql
query GetAllSales {
  sales(first: 10, orderBy: timestamp, orderDirection: desc) {
    id
    buyer
    seller
    nftAddress
    tokenId
    price
    fee
    timestamp
    blockNumber
    transactionHash
  }
}
```

### 4. 查询特定NFT的交易历史

```graphql
query GetNFTHistory($nftAddress: String!, $tokenId: String!) {
  listings(where: { nftAddress: $nftAddress, tokenId: $tokenId }) {
    id
    seller
    price
    deadline
    active
    timestamp
    transactionHash
  }
  sales(where: { nftAddress: $nftAddress, tokenId: $tokenId }) {
    id
    buyer
    seller
    price
    fee
    timestamp
    transactionHash
  }
}
```

**变量示例：**
```json
{
  "nftAddress": "0x82ce773c2c9b4feb8294fb036bc52ee7f2c66f46",
  "tokenId": "1755613417"
}
```

### 5. 查询活跃的NFT上架（可购买）

```graphql
query GetActiveListings {
  listings(where: { active: true }, orderBy: price, orderDirection: asc) {
    id
    seller
    nftAddress
    tokenId
    tokenURL
    price
    deadline
    timestamp
  }
}
```

### 6. 查询价格范围内的NFT

```graphql
query GetListingsByPriceRange($minPrice: String!, $maxPrice: String!) {
  listings(
    where: { 
      active: true, 
      price_gte: $minPrice, 
      price_lte: $maxPrice 
    },
    orderBy: price,
    orderDirection: asc
  ) {
    id
    seller
    nftAddress
    tokenId
    tokenURL
    price
    deadline
    timestamp
  }
}
```

**变量示例：**
```json
{
  "minPrice": "50000000000000000000",
  "maxPrice": "200000000000000000000"
}
```

### 7. 查询最近的市场活动

```graphql
query GetRecentActivity {
  listings(first: 5, orderBy: timestamp, orderDirection: desc) {
    id
    seller
    tokenId
    price
    timestamp
    transactionHash
  }
  sales(first: 5, orderBy: timestamp, orderDirection: desc) {
    id
    buyer
    seller
    tokenId
    price
    fee
    timestamp
    transactionHash
  }
}
```

### 8. 查询用户的购买历史

```graphql
query GetUserPurchases($buyer: String!) {
  sales(where: { buyer: $buyer }, orderBy: timestamp, orderDirection: desc) {
    id
    buyer
    seller
    nftAddress
    tokenId
    price
    fee
    timestamp
    blockNumber
    transactionHash
  }
}
```

**变量示例：**
```json
{
  "buyer": "0x302919d2a33c48e2bc82de4077a5427a3ef7e685"
}
```

### 9. 查询市场统计信息

```graphql
query GetMarketStats {
  marketStats(first: 1) {
    id
    totalListings
    totalSales
    totalVolume
    averagePrice
    lastUpdated
  }
}
```

### 10. 查询特定时间段的交易

```graphql
query GetTransactionsByTimeRange($startTime: String!, $endTime: String!) {
  sales(
    where: { 
      timestamp_gte: $startTime, 
      timestamp_lte: $endTime 
    },
    orderBy: timestamp,
    orderDirection: desc
  ) {
    id
    buyer
    seller
    tokenId
    price
    timestamp
    transactionHash
  }
}
```

**变量示例：**
```json
{
  "startTime": "1735689600",
  "endTime": "1735776000"
}
```

## 📝 使用说明

1. **访问 TheGraph Playground**：打开 [thegraph.com](https://thegraph.com/) 并找到你的子图
2. **复制查询语句**：从上面选择需要的查询语句复制到 Playground
3. **设置变量**：如果查询需要变量，在 Playground 的变量面板中添加相应的 JSON
4. **执行查询**：点击播放按钮执行查询
5. **查看结果**：在右侧面板查看返回的数据

## 🔧 合约地址 (Sepolia 测试网)

- **NFT Market**: `0x795fca927abf788ea74c14eadb1e0e646a274c93`
- **Payment Token**: `0x73738f6645748bed9680aeb39bb4f5ab2aa3559b`
- **NFT Contract**: `0x82ce773c2c9b4feb8294fb036bc52ee7f2c66f46`

## 💡 提示

- 价格以 wei 为单位存储，需要除以 10^18 转换为 ETH/Token 单位
- 时间戳为 Unix 时间戳格式
- 地址需要使用小写格式进行查询
- 可以根据需要调整 `first` 参数来限制返回结果数量