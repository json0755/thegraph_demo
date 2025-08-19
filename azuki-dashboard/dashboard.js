// Azuki NFT Dashboard JavaScript

// 常量配置
const CONFIG = {
    AZUKI_CONTRACT: '0xED5AF388653567Af2F388E6224dC7C4b3241C544',
    OPENSEA_API: 'https://api.opensea.io/api/v1',
    ETHERSCAN_API: 'https://api.etherscan.io/api',
    ALCHEMY_API: 'https://eth-mainnet.g.alchemy.com/v2', // 需要API密钥
    REFRESH_INTERVAL: 300000 // 5分钟
};

// 全局状态
let dashboardData = {
    totalHolders: 0,
    holders: [],
    openSeaVolume: 0,
    lastUpdate: null
};

// 工具函数
const utils = {
    // 格式化地址
    formatAddress: (address) => {
        if (!address) return '--';
        return `${address.slice(0, 6)}...${address.slice(-4)}`;
    },

    // 格式化数字
    formatNumber: (num) => {
        if (num >= 1000000) {
            return (num / 1000000).toFixed(1) + 'M';
        } else if (num >= 1000) {
            return (num / 1000).toFixed(1) + 'K';
        }
        return num.toString();
    },

    // 格式化ETH价格
    formatETH: (wei) => {
        return (wei / Math.pow(10, 18)).toFixed(2) + ' ETH';
    },

    // 复制到剪贴板
    copyToClipboard: async (text) => {
        try {
            await navigator.clipboard.writeText(text);
            return true;
        } catch (err) {
            console.error('复制失败:', err);
            return false;
        }
    },

    // 显示通知
    showNotification: (message, type = 'info') => {
        const notification = document.createElement('div');
        notification.className = `fixed top-4 right-4 p-4 rounded-lg text-white z-50 ${
            type === 'success' ? 'bg-green-500' : 
            type === 'error' ? 'bg-red-500' : 'bg-blue-500'
        }`;
        notification.textContent = message;
        document.body.appendChild(notification);
        
        setTimeout(() => {
            notification.remove();
        }, 3000);
    }
};

// API 调用函数
const api = {
    // 模拟获取持有者数据（实际应用中需要连接到区块链API）
    async getHoldersData() {
        try {
            // 模拟API延迟
            await new Promise(resolve => setTimeout(resolve, 1500));
            
            // 模拟数据
            const mockHolders = [
                { address: '0x1234567890123456789012345678901234567890', count: 156, percentage: 1.56 },
                { address: '0x2345678901234567890123456789012345678901', count: 89, percentage: 0.89 },
                { address: '0x3456789012345678901234567890123456789012', count: 67, percentage: 0.67 },
                { address: '0x4567890123456789012345678901234567890123', count: 45, percentage: 0.45 },
                { address: '0x5678901234567890123456789012345678901234', count: 34, percentage: 0.34 },
                { address: '0x6789012345678901234567890123456789012345', count: 28, percentage: 0.28 },
                { address: '0x7890123456789012345678901234567890123456', count: 23, percentage: 0.23 },
                { address: '0x8901234567890123456789012345678901234567', count: 19, percentage: 0.19 },
                { address: '0x9012345678901234567890123456789012345678', count: 15, percentage: 0.15 },
                { address: '0xa123456789012345678901234567890123456789', count: 12, percentage: 0.12 }
            ];
            
            return {
                totalHolders: 5847,
                holders: mockHolders
            };
        } catch (error) {
            console.error('获取持有者数据失败:', error);
            throw error;
        }
    },

    // 模拟获取OpenSea交易量数据
    async getOpenSeaVolume() {
        try {
            await new Promise(resolve => setTimeout(resolve, 1200));
            
            // 模拟30天交易量数据
            return {
                totalVolume: 2847.56, // ETH
                totalTrades: 1234,
                avgPrice: 2.31,
                uniqueBuyers: 892,
                uniqueSellers: 756
            };
        } catch (error) {
            console.error('获取OpenSea数据失败:', error);
            throw error;
        }
    }
};

// UI 更新函数
const ui = {
    // 更新持有者总数
    updateTotalHolders: (count) => {
        const element = document.getElementById('totalHolders');
        element.innerHTML = utils.formatNumber(count);
    },

    // 更新OpenSea交易量
    updateOpenSeaVolume: (data) => {
        const element = document.getElementById('openSeaVolume');
        element.innerHTML = `${data.totalVolume.toFixed(1)} ETH`;
    },

    // 更新持有者列表
    updateHoldersList: (holders) => {
        const tbody = document.getElementById('holdersTable');
        
        if (holders.length === 0) {
            tbody.innerHTML = `
                <tr>
                    <td colspan="5" class="text-center py-8 text-gray-500">
                        <i class="fas fa-exclamation-circle text-2xl mb-2"></i>
                        <p>暂无持有者数据</p>
                    </td>
                </tr>
            `;
            return;
        }

        tbody.innerHTML = holders.map((holder, index) => `
            <tr class="border-b border-gray-100 hover:bg-gray-50 transition-colors">
                <td class="py-3 px-4">
                    <span class="inline-flex items-center justify-center w-8 h-8 rounded-full ${
                        index < 3 ? 'bg-yellow-100 text-yellow-800' : 'bg-gray-100 text-gray-600'
                    } text-sm font-semibold">
                        ${index + 1}
                    </span>
                </td>
                <td class="py-3 px-4">
                    <div class="flex items-center space-x-3">
                        <div class="w-8 h-8 bg-gradient-to-r from-purple-400 to-pink-400 rounded-full flex items-center justify-center">
                            <i class="fas fa-user text-white text-xs"></i>
                        </div>
                        <div>
                            <p class="font-mono text-sm text-gray-800">${utils.formatAddress(holder.address)}</p>
                            <p class="text-xs text-gray-500">持有者</p>
                        </div>
                    </div>
                </td>
                <td class="py-3 px-4">
                    <span class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-blue-100 text-blue-800">
                        ${holder.count} NFTs
                    </span>
                </td>
                <td class="py-3 px-4">
                    <div class="flex items-center">
                        <div class="w-16 bg-gray-200 rounded-full h-2 mr-2">
                            <div class="azuki-bg h-2 rounded-full" style="width: ${Math.min(holder.percentage * 10, 100)}%"></div>
                        </div>
                        <span class="text-sm text-gray-600">${holder.percentage}%</span>
                    </div>
                </td>
                <td class="py-3 px-4">
                    <button class="text-blue-600 hover:text-blue-800 text-sm" onclick="viewOnEtherscan('${holder.address}')">
                        <i class="fas fa-external-link-alt mr-1"></i>查看
                    </button>
                </td>
            </tr>
        `).join('');
    },

    // 更新最后更新时间
    updateLastUpdate: () => {
        const element = document.getElementById('lastUpdate');
        const now = new Date();
        element.textContent = now.toLocaleTimeString('zh-CN');
    },

    // 显示加载状态
    showLoading: (elementId) => {
        const element = document.getElementById(elementId);
        element.innerHTML = '<i class="fas fa-spinner loading"></i>';
    },

    // 显示错误状态
    showError: (elementId, message = '加载失败') => {
        const element = document.getElementById(elementId);
        element.innerHTML = `<span class="text-red-500">${message}</span>`;
    }
};

// 主要功能函数
const dashboard = {
    // 初始化仪表板
    async init() {
        console.log('初始化 Azuki NFT 仪表板...');
        
        // 绑定事件监听器
        this.bindEvents();
        
        // 加载初始数据
        await this.loadAllData();
        
        // 设置定时刷新
        this.setupAutoRefresh();
        
        console.log('仪表板初始化完成');
    },

    // 加载所有数据
    async loadAllData() {
        try {
            ui.updateLastUpdate();
            
            // 并行加载数据
            const [holdersData, volumeData] = await Promise.all([
                this.loadHoldersData(),
                this.loadVolumeData()
            ]);
            
            utils.showNotification('数据更新成功', 'success');
        } catch (error) {
            console.error('加载数据失败:', error);
            utils.showNotification('数据加载失败', 'error');
        }
    },

    // 加载持有者数据
    async loadHoldersData() {
        try {
            ui.showLoading('totalHolders');
            
            const data = await api.getHoldersData();
            
            dashboardData.totalHolders = data.totalHolders;
            dashboardData.holders = data.holders;
            
            ui.updateTotalHolders(data.totalHolders);
            ui.updateHoldersList(data.holders);
            
            return data;
        } catch (error) {
            ui.showError('totalHolders');
            throw error;
        }
    },

    // 加载交易量数据
    async loadVolumeData() {
        try {
            ui.showLoading('openSeaVolume');
            
            const data = await api.getOpenSeaVolume();
            
            dashboardData.openSeaVolume = data;
            ui.updateOpenSeaVolume(data);
            
            return data;
        } catch (error) {
            ui.showError('openSeaVolume');
            throw error;
        }
    },

    // 绑定事件监听器
    bindEvents() {
        // 刷新按钮
        document.getElementById('refreshHolders')?.addEventListener('click', () => {
            this.loadAllData();
        });

        // 排序选择
        document.getElementById('sortBy')?.addEventListener('change', (e) => {
            this.sortHolders(e.target.value);
        });

        // 复制按钮
        document.querySelectorAll('.copy-btn').forEach(btn => {
            btn.addEventListener('click', async (e) => {
                const targetId = e.currentTarget.getAttribute('data-target');
                const codeElement = document.getElementById(targetId);
                const text = codeElement.textContent;
                
                const success = await utils.copyToClipboard(text);
                if (success) {
                    utils.showNotification('SQL查询已复制到剪贴板', 'success');
                } else {
                    utils.showNotification('复制失败', 'error');
                }
            });
        });
    },

    // 排序持有者列表
    sortHolders(sortBy) {
        let sortedHolders = [...dashboardData.holders];
        
        if (sortBy === 'count') {
            sortedHolders.sort((a, b) => b.count - a.count);
        } else if (sortBy === 'address') {
            sortedHolders.sort((a, b) => a.address.localeCompare(b.address));
        }
        
        ui.updateHoldersList(sortedHolders);
    },

    // 设置自动刷新
    setupAutoRefresh() {
        setInterval(() => {
            this.loadAllData();
        }, CONFIG.REFRESH_INTERVAL);
    }
};

// 全局函数
window.viewOnEtherscan = (address) => {
    const url = `https://etherscan.io/address/${address}`;
    window.open(url, '_blank');
};

// 页面加载完成后初始化
document.addEventListener('DOMContentLoaded', () => {
    dashboard.init();
});

// 导出供其他模块使用
if (typeof module !== 'undefined' && module.exports) {
    module.exports = { dashboard, utils, api, ui };
}