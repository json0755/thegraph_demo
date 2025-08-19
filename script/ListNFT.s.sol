// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../src/NFTMarket.sol";
import "../src/BaseERC20.sol";
import "../src/BaseERC721.sol";

/**
 * @title ListNFT Script
 * @dev 演示NFTMarket上架NFT的完整流程
 * 使用方法：forge script script/ListNFT.s.sol --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast
 */
contract ListNFTScript is Script {
    // 从.env文件读取的合约地址
    address constant NFT_MARKET_ADDRESS = 0x795fCA927aBf788eA74C14EADB1e0E646A274C93;
    address constant BASE_ERC20_ADDRESS = 0x73738f6645748beD9680AEb39BB4F5Ab2aa3559B;
    address constant BASE_ERC721_ADDRESS = 0x82CE773c2c9B4fEB8294fb036bC52EE7F2c66f46;
    
    // NFT参数
    uint256 constant TOKEN_ID = 1;
    uint256 constant PRICE = 100 * 10**18; // 100个代币
    uint256 constant LISTING_DURATION = 30 days; // 30天有效期
    
    function run() public {
        // 获取部署者地址
        address deployer = vm.addr(vm.envUint("PRIVATE_KEY"));
        console.log("Deployer address:", deployer);
        
        // 实例化合约
        NFTMarket nftMarket = NFTMarket(NFT_MARKET_ADDRESS);
        BaseERC20 paymentToken = BaseERC20(BASE_ERC20_ADDRESS);
        BaseERC721 nftContract = BaseERC721(BASE_ERC721_ADDRESS);
        
        console.log("=== NFT Market Listing Demo ===");
        console.log("NFTMarket address:", address(nftMarket));
        console.log("PaymentToken address:", address(paymentToken));
        console.log("NFT Contract address:", address(nftContract));
        
        vm.startBroadcast();
        
        // 步骤1: 检查是否已经拥有NFT，如果没有则mint一个
        address currentOwner;
        try nftContract.ownerOf(TOKEN_ID) returns (address owner) {
            currentOwner = owner;
            console.log("NFT already exists, current owner:", currentOwner);
        } catch {
            console.log("NFT does not exist, minting new NFT...");
            nftContract.mint(deployer, TOKEN_ID);
            currentOwner = deployer;
            console.log("NFT minted successfully to:", deployer);
        }
        
        // 确保当前用户拥有NFT
        require(currentOwner == deployer, "You don't own this NFT");
        
        // 步骤2: 检查并设置授权
        address approvedAddress = nftContract.getApproved(TOKEN_ID);
        if (approvedAddress != address(nftMarket)) {
            console.log("Approving NFTMarket to transfer NFT...");
            nftContract.approve(address(nftMarket), TOKEN_ID);
            console.log("NFT approved successfully");
        } else {
            console.log("NFT already approved to NFTMarket");
        }
        
        // 步骤3: 计算deadline（当前时间 + 30天）
        uint256 deadline = block.timestamp + LISTING_DURATION;
        console.log("Current timestamp:", block.timestamp);
        console.log("Listing deadline:", deadline);
        
        // 步骤4: 上架NFT
        console.log("Listing NFT...");
        console.log("- NFT Address:", address(nftContract));
        console.log("- Token ID:", TOKEN_ID);
        console.log("- Price:", PRICE / 10**18, "tokens");
        console.log("- Deadline:", deadline);
        
        nftMarket.list(
            address(nftContract),
            TOKEN_ID,
            PRICE,
            deadline
        );
        
        console.log("NFT listed successfully!");
        
        // 步骤5: 验证上架信息
        (address seller, address nftAddress, uint256 tokenId, string memory tokenURL, 
         address payToken, uint256 price, uint256 listingDeadline, bool active) = 
         nftMarket.listings(address(nftContract), TOKEN_ID);
        
        console.log("=== Listing Information ===");
        console.log("Seller:", seller);
        console.log("NFT Address:", nftAddress);
        console.log("Token ID:", tokenId);
        console.log("Token URL:", tokenURL);
        console.log("Pay Token:", payToken);
        console.log("Price:", price / 10**18, "tokens");
        console.log("Deadline:", listingDeadline);
        console.log("Active:", active);
        
        // 计算listing ID
        bytes32 listingId = nftMarket.getListingId(address(nftContract), TOKEN_ID);
        console.log("Listing ID:");
        console.logBytes32(listingId);
        
        vm.stopBroadcast();
        
        console.log("=== Script completed successfully! ===");
        console.log("You can now:");
        console.log("1. Check the listing on Etherscan");
        console.log("2. Use another account to buy this NFT");
        console.log("3. Cancel the listing if needed");
    }
    
    /**
     * @dev 辅助函数：取消上架（可选）
     */
    function cancelListing() public {
        vm.startBroadcast();
        
        NFTMarket nftMarket = NFTMarket(NFT_MARKET_ADDRESS);
        nftMarket.cancelListing(BASE_ERC721_ADDRESS, TOKEN_ID);
        
        console.log("Listing cancelled successfully!");
        
        vm.stopBroadcast();
    }
}