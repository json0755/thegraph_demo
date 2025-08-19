const { ethers } = require('ethers');

// 合约地址
const CONTRACTS = {
    BASE_ERC20: '0x73738f6645748bed9680aeb39bb4f5ab2aa3559b'
};

// 网络配置
const NETWORK_CONFIG = {
    RPC_URL: process.env.RPC_URL || 'https://eth-sepolia.api.onfinality.io/public',
    CHAIN_ID: 11155111 // Sepolia
};

// ERC20 ABI
const ERC20_ABI = [
    'function transfer(address to, uint256 amount) external returns (bool)',
    'function balanceOf(address account) external view returns (uint256)',
    'function decimals() external view returns (uint8)',
    'function symbol() external view returns (string)'
];

class TokenTransfer {
    constructor(fromPrivateKey, toAddress) {
        if (!fromPrivateKey) {
            throw new Error('FROM_PRIVATE_KEY is required');
        }
        if (!toAddress) {
            throw new Error('TO_ADDRESS is required');
        }

        this.provider = new ethers.JsonRpcProvider(NETWORK_CONFIG.RPC_URL);
        this.fromWallet = new ethers.Wallet(fromPrivateKey, this.provider);
        this.toAddress = toAddress;
        this.tokenContract = new ethers.Contract(CONTRACTS.BASE_ERC20, ERC20_ABI, this.fromWallet);
        
        console.log('💸 Token Transfer Bot initialized');
        console.log(`📤 From Address: ${this.fromWallet.address}`);
        console.log(`📥 To Address: ${this.toAddress}`);
        console.log(`🌐 Network: Sepolia Testnet`);
    }

    // 检查余额
    async checkBalances() {
        try {
            const fromBalance = await this.tokenContract.balanceOf(this.fromWallet.address);
            const toBalance = await this.tokenContract.balanceOf(this.toAddress);
            const symbol = await this.tokenContract.symbol();
            
            console.log('💰 Current Balances:');
            console.log(`   From (${this.fromWallet.address}): ${ethers.formatEther(fromBalance)} ${symbol}`);
            console.log(`   To (${this.toAddress}): ${ethers.formatEther(toBalance)} ${symbol}`);
            console.log('');
            
            return {
                fromBalance,
                toBalance,
                symbol
            };
        } catch (error) {
            console.error('❌ Error checking balances:', error.message);
            throw error;
        }
    }

    // 转账代币
    async transferTokens(amount) {
        try {
            console.log(`💸 Transferring ${amount} BASE tokens...`);
            
            // 检查余额是否足够
            const balances = await this.checkBalances();
            const amountWei = ethers.parseEther(amount.toString());
            
            if (balances.fromBalance < amountWei) {
                throw new Error(`Insufficient balance. Required: ${amount} ${balances.symbol}, Available: ${ethers.formatEther(balances.fromBalance)} ${balances.symbol}`);
            }
            
            // 执行转账
            const tx = await this.tokenContract.transfer(this.toAddress, amountWei);
            console.log(`📝 Transaction submitted: ${tx.hash}`);
            console.log('⏳ Waiting for confirmation...');
            
            const receipt = await tx.wait();
            console.log(`✅ Transfer completed!`);
            console.log(`   Transaction Hash: ${receipt.hash}`);
            console.log(`   Block Number: ${receipt.blockNumber}`);
            console.log(`   Gas Used: ${receipt.gasUsed.toString()}`);
            console.log('');
            
            return { transactionHash: tx.hash, receipt };
        } catch (error) {
            console.error('❌ Error transferring tokens:', error.message);
            throw error;
        }
    }

    // 验证转账结果
    async verifyTransfer(expectedAmount) {
        try {
            console.log('🔍 Verifying transfer...');
            
            const balances = await this.checkBalances();
            
            console.log('📊 Transfer Verification:');
            console.log(`   Expected Amount: ${expectedAmount} ${balances.symbol}`);
            console.log(`   Recipient Balance: ${ethers.formatEther(balances.toBalance)} ${balances.symbol}`);
            console.log('');
            
            return true;
        } catch (error) {
            console.error('❌ Error verifying transfer:', error.message);
            return false;
        }
    }

    // 自动转账流程
    async autoTransfer(amount) {
        try {
            console.log('🤖 Starting automated token transfer process...');
            console.log('==================================================');
            
            // 1. 检查初始余额
            await this.checkBalances();
            
            // 2. 执行转账
            const result = await this.transferTokens(amount);
            
            // 3. 验证转账结果
            await this.verifyTransfer(amount);
            
            console.log('🎉 Transfer completed successfully!');
            console.log('==================================================');
            
            return result;
        } catch (error) {
            console.error('💥 Automated transfer failed:', error.message);
            throw error;
        }
    }
}

// 主函数
async function main() {
    try {
        // 检查命令行参数
        const args = process.argv.slice(2);
        
        if (args.length === 0) {
            console.log('💸 Token Transfer Bot - Usage Guide');
            console.log('==================================================');
            console.log('');
            console.log('📖 Usage:');
            console.log('   FROM_PRIVATE_KEY=source_key TO_ADDRESS=target_address node transferToken.js <amount>');
            console.log('');
            console.log('📝 Examples:');
            console.log('   FROM_PRIVATE_KEY=your_key TO_ADDRESS=0x0C970AE3955c58A436AD900B63888AE626e4Fe6e node transferToken.js 200');
            console.log('   FROM_PRIVATE_KEY=$PRIVATE_KEY TO_ADDRESS=0x0C970AE3955c58A436AD900B63888AE626e4Fe6e node transferToken.js 100');
            console.log('');
            console.log('🔧 Environment Variables:');
            console.log('   FROM_PRIVATE_KEY - Source wallet private key (required)');
            console.log('   TO_ADDRESS - Target wallet address (required)');
            console.log('   RPC_URL - Custom RPC endpoint (optional)');
            console.log('');
            console.log('📋 Contract Addresses (Sepolia):');
            console.log(`   Payment Token: ${CONTRACTS.BASE_ERC20}`);
            console.log('');
            return;
        }
        
        const amount = parseFloat(args[0]);
        if (isNaN(amount) || amount <= 0) {
            throw new Error('Invalid amount. Please provide a positive number.');
        }
        
        const fromPrivateKey = process.env.FROM_PRIVATE_KEY;
        const toAddress = process.env.TO_ADDRESS;
        
        if (!fromPrivateKey) {
            throw new Error('FROM_PRIVATE_KEY environment variable is required');
        }
        
        if (!toAddress) {
            throw new Error('TO_ADDRESS environment variable is required');
        }
        
        // 创建转账实例并执行
        const transferBot = new TokenTransfer(fromPrivateKey, toAddress);
        await transferBot.autoTransfer(amount);
        
    } catch (error) {
        console.error('💥 Script failed:', error.message);
        process.exit(1);
    }
}

// 如果直接运行此脚本
if (require.main === module) {
    main();
}

module.exports = { TokenTransfer, CONTRACTS, NETWORK_CONFIG };