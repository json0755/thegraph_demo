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
        'function list(address nftAddress, uint256 tokenId, uint256 price, uint256 deadline) external',
        'function getListingId(address nftAddress, uint256 tokenId) external pure returns (bytes32)',
        'function listings(address, uint256) external view returns (address seller, address nftAddress, uint256 tokenId, string tokenURL, address payToken, uint256 price, uint256 deadline, bool active)',
        'event Listed(bytes32 indexed listingId, address indexed nft, uint256 indexed tokenId, string tokenURL, address seller, address payToken, uint256 price, uint256 deadline)'
    ],
    BaseERC721: [
        'function mint(address to, uint256 tokenId) external',
        'function ownerOf(uint256 tokenId) external view returns (address)',
        'function approve(address to, uint256 tokenId) external',
        'function getApproved(uint256 tokenId) external view returns (address)',
        'function tokenURI(uint256 tokenId) external view returns (string)',
        'function balanceOf(address owner) external view returns (uint256)'
    ],
    BaseERC20: [
        'function balanceOf(address account) external view returns (uint256)',
        'function approve(address spender, uint256 amount) external returns (bool)',
        'function allowance(address owner, address spender) external view returns (uint256)'
    ]
};

class NFTListingBot {
    constructor() {
        this.provider = new ethers.JsonRpcProvider(NETWORK_CONFIG.RPC_URL);
        this.wallet = new ethers.Wallet(NETWORK_CONFIG.PRIVATE_KEY, this.provider);
        
        // 初始化合约实例
        this.nftMarket = new ethers.Contract(CONTRACTS.NFT_MARKET, ABIS.NFTMarket, this.wallet);
        this.nftContract = new ethers.Contract(CONTRACTS.BASE_ERC721, ABIS.BaseERC721, this.wallet);
        this.tokenContract = new ethers.Contract(CONTRACTS.BASE_ERC20, ABIS.BaseERC20, this.wallet);
        
        console.log('🚀 NFT Listing Bot initialized');
        console.log('📍 Wallet Address:', this.wallet.address);
        console.log('🌐 Network: Sepolia Testnet');
    }

    // 检查钱包余额
    async checkBalances() {
        try {
            const ethBalance = await this.provider.getBalance(this.wallet.address);
            const tokenBalance = await this.tokenContract.balanceOf(this.wallet.address);
            const nftBalance = await this.nftContract.balanceOf(this.wallet.address);
            
            console.log('💰 Wallet Balances:');
            console.log(`   ETH: ${ethers.formatEther(ethBalance)} ETH`);
            console.log(`   Token: ${ethers.formatEther(tokenBalance)} BASE`);
            console.log(`   NFTs: ${nftBalance.toString()}`);
            
            return { ethBalance, tokenBalance, nftBalance };
        } catch (error) {
            console.error('❌ Error checking balances:', error.message);
            throw error;
        }
    }

    // 铸造新的NFT
    async mintNFT(tokenURI) {
        try {
            console.log('🎨 Minting new NFT...');
            console.log('📄 Token URI:', tokenURI);
            
            // 生成一个随机的tokenId（基于时间戳和随机数）
            const tokenId = Math.floor(Date.now() / 1000) + Math.floor(Math.random() * 1000);
            console.log('🆔 Generated Token ID:', tokenId);
            
            const tx = await this.nftContract.mint(this.wallet.address, tokenId);
            console.log('⏳ Transaction sent:', tx.hash);
            
            const receipt = await tx.wait();
            console.log('✅ NFT minted successfully!');
            
            return tokenId.toString();
        } catch (error) {
            console.error('❌ Error minting NFT:', error.message);
            throw error;
        }
    }

    // 授权NFT给市场合约
    async approveNFT(tokenId) {
        try {
            console.log('🔐 Approving NFT for market contract...');
            
            // 检查是否已经授权
            const approved = await this.nftContract.getApproved(tokenId);
            if (approved.toLowerCase() === CONTRACTS.NFT_MARKET.toLowerCase()) {
                console.log('✅ NFT already approved');
                return;
            }
            
            const tx = await this.nftContract.approve(CONTRACTS.NFT_MARKET, tokenId);
            console.log('⏳ Approval transaction sent:', tx.hash);
            
            await tx.wait();
            console.log('✅ NFT approved successfully!');
        } catch (error) {
            console.error('❌ Error approving NFT:', error.message);
            throw error;
        }
    }

    // 上架NFT
    async listNFT(tokenId, priceInEther, daysFromNow = 7) {
        try {
            console.log('📋 Listing NFT on marketplace...');
            
            // 验证NFT所有权
            const owner = await this.nftContract.ownerOf(tokenId);
            if (owner.toLowerCase() !== this.wallet.address.toLowerCase()) {
                throw new Error('You do not own this NFT');
            }
            
            // 计算价格和截止时间
            const price = ethers.parseEther(priceInEther.toString());
            const deadline = Math.floor(Date.now() / 1000) + (daysFromNow * 24 * 60 * 60);
            
            console.log('💰 Price:', priceInEther, 'BASE tokens');
            console.log('⏰ Deadline:', new Date(deadline * 1000).toLocaleString());
            
            // 上架NFT
            const tx = await this.nftMarket.list(
                CONTRACTS.BASE_ERC721,
                tokenId,
                price,
                deadline
            );
            
            console.log('⏳ Listing transaction sent:', tx.hash);
            
            const receipt = await tx.wait();
            console.log('✅ NFT listed successfully!');
            
            // 获取listing ID
            const listingId = await this.nftMarket.getListingId(CONTRACTS.BASE_ERC721, tokenId);
            console.log('🆔 Listing ID:', listingId);
            
            return { listingId, transactionHash: tx.hash };
        } catch (error) {
            console.error('❌ Error listing NFT:', error.message);
            throw error;
        }
    }

    // 检查上架状态
    async checkListing(tokenId) {
        try {
            const listing = await this.nftMarket.listings(CONTRACTS.BASE_ERC721, tokenId);
            
            if (listing.active) {
                console.log('📋 Listing Details:');
                console.log('   Seller:', listing.seller);
                console.log('   Price:', ethers.formatEther(listing.price), 'BASE');
                console.log('   Deadline:', new Date(Number(listing.deadline) * 1000).toLocaleString());
                console.log('   Token URI:', listing.tokenURL);
                console.log('   Status: Active ✅');
            } else {
                console.log('❌ NFT is not listed or listing is inactive');
            }
            
            return listing;
        } catch (error) {
            console.error('❌ Error checking listing:', error.message);
            throw error;
        }
    }

    // 完整的自动化上架流程
    async autoListNFT(options = {}) {
        const {
            tokenURI = 'https://gateway.pinata.cloud/ipfs/bafkreidb6munmoilyyhaimrsyge5eedvsmdgfz2qs7zkj5vmdvfsgwqo3u',
            price = 100, // BASE tokens
            days = 7,
            useExistingNFT = null // 如果提供tokenId，则使用现有NFT
        } = options;

        try {
            console.log('🤖 Starting automated NFT listing process...');
            console.log('=' .repeat(50));
            
            // 1. 检查余额
            await this.checkBalances();
            console.log('\n');
            
            let tokenId;
            
            // 2. 铸造或使用现有NFT
            if (useExistingNFT) {
                tokenId = useExistingNFT;
                console.log('🔄 Using existing NFT with Token ID:', tokenId);
            } else {
                tokenId = await this.mintNFT(tokenURI);
            }
            console.log('\n');
            
            // 3. 授权NFT
            await this.approveNFT(tokenId);
            console.log('\n');
            
            // 4. 上架NFT
            const result = await this.listNFT(tokenId, price, days);
            console.log('\n');
            
            // 5. 验证上架状态
            await this.checkListing(tokenId);
            
            console.log('\n' + '=' .repeat(50));
            console.log('🎉 Automated NFT listing completed successfully!');
            console.log('📊 Summary:');
            console.log(`   Token ID: ${tokenId}`);
            console.log(`   Listing ID: ${result.listingId}`);
            console.log(`   Transaction: ${result.transactionHash}`);
            console.log(`   Price: ${price} BASE tokens`);
            console.log(`   Expires: ${new Date((Math.floor(Date.now() / 1000) + (days * 24 * 60 * 60)) * 1000).toLocaleString()}`);
            
            return {
                tokenId,
                listingId: result.listingId,
                transactionHash: result.transactionHash,
                price,
                expirationDate: new Date((Math.floor(Date.now() / 1000) + (days * 24 * 60 * 60)) * 1000)
            };
            
        } catch (error) {
            console.error('💥 Automated listing failed:', error.message);
            throw error;
        }
    }
}

// 主函数
async function main() {
    try {
        // 检查环境变量
        if (!NETWORK_CONFIG.PRIVATE_KEY) {
            throw new Error('PRIVATE_KEY environment variable is required');
        }
        
        const bot = new NFTListingBot();
        
        // 解析命令行参数
        const args = process.argv.slice(2);
        const options = {};
        
        for (let i = 0; i < args.length; i += 2) {
            const key = args[i].replace('--', '');
            const value = args[i + 1];
            
            switch (key) {
                case 'price':
                    options.price = parseFloat(value);
                    break;
                case 'days':
                    options.days = parseInt(value);
                    break;
                case 'tokenId':
                    options.useExistingNFT = value;
                    break;
                case 'tokenURI':
                    options.tokenURI = value;
                    break;
            }
        }
        
        // 执行自动化上架
        await bot.autoListNFT(options);
        
    } catch (error) {
        console.error('💥 Script failed:', error.message);
        process.exit(1);
    }
}

// 如果直接运行此脚本
if (require.main === module) {
    main();
}

module.exports = { NFTListingBot, CONTRACTS, NETWORK_CONFIG };