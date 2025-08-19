-- Azuki NFT Dashboard - Dune Analytics SQL 查询语句
-- 合约地址: 0xED5AF388653567Af2F388E6224dC7C4b3241C544
-- 查询日期: 2024年

-- =====================================================
-- 1. 查询 Azuki NFT 持有者总数
-- =====================================================

-- 查询当前持有者总数（去重）
WITH current_holders AS (
    SELECT 
        tokenId as token_id,
        "to" as current_owner,
        ROW_NUMBER() OVER (PARTITION BY tokenId ORDER BY evt_block_time DESC) as rn
    FROM erc721_ethereum.evt_Transfer
    WHERE contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
        AND "to" != 0x0000000000000000000000000000000000000000
)
SELECT 
    COUNT(DISTINCT current_owner) as total_holders,
    COUNT(*) as total_tokens,
    10000 as max_supply,
    ROUND(COUNT(DISTINCT current_owner) * 100.0 / 10000, 2) as holder_percentage
FROM current_holders
WHERE rn = 1;

-- =====================================================
-- 2. 查询 Azuki NFT 持有人名单（持有人地址和持有数量）
-- =====================================================

-- 查询持有人排行榜（按持有数量降序）
WITH current_holders AS (
    SELECT 
        tokenId as token_id,
        "to" as current_owner,
        ROW_NUMBER() OVER (PARTITION BY tokenId ORDER BY evt_block_time DESC) as rn
    FROM erc721_ethereum.evt_Transfer
    WHERE contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
        AND "to" != 0x0000000000000000000000000000000000000000
)
SELECT 
    current_owner as holder_address,
    COUNT(*) as nft_count,
    ROUND(COUNT(*) * 100.0 / 10000, 2) as percentage,
    MIN(token_id) as first_token_id,
    MAX(token_id) as last_token_id
FROM current_holders
WHERE rn = 1
GROUP BY current_owner
ORDER BY nft_count DESC
LIMIT 100;

-- =====================================================
-- 3. 查询最近30天在 OpenSea 的交易量
-- =====================================================

-- OpenSea 交易量统计（最近30天）
SELECT 
    DATE_TRUNC('day', block_time) as trade_date,
    COUNT(*) as daily_trades,
    COUNT(DISTINCT buyer) as unique_buyers,
    COUNT(DISTINCT seller) as unique_sellers,
    SUM(amount_usd) as daily_volume_usd,
    SUM(amount_original) as daily_volume_eth,
    AVG(amount_usd) as avg_price_usd,
    AVG(amount_original) as avg_price_eth,
    MIN(amount_usd) as min_price_usd,
    MAX(amount_usd) as max_price_usd
FROM nft.trades
WHERE nft_contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
    AND project = 'opensea'
    AND block_time >= CURRENT_DATE - INTERVAL '30' DAY
    AND amount_usd > 0
GROUP BY DATE_TRUNC('day', block_time)
ORDER BY trade_date DESC;

-- =====================================================
-- 4. 查询最近30天 OpenSea 交易量汇总
-- =====================================================

-- 最近30天总体交易统计
WITH trade_tokens AS (
    SELECT 
        buyer, seller, amount_usd, amount_original, token_id
    FROM nft.trades
    CROSS JOIN UNNEST(nft_token_ids_array) AS token_id
    WHERE nft_contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
        AND project_name = 'opensea'
        AND block_time >= CURRENT_DATE - INTERVAL '30' DAY
        AND amount_usd > 0
)
SELECT 
    COUNT(*) as total_trades,
    COUNT(DISTINCT buyer) as unique_buyers,
    COUNT(DISTINCT seller) as unique_sellers,
    COUNT(DISTINCT token_id) as unique_tokens_traded,
    SUM(amount_usd) as total_volume_usd,
    SUM(amount_original) as total_volume_eth,
    AVG(amount_usd) as avg_price_usd,
    AVG(amount_original) as avg_price_eth,
    MIN(amount_usd) as floor_price_usd,
    MAX(amount_usd) as ceiling_price_usd,
    -- 计算交易活跃度
    ROUND(COUNT(DISTINCT token_id) * 100.0 / 10000, 2) as trading_activity_percentage
FROM trade_tokens;

-- =====================================================
-- 5. 查询 Azuki NFT 价格趋势（最近7天）
-- =====================================================

-- 最近7天价格趋势
SELECT 
    DATE_TRUNC('hour', block_time) as price_time,
    COUNT(*) as hourly_trades,
    AVG(amount_usd) as avg_price_usd,
    AVG(amount_original) as avg_price_eth,
    MIN(amount_usd) as min_price_usd,
    MAX(amount_usd) as max_price_usd,
    SUM(amount_usd) as hourly_volume_usd
FROM nft.trades
WHERE nft_contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
    AND project_name = 'opensea'
    AND block_time >= CURRENT_DATE - INTERVAL '7' DAY
    AND amount_usd > 0
GROUP BY DATE_TRUNC('hour', block_time)
HAVING COUNT(*) > 0
ORDER BY price_time DESC;

-- =====================================================
-- 6. 查询 Azuki NFT 顶级交易者（买家）
-- =====================================================

-- 最近30天顶级买家
WITH buyer_trades AS (
    SELECT 
        buyer, amount_usd, amount_original, block_time, token_id
    FROM nft.trades
    CROSS JOIN UNNEST(nft_token_ids_array) AS token_id
    WHERE nft_contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
        AND project_name = 'opensea'
        AND block_time >= CURRENT_DATE - INTERVAL '30' DAY
        AND amount_usd > 0
)
SELECT 
    buyer as buyer_address,
    COUNT(*) as purchases,
    COUNT(DISTINCT token_id) as unique_tokens,
    SUM(amount_usd) as total_spent_usd,
    SUM(amount_original) as total_spent_eth,
    AVG(amount_usd) as avg_purchase_price_usd,
    MIN(amount_usd) as min_purchase_price_usd,
    MAX(amount_usd) as max_purchase_price_usd,
    MIN(block_time) as first_purchase,
    MAX(block_time) as last_purchase
FROM buyer_trades
GROUP BY buyer
ORDER BY total_spent_usd DESC
LIMIT 50;

-- =====================================================
-- 7. 查询 Azuki NFT 顶级交易者（卖家）
-- =====================================================

-- 最近30天顶级卖家
WITH seller_trades AS (
    SELECT 
        seller, amount_usd, amount_original, block_time, token_id
    FROM nft.trades
    CROSS JOIN UNNEST(nft_token_ids_array) AS token_id
    WHERE nft_contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
        AND project_name = 'opensea'
        AND block_time >= CURRENT_DATE - INTERVAL '30' DAY
        AND amount_usd > 0
)
SELECT 
    seller as seller_address,
    COUNT(*) as sales,
    COUNT(DISTINCT token_id) as unique_tokens_sold,
    SUM(amount_usd) as total_earned_usd,
    SUM(amount_original) as total_earned_eth,
    AVG(amount_usd) as avg_sale_price_usd,
    MIN(amount_usd) as min_sale_price_usd,
    MAX(amount_usd) as max_sale_price_usd,
    MIN(block_time) as first_sale,
    MAX(block_time) as last_sale
FROM seller_trades
GROUP BY seller
ORDER BY total_earned_usd DESC
LIMIT 50;

-- =====================================================
-- 8. 查询 Azuki NFT 稀有度分析
-- =====================================================

-- 基于交易价格的稀有度分析
WITH token_trades AS (
    SELECT 
        token_id, amount_usd, block_time
    FROM nft.trades
    CROSS JOIN UNNEST(nft_token_ids_array) AS token_id
    WHERE nft_contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
        AND project_name = 'opensea'
        AND block_time >= CURRENT_DATE - INTERVAL '90' DAY
        AND amount_usd > 0
)
SELECT 
    token_id,
    COUNT(*) as trade_count,
    AVG(amount_usd) as avg_price_usd,
    MIN(amount_usd) as min_price_usd,
    MAX(amount_usd) as max_price_usd,
    SUM(amount_usd) as total_volume_usd,
    MIN(block_time) as first_trade,
    MAX(block_time) as last_trade,
    -- 价格排名（稀有度指标）
    RANK() OVER (ORDER BY AVG(amount_usd) DESC) as price_rank
FROM token_trades
GROUP BY token_id
HAVING COUNT(*) >= 2  -- 至少交易过2次
ORDER BY avg_price_usd DESC
LIMIT 100;

-- =====================================================
-- 9. 查询 Azuki NFT 市场健康度指标
-- =====================================================

-- 市场健康度综合指标
WITH health_trades AS (
    SELECT 
        buyer, seller, amount_usd, token_id
    FROM nft.trades
    CROSS JOIN UNNEST(nft_token_ids_array) AS token_id
    WHERE nft_contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
        AND project_name = 'opensea'
        AND block_time >= CURRENT_DATE - INTERVAL '30' DAY
        AND amount_usd > 0
)
SELECT 
    -- 基础统计
    COUNT(*) as total_trades_30d,
    COUNT(DISTINCT buyer) as unique_buyers_30d,
    COUNT(DISTINCT seller) as unique_sellers_30d,
    COUNT(DISTINCT token_id) as unique_tokens_traded_30d,
    
    -- 价格指标
    AVG(amount_usd) as avg_price_30d,
    STDDEV(amount_usd) as price_volatility_30d,
    MIN(amount_usd) as floor_price_30d,
    MAX(amount_usd) as ceiling_price_30d,
    
    -- 流动性指标
    SUM(amount_usd) as total_volume_30d,
    SUM(amount_usd) / COUNT(*) as avg_trade_size,
    COUNT(DISTINCT token_id) * 100.0 / 10000 as liquidity_ratio,
    
    -- 市场集中度
    COUNT(DISTINCT buyer) * 1.0 / COUNT(*) as buyer_diversity,
    COUNT(DISTINCT seller) * 1.0 / COUNT(*) as seller_diversity
    
FROM health_trades;

-- =====================================================
-- 10. 查询 Azuki NFT 持有时长分析
-- =====================================================

-- 当前持有者的持有时长分析
WITH current_holders AS (
    SELECT 
        tokenId as token_id,
        "to" as current_owner,
        evt_block_time as last_transfer_time,
        ROW_NUMBER() OVER (PARTITION BY tokenId ORDER BY evt_block_time DESC) as rn
    FROM erc721_ethereum.evt_Transfer
    WHERE contract_address = 0xED5AF388653567Af2F388E6224dC7C4b3241C544
        AND "to" != 0x0000000000000000000000000000000000000000
),
holder_duration AS (
    SELECT 
        current_owner,
        token_id,
        last_transfer_time,
        EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - last_transfer_time)) / 86400 as holding_days
    FROM current_holders
    WHERE rn = 1
)
SELECT 
    CASE 
        WHEN holding_days < 7 THEN '< 1 week'
        WHEN holding_days < 30 THEN '1-4 weeks'
        WHEN holding_days < 90 THEN '1-3 months'
        WHEN holding_days < 180 THEN '3-6 months'
        WHEN holding_days < 365 THEN '6-12 months'
        ELSE '> 1 year'
    END as holding_period,
    COUNT(*) as token_count,
    COUNT(DISTINCT current_owner) as holder_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) as percentage
FROM holder_duration
GROUP BY 
    CASE 
        WHEN holding_days < 7 THEN '< 1 week'
        WHEN holding_days < 30 THEN '1-4 weeks'
        WHEN holding_days < 90 THEN '1-3 months'
        WHEN holding_days < 180 THEN '3-6 months'
        WHEN holding_days < 365 THEN '6-12 months'
        ELSE '> 1 year'
    END
ORDER BY 
    CASE 
        WHEN holding_period = '< 1 week' THEN 1
        WHEN holding_period = '1-4 weeks' THEN 2
        WHEN holding_period = '1-3 months' THEN 3
        WHEN holding_period = '3-6 months' THEN 4
        WHEN holding_period = '6-12 months' THEN 5
        ELSE 6
    END;

-- =====================================================
-- 使用说明
-- =====================================================

/*
使用方法：
1. 访问 https://dune.com/
2. 创建新的查询 (New Query)
3. 复制上述任意SQL语句到查询编辑器
4. 点击 "Run" 执行查询
5. 可以将查询结果导出为CSV或添加到仪表板

重要提示：
- Azuki NFT 合约地址: 0xED5AF388653567Af2F388E6224dC7C4b3241C544
- 总供应量: 10,000 NFTs
- 查询结果可能因数据更新而变化
- 建议定期运行查询以获取最新数据
- 某些查询可能需要较长时间执行，请耐心等待

数据表说明：
- nft.transfers: NFT转账记录表
- nft.trades: NFT交易记录表  
- prices.usd: 价格数据表

注意事项：
- 查询时间范围可根据需要调整
- 价格数据以USD和ETH为单位
- 地址 0x0000000000000000000000000000000000000000 为销毁地址，已排除
- 建议在查询前检查Dune平台的最新数据表结构
*/