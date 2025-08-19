const { ethers } = require('ethers');
const fs = require('fs');
const path = require('path');

// 合约地址配置
const CONTRACTS = {
    NFT_MARKET: '0x795fca927abf788ea74c14eadb1e0e646a274c93',
    BASE_ERC20: '0x73738f6645748bed9680aeb39bb4f5ab2aa3559b',
    BASE_ERC721: '0x82ce773c2c9b4feb8294fb036bc52ee7f2c66f46'
};

// 网络配置
const NETWORK_CONFIG = {
    RPC_URL: process.env.RPC_URL || 'https://eth-sepolia.api.onfinality.io/public',
    PRIVATE_KEY: process.env.PRIVATE_KEY,
    CHAIN_ID: 11155111 // Sepolia
};

// ABI配置
const ABIS = {
    NFTMarket: [
        'function buyNFT(address nftAddress, uint256 tokenId) external',
        'function listings(address, uint256) external view returns (address seller, address nftAddress, uint256 tokenId, string tokenURL, address payToken, uint256 price, uint256 deadline, bool active)',
        'function getListingId(address nftAddress, uint256 tokenId) external pure returns (bytes32)',
        'function feeRate() external view returns (uint256)',
        'event Sold(bytes32 indexed listingId, address indexed buyer, uint256 fee)'
    ],
    BaseERC721: [
        'function ownerOf(uint256 tokenId) external view returns (address)',
        'function tokenURI(uint256 tokenId) external view returns (string)',
        'function balanceOf(address owner) external view returns (uint256)'
    ],
    BaseERC20: [
        'function balanceOf(address account) external view returns (uint256)',
        'function approve(address spender, uint256 amount) external returns (bool)',
        'function allowance(address owner, address spender) external view returns (uint256)',
        'function decimals() external view returns (uint8)',
        'function symbol() external view returns (string)'
    ]
};

class NFTBuyingBot {
    constructor() {
        if (!NETWORK_CONFIG.PRIVATE_KEY) {
            throw new Error('PRIVATE_KEY environment variable is required');
        }
        
        this.provider = new ethers.JsonRpcProvider(NETWORK_CONFIG.RPC_URL);
        this.wallet = new ethers.Wallet(NETWORK_CONFIG.PRIVATE_KEY, this.provider);
        
        // 初始化合约实例
        this.nftMarket = new ethers.Contract(CONTRACTS.NFT_MARKET, ABIS.NFTMarket, this.wallet);
        this.nftContract = new ethers.Contract(CONTRACTS.BASE_ERC721, ABIS.BaseERC721, this.wallet);
        this.tokenContract = new ethers.Contract(CONTRACTS.BASE_ERC20, ABIS.BaseERC20, this.wallet);
        
        console.log('🛒 NFT Buying Bot initialized');
        console.log('📍 Wallet Address:', this.wallet.address);
        console.log('🌐 Network: Sepolia Testnet');
    }

    // 检查钱包余额
    async checkBalances() {
        try {
            const ethBalance = await this.provider.getBalance(this.wallet.address);
            const tokenBalance = await this.tokenContract.balanceOf(this.wallet.address);
            const nftBalance = await this.nftContract.balanceOf(this.wallet.address);
            const tokenSymbol = await this.tokenContract.symbol();
            
            console.log('💰 Wallet Balances:');
            console.log(`   ETH: ${ethers.formatEther(ethBalance)} ETH`);
            console.log(`   Token: ${ethers.formatEther(tokenBalance)} ${tokenSymbol}`);
            console.log(`   NFTs: ${nftBalance.toString()}`);
            console.log('');
            
            return {
                eth: ethBalance,
                token: tokenBalance,
                nfts: nftBalance,
                tokenSymbol
            };
        } catch (error) {
            console.error('❌ Error checking balances:', error.message);
            throw error;
        }
    }

    // 获取NFT上架信息
    async getListingInfo(tokenId) {
        try {
            console.log(`📋 Getting listing info for Token ID: ${tokenId}`);
            
            const listing = await this.nftMarket.listings(CONTRACTS.BASE_ERC721, tokenId);
            
            if (!listing.active) {
                throw new Error('NFT is not listed for sale or has been sold');
            }
            
            if (Number(listing.deadline) * 1000 < Date.now()) {
                throw new Error('Listing has expired');
            }
            
            const listingInfo = {
                seller: listing.seller,
                nftAddress: listing.nftAddress,
                tokenId: listing.tokenId.toString(),
                tokenURL: listing.tokenURL,
                payToken: listing.payToken,
                price: listing.price,
                deadline: listing.deadline,
                active: listing.active
            };
            
            console.log('📊 Listing Details:');
            console.log(`   Seller: ${listingInfo.seller}`);
            console.log(`   Price: ${ethers.formatEther(listingInfo.price)} BASE`);
            console.log(`   Deadline: ${new Date(Number(listingInfo.deadline) * 1000).toLocaleString()}`);
            console.log(`   Token URI: ${listingInfo.tokenURL}`);
            console.log(`   Status: ${listingInfo.active ? 'Active ✅' : 'Inactive ❌'}`);
            console.log('');
            
            return listingInfo;
        } catch (error) {
            console.error('❌ Error getting listing info:', error.message);
            throw error;
        }
    }

    // 检查并授权Token
    async approveTokens(amount) {
        try {
            console.log('🔐 Checking token approval...');
            
            const currentAllowance = await this.tokenContract.allowance(
                this.wallet.address,
                CONTRACTS.NFT_MARKET
            );
            
            if (currentAllowance >= amount) {
                console.log('✅ Token approval sufficient');
                return;
            }
            
            console.log('📝 Approving tokens for market contract...');
            console.log(`   Amount: ${ethers.formatEther(amount)} BASE`);
            
            const tx = await this.tokenContract.approve(CONTRACTS.NFT_MARKET, amount);
            console.log('⏳ Approval transaction sent:', tx.hash);
            
            await tx.wait();
            console.log('✅ Token approval successful!');
            console.log('');
        } catch (error) {
            console.error('❌ Error approving tokens:', error.message);
            throw error;
        }
    }

    // 购买NFT
    async buyNFT(tokenId) {
        try {
            console.log(`🛒 Purchasing NFT with Token ID: ${tokenId}`);
            
            const tx = await this.nftMarket.buyNFT(CONTRACTS.BASE_ERC721, tokenId);
            console.log('⏳ Purchase transaction sent:', tx.hash);
            
            const receipt = await tx.wait();
            console.log('✅ NFT purchased successfully!');
            
            // 解析事件日志
            const soldEvent = receipt.logs.find(log => {
                try {
                    const parsed = this.nftMarket.interface.parseLog(log);
                    return parsed.name === 'Sold';
                } catch {
                    return false;
                }
            });
            
            if (soldEvent) {
                const parsedEvent = this.nftMarket.interface.parseLog(soldEvent);
                const fee = parsedEvent.args.fee;
                console.log(`💰 Transaction fee: ${ethers.formatEther(fee)} BASE`);
            }
            
            return { transactionHash: tx.hash, receipt };
        } catch (error) {
            console.error('❌ Error purchasing NFT:', error.message);
            throw error;
        }
    }

    // 验证购买结果
    async verifyPurchase(tokenId) {
        try {
            console.log('🔍 Verifying purchase...');
            
            const newOwner = await this.nftContract.ownerOf(tokenId);
            const listing = await this.nftMarket.listings(CONTRACTS.BASE_ERC721, tokenId);
            
            console.log('📊 Purchase Verification:');
            console.log(`   New Owner: ${newOwner}`);
            console.log(`   Your Address: ${this.wallet.address}`);
            console.log(`   Ownership Match: ${newOwner.toLowerCase() === this.wallet.address.toLowerCase() ? '✅' : '❌'}`);
            console.log(`   Listing Active: ${listing.active ? '❌ Still Active' : '✅ Deactivated'}`);
            
            return newOwner.toLowerCase() === this.wallet.address.toLowerCase() && !listing.active;
        } catch (error) {
            console.error('❌ Error verifying purchase:', error.message);
            return false;
        }
    }

    // 自动化购买流程
    async autoBuyNFT(tokenId) {
        try {
            console.log('🤖 Starting automated NFT purchase process...');
            console.log('==================================================');
            
            // 1. 检查余额
            const balances = await this.checkBalances();
            
            // 2. 获取上架信息
            const listingInfo = await this.getListingInfo(tokenId);
            
            // 3. 检查余额是否足够
            if (balances.token < listingInfo.price) {
                throw new Error(`Insufficient token balance. Required: ${ethers.formatEther(listingInfo.price)} ${balances.tokenSymbol}, Available: ${ethers.formatEther(balances.token)} ${balances.tokenSymbol}`);
            }
            
            // 4. 检查是否是自己的NFT
            if (listingInfo.seller.toLowerCase() === this.wallet.address.toLowerCase()) {
                throw new Error('Cannot buy your own NFT');
            }
            
            // 5. 授权Token
            await this.approveTokens(listingInfo.price);
            
            // 6. 购买NFT
            const purchaseResult = await this.buyNFT(tokenId);
            
            // 7. 验证购买
            const verified = await this.verifyPurchase(tokenId);
            
            console.log('');
            console.log('==================================================');
            if (verified) {
                console.log('🎉 Automated NFT purchase completed successfully!');
                console.log('📊 Summary:');
                console.log(`   Token ID: ${tokenId}`);
                console.log(`   Price: ${ethers.formatEther(listingInfo.price)} ${balances.tokenSymbol}`);
                console.log(`   Transaction: ${purchaseResult.transactionHash}`);
                console.log(`   New Owner: ${this.wallet.address}`);
            } else {
                console.log('⚠️  Purchase completed but verification failed');
            }
            
            return {
                success: verified,
                tokenId,
                price: listingInfo.price,
                transactionHash: purchaseResult.transactionHash,
                newOwner: this.wallet.address
            };
        } catch (error) {
            console.error('💥 Automated purchase failed:', error.message);
            console.error('💥 Script failed:', error.message);
            throw error;
        }
    }
}

// 主函数
async function main() {
    try {
        const args = process.argv.slice(2);
        
        if (args.length === 0) {
            console.log('🛒 NFT Buying Bot - Usage Guide');
            console.log('==================================================');
            console.log('');
            console.log('📖 Usage:');
            console.log('   node buyNFT.js <tokenId>');
            console.log('');
            console.log('📝 Examples:');
            console.log('   node buyNFT.js 1755613417');
            console.log('   PRIVATE_KEY=your_key node buyNFT.js 1755613417');
            console.log('');
            console.log('🔧 Environment Variables:');
            console.log('   PRIVATE_KEY - Your wallet private key (required)');
            console.log('   RPC_URL - Custom RPC endpoint (optional)');
            console.log('');
            console.log('📋 Contract Addresses (Sepolia):');
            console.log(`   NFT Market: ${CONTRACTS.NFT_MARKET}`);
            console.log(`   Payment Token: ${CONTRACTS.BASE_ERC20}`);
            console.log(`   NFT Contract: ${CONTRACTS.BASE_ERC721}`);
            console.log('');
            return;
        }
        
        const tokenId = args[0];
        
        if (!tokenId || isNaN(tokenId)) {
            throw new Error('Please provide a valid token ID');
        }
        
        const bot = new NFTBuyingBot();
        await bot.autoBuyNFT(tokenId);
        
    } catch (error) {
        console.error('💥 Script failed:', error.message);
        process.exit(1);
    }
}

// 如果直接运行此脚本
if (require.main === module) {
    main();
}

module.exports = { NFTBuyingBot, CONTRACTS, NETWORK_CONFIG };