const { NFTListingBot, CONTRACTS, NETWORK_CONFIG } = require('./listNFT');

// 演示脚本 - 展示如何使用NFT上架功能
async function demo() {
    console.log('🎯 NFT Market 自动化上架脚本演示');
    console.log('=' .repeat(50));
    
    // 检查环境变量
    if (!process.env.PRIVATE_KEY) {
        console.log('❌ 缺少环境变量 PRIVATE_KEY');
        console.log('\n📋 使用说明:');
        console.log('1. 设置环境变量:');
        console.log('   export PRIVATE_KEY="your_private_key_here"');
        console.log('   export RPC_URL="https://eth-sepolia.api.onfinality.io/public"  # 可选');
        console.log('\n2. 运行脚本:');
        console.log('   node listNFT.js                                    # 默认参数');
        console.log('   node listNFT.js --price 50 --days 3               # 自定义参数');
        console.log('   node listNFT.js --tokenId 1 --price 200 --days 14 # 上架现有NFT');
        console.log('\n3. 使用npm scripts:');
        console.log('   npm run list-new      # 上架新NFT');
        console.log('   npm run list-existing # 上架现有NFT');
        console.log('\n📊 合约信息:');
        console.log('   NFT Market:', CONTRACTS.NFT_MARKET);
        console.log('   Base ERC20:', CONTRACTS.BASE_ERC20);
        console.log('   Base ERC721:', CONTRACTS.BASE_ERC721);
        console.log('   网络: Sepolia Testnet');
        console.log('   RPC URL:', NETWORK_CONFIG.RPC_URL);
        return;
    }
    
    try {
        // 初始化机器人
        const bot = new NFTListingBot();
        
        console.log('\n🔍 检查钱包状态...');
        await bot.checkBalances();
        
        console.log('\n✅ 脚本配置正确，可以开始使用!');
        console.log('\n💡 提示: 运行以下命令开始自动化上架:');
        console.log('   node listNFT.js --price 100 --days 7');
        
    } catch (error) {
        console.error('❌ 演示失败:', error.message);
        
        if (error.message.includes('network')) {
            console.log('\n🌐 网络连接问题，请检查:');
            console.log('   - RPC URL 是否正确');
            console.log('   - 网络连接是否正常');
        } else if (error.message.includes('private key')) {
            console.log('\n🔑 私钥问题，请检查:');
            console.log('   - PRIVATE_KEY 环境变量是否正确设置');
            console.log('   - 私钥格式是否正确（需要包含0x前缀）');
        }
    }
}

// 运行演示
if (require.main === module) {
    demo();
}

module.exports = { demo };