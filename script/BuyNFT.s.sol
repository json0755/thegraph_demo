// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../src/NFTMarket.sol";
import "../src/BaseERC20.sol";
import "../src/BaseERC721.sol";

/**
 * @title BuyNFT Script
 * @dev 购买NFT的演示脚本
 * 
 * 使用方法：
 * 1. 确保.env文件中有正确的合约地址
 * 2. 确保买家账户有足够的ERC20代币
 * 3. 运行: forge script script/BuyNFT.s.sol --rpc-url $RPC_URL --private-key $BUYER_PRIVATE_KEY --broadcast
 */
contract BuyNFTScript is Script {
    function run() public {
        // 从环境变量读取合约地址
        address nftMarketAddress = vm.envAddress("NFT_MARKET_ADDRESS");
        address baseERC20Address = vm.envAddress("BASE_ERC20_ADDRESS");
        address baseERC721Address = vm.envAddress("BASE_ERC721_ADDRESS");
        
        // 要购买的NFT参数
        uint256 tokenId = 1;
        
        console.log("=== NFT Purchase Demo Script ===");
        console.log("NFTMarket Address:", nftMarketAddress);
        console.log("ERC20 Token Address:", baseERC20Address);
        console.log("ERC721 NFT Address:", baseERC721Address);
        console.log("Buyer Address:", msg.sender);
        
        // 实例化合约
        NFTMarket nftMarket = NFTMarket(nftMarketAddress);
        BaseERC20 paymentToken = BaseERC20(baseERC20Address);
        BaseERC721 nftContract = BaseERC721(baseERC721Address);
        
        // Step 1: Check listing info
        console.log("\n=== Step 1: Check NFT Listing Info ===");
        (address seller, address nftAddr, uint256 tid, string memory tokenURL,
         address payToken, uint256 price, uint256 deadline, bool active) = 
         nftMarket.listings(baseERC721Address, tokenId);
        
        require(active, "NFT not listed or already sold");
        require(block.timestamp <= deadline, "Listing has expired");
        require(seller != msg.sender, "Cannot buy your own NFT");
        
        console.log("NFT listing info:");
        console.log("- Seller:", seller);
        console.log("- Price:", price / 10**18, "tokens");
        console.log("- Deadline:", deadline);
        console.log("- Remaining time:", (deadline - block.timestamp) / 3600, "hours");
        
        vm.startBroadcast();
        
        // Step 2: Check buyer token balance
        console.log("\n=== Step 2: Check Buyer Assets ===");
        uint256 buyerBalance = paymentToken.balanceOf(msg.sender);
        console.log("Buyer token balance:", buyerBalance / 10**18, "tokens");
        require(buyerBalance >= price, "Insufficient token balance");
        
        // Step 3: Approve NFTMarket contract to spend tokens
        console.log("\n=== Step 3: Approve Token Payment ===");
        uint256 allowance = paymentToken.allowance(msg.sender, address(nftMarket));
        console.log("Current allowance:", allowance / 10**18, "tokens");
        
        if (allowance < price) {
            console.log("Insufficient allowance, approving...");
            paymentToken.approve(address(nftMarket), type(uint256).max);
            console.log("Approval successful");
        } else {
            console.log("Sufficient allowance");
        }
        
        // Step 4: Buy NFT
        console.log("\n=== Step 4: Buy NFT ===");
        console.log("Buying NFT...");
        console.log("- NFT Address:", baseERC721Address);
        console.log("- Token ID:", tokenId);
        console.log("- Payment Amount:", price / 10**18, "tokens");
        
        // 记录购买前的状态
        uint256 buyerBalanceBefore = paymentToken.balanceOf(msg.sender);
        uint256 sellerBalanceBefore = paymentToken.balanceOf(seller);
        address nftOwnerBefore = nftContract.ownerOf(tokenId);
        
        console.log("\nState before purchase:");
        console.log("- Buyer token balance:", buyerBalanceBefore / 10**18);
        console.log("- Seller token balance:", sellerBalanceBefore / 10**18);
        console.log("- NFT owner:", nftOwnerBefore);
        
        // 执行购买
        nftMarket.buyNFT(baseERC721Address, tokenId);
        
        console.log("\n[SUCCESS] NFT purchase successful!");
        
        // Step 5: Verify purchase result
        console.log("\n=== Step 5: Verify Purchase Result ===");
        uint256 buyerBalanceAfter = paymentToken.balanceOf(msg.sender);
        uint256 sellerBalanceAfter = paymentToken.balanceOf(seller);
        address nftOwnerAfter = nftContract.ownerOf(tokenId);
        
        console.log("State after purchase:");
        console.log("- Buyer token balance:", buyerBalanceAfter / 10**18);
        console.log("- Seller token balance:", sellerBalanceAfter / 10**18);
        console.log("- NFT owner:", nftOwnerAfter);
        
        console.log("\nTransaction details:");
        console.log("- Buyer paid:", (buyerBalanceBefore - buyerBalanceAfter) / 10**18, "tokens");
        console.log("- Seller received:", (sellerBalanceAfter - sellerBalanceBefore) / 10**18, "tokens");
        console.log("- Fee:", ((buyerBalanceBefore - buyerBalanceAfter) - (sellerBalanceAfter - sellerBalanceBefore)) / 10**18, "tokens");
        
        // 检查上架状态
        (, , , , , , , bool activeAfter) = nftMarket.listings(baseERC721Address, tokenId);
        console.log("- Listing status:", activeAfter ? "Still active" : "Completed");
        
        require(nftOwnerAfter == msg.sender, "NFT transfer failed");
        require(!activeAfter, "Listing status not updated");
        
        vm.stopBroadcast();
        
        console.log("\n=== Script Execution Complete ===");
        console.log("Congratulations! You have successfully purchased the NFT");
        console.log("You can now:");
        console.log("1. View transaction records on Etherscan");
        console.log("2. Re-list this NFT");
        console.log("3. Transfer to other addresses");
    }
}