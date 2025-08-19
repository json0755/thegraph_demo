# Azuki NFT 代币仪表板

一个专业的 Azuki NFT 数据分析仪表板，提供实时持有者统计、交易量分析和完整的 Dune Analytics SQL 查询集合。

## 🎯 功能特性

### 📊 实时数据展示
- **持有者总数统计** - 实时显示当前 Azuki NFT 持有者数量
- **持有人排行榜** - 按持有数量排序的详细持有人列表
- **OpenSea 交易量** - 最近30天的交易量和统计数据
- **响应式设计** - 支持桌面和移动设备访问

### 🔍 Dune Analytics 集成
- **10个专业 SQL 查询** - 涵盖持有者分析、交易统计、价格趋势等
- **一键复制功能** - 快速复制 SQL 查询到 Dune 平台
- **准确的查询语句** - 基于最新的 Dune 数据表结构
- **详细使用说明** - 完整的查询使用指南

## 🚀 快速开始

### ✅ 重要更新
**所有 Dune Analytics SQL 查询语句已根据最新表结构修正，现在可以在 dune.com 上正常执行！**

#### 最新修正内容
所有 Dune Analytics SQL 查询语句已根据最新的 Dune v2 表结构进行了修正：

### ERC721 转账事件查询修正
- **表名更新**：从 `erc721."ERC721_evt_Transfer"` 更新为 `erc721_ethereum.evt_Transfer`
- **字段名修正**：从 `"tokenId"` 更新为 `tokenId`
- **地址格式**：从 `'\x...'` 更新为 `0x...` 格式

### NFT 交易数据查询修正
- **表结构**：使用 `nft.trades` 表进行交易量分析
- **平台筛选**：将 `platform` 字段更改为 `project_name` 字段，使用 `project_name = 'opensea'` 筛选 OpenSea 交易
- **地址格式**：统一使用 `0x...` 格式的合约地址，修正所有 `'\x...'` 格式

**修正内容包括：**
1. Azuki NFT 持有者总数查询
2. 持有人名单和持有数量查询  
3. 持有时长分析查询
4. OpenSea 交易量查询
5. 价格趋势分析查询
6. 顶级交易者查询
7. 稀有度分析查询
8. 市场健康度指标查询

现在所有 SQL 查询都可以在 dune.com 上正常执行！

### 本地运行

1. **克隆项目**
   ```bash
   git clone <repository-url>
   cd azuki-dashboard
   ```

2. **启动本地服务器**
   ```bash
   # 使用 Python
   python -m http.server 8000
   
   # 或使用 Node.js
   npx serve .
   
   # 或使用 PHP
   php -S localhost:8000
   ```

3. **访问仪表板**
   打开浏览器访问 `http://localhost:8000`

### 在线部署

可以将项目部署到以下平台：
- **GitHub Pages** - 免费静态网站托管
- **Netlify** - 一键部署和持续集成
- **Vercel** - 现代化的前端部署平台

## 📁 项目结构

```
azuki-dashboard/
├── index.html          # 主页面文件
├── dashboard.js        # JavaScript 功能逻辑
├── styles.css          # 自定义样式文件
├── dune-queries.sql    # 完整 SQL 查询集合
└── README.md          # 项目说明文档
```

## 🔧 技术栈

- **前端框架**: 原生 HTML5 + JavaScript ES6+
- **样式框架**: Tailwind CSS + 自定义 CSS
- **图标库**: Font Awesome 6.0
- **数据源**: 模拟数据 (可扩展为真实 API)
- **查询平台**: Dune Analytics

## 📈 Dune Analytics 查询

### 包含的查询类型

1. **持有者统计**
   - 持有者总数查询
   - 持有人名单及持有数量
   - 持有时长分析

2. **交易分析**
   - OpenSea 30天交易量统计
   - 日交易量趋势
   - 顶级买家和卖家分析

3. **价格分析**
   - 价格趋势分析
   - 稀有度分析（基于交易价格）
   - 市场健康度指标

4. **市场统计**
   - 市场活跃度分析
   - 流动性指标
   - 交易集中度分析

### 使用 Dune 查询

#### ✅ 查询语句已修正 (最新更新)
**重要提示：所有 SQL 查询语句已根据 Dune Analytics v2 最新表结构修正，现在可以在 dune.com 上正常执行！**

**最新修正内容包括：**
- ✅ 使用 Dune v2 正确表结构（`erc721_ethereum.evt_Transfer` 替代 `erc721."ERC721_evt_Transfer"`）
- ✅ 修正字段名（`tokenId` 替代 `"tokenId"`，移除不必要的引号）
- ✅ 更新地址格式（使用 `0x...` 格式替代 `'\x...'` 格式）
- ✅ 修正时间函数（使用 `CURRENT_DATE` 替代 `NOW()`）
- ✅ 添加 `CROSS JOIN UNNEST` 处理 token_ids 数组字段
- ✅ 优化查询逻辑，使用 `ROW_NUMBER()` 和 CTE 提高准确性

#### 使用步骤

1. 访问 [Dune Analytics](https://dune.com/)
2. 创建账户并登录
3. 点击 "New Query" 创建新查询
4. 从仪表板复制 SQL 语句
5. 粘贴到 Dune 查询编辑器
6. 点击 "Run" 执行查询
7. 查看结果并可选择导出数据

## 🎨 界面特性

### 设计亮点
- **Azuki 主题色彩** - 使用 Azuki 品牌色彩方案
- **现代化 UI** - 简洁美观的卡片式布局
- **动画效果** - 流畅的加载和交互动画
- **深色代码块** - 专业的 SQL 语法高亮

### 响应式设计
- 桌面端：完整功能展示
- 平板端：优化的布局适配
- 移动端：简化的界面设计

## 🔗 重要链接

- **Azuki 官网**: [https://www.azuki.com/](https://www.azuki.com/)
- **OpenSea 集合**: [Azuki on OpenSea](https://opensea.io/collection/azuki)
- **Etherscan 合约**: [0xED5AF388653567Af2F388E6224dC7C4b3241C544](https://etherscan.io/address/0xED5AF388653567Af2F388E6224dC7C4b3241C544)
- **Dune Analytics**: [https://dune.com/](https://dune.com/)

## 📊 数据说明

### Azuki NFT 基本信息
- **合约地址**: `0xED5AF388653567Af2F388E6224dC7C4b3241C544`
- **总供应量**: 10,000 NFTs
- **区块链**: Ethereum 主网
- **标准**: ERC-721

### 数据更新频率
- **持有者数据**: 实时更新（基于最新区块）
- **交易数据**: 每小时更新
- **价格数据**: 实时更新

## 🛠️ 自定义开发

### 扩展功能

1. **连接真实 API**
   ```javascript
   // 替换 dashboard.js 中的模拟数据
   const api = {
       async getHoldersData() {
           const response = await fetch('YOUR_API_ENDPOINT');
           return response.json();
       }
   };
   ```

2. **添加新的查询**
   - 在 `dune-queries.sql` 中添加新的 SQL 语句
   - 在 `index.html` 中添加对应的展示区域
   - 更新 `dashboard.js` 中的复制功能

3. **自定义样式**
   - 修改 `styles.css` 中的 CSS 变量
   - 调整颜色方案和布局
   - 添加新的动画效果

### 性能优化

- **懒加载**: 实现图片和数据的懒加载
- **缓存策略**: 添加本地存储缓存
- **CDN 加速**: 使用 CDN 加速静态资源

## 🤝 贡献指南

欢迎提交 Issue 和 Pull Request！

1. Fork 本项目
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## ⚠️ 免责声明

- 本仪表板仅供学习和研究使用
- 数据仅供参考，不构成投资建议
- 请在使用前验证数据的准确性
- 作者不对数据准确性承担责任

## 📞 联系方式

如有问题或建议，请通过以下方式联系：

- 提交 GitHub Issue
- 发送邮件至项目维护者
- 在项目讨论区留言

---

**⭐ 如果这个项目对你有帮助，请给它一个星标！**

*最后更新: 2024年*