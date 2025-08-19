// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../src/NFTMarket.sol";
import "../src/BaseERC20.sol";
import "../src/BaseERC721.sol";

/**
 * @title ListNFTDemo Script
 * @dev 简化版NFT上架演示脚本
 * 
 * 使用方法：
 * 1. 确保.env文件中有正确的合约地址
 * 2. 运行: forge script script/ListNFTDemo.s.sol --rpc-url $RPC_URL --private-key $PRIVATE_KEY --broadcast
 * 
 * 或者在本地测试网运行：
 * forge script script/ListNFTDemo.s.sol --fork-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
 */
contract ListNFTDemoScript is Script {
    function run() public {
        // 从环境变量读取合约地址
        address nftMarketAddress = vm.envAddress("NFT_MARKET_ADDRESS");
        address baseERC20Address = vm.envAddress("BASE_ERC20_ADDRESS");
        address baseERC721Address = vm.envAddress("BASE_ERC721_ADDRESS");
        
        // NFT参数
        uint256 tokenId = 1;
        uint256 price = 100 * 10**18; // 100个代币
        uint256 deadline = block.timestamp + 7 days; // 7天有效期
        
        console.log("=== NFT Listing Demo Script ===");
        console.log("NFTMarket Address:", nftMarketAddress);
        console.log("ERC20 Token Address:", baseERC20Address);
        console.log("ERC721 NFT Address:", baseERC721Address);
        
        // 实例化合约
        NFTMarket nftMarket = NFTMarket(nftMarketAddress);
        BaseERC20 paymentToken = BaseERC20(baseERC20Address);
        BaseERC721 nftContract = BaseERC721(baseERC721Address);
        
        vm.startBroadcast();
        
        // Step 1: Mint NFT (if not exists)
        console.log("\n=== Step 1: Check and Mint NFT ===");
        try nftContract.ownerOf(tokenId) returns (address owner) {
            console.log("NFT already exists, current owner:", owner);
            require(owner == msg.sender, "You are not the owner of this NFT");
        } catch {
            console.log("NFT does not exist, minting new NFT...");
            nftContract.mint(msg.sender, tokenId);
            console.log("NFT minted successfully, tokenId:", tokenId);
        }
        
        // Step 2: Approve NFTMarket contract
        console.log("\n=== Step 2: Approve NFTMarket Contract ===");
        address approved = nftContract.getApproved(tokenId);
        if (approved != address(nftMarket)) {
            console.log("Approving NFTMarket contract...");
            nftContract.approve(address(nftMarket), tokenId);
            console.log("Approval successful");
        } else {
            console.log("Already approved to NFTMarket contract");
        }
        
        // Step 3: List NFT
        console.log("\n=== Step 3: List NFT ===");
        console.log("Listing parameters:");
        console.log("- NFT Contract Address:", address(nftContract));
        console.log("- Token ID:", tokenId);
        console.log("- Price:", price / 10**18, "tokens");
        console.log("- Deadline:", deadline);
        console.log("- Valid for:", (deadline - block.timestamp) / 86400, "days");
        
        nftMarket.list(
            address(nftContract),
            tokenId,
            price,
            deadline
        );
        
        console.log("\n[SUCCESS] NFT listed successfully!");
        
        // Step 4: Verify listing info
        console.log("\n=== Step 4: Verify Listing Info ===");
        (address seller, address nftAddr, uint256 tid, string memory tokenURL,
         address payToken, uint256 listPrice, uint256 listDeadline, bool active) = 
         nftMarket.listings(address(nftContract), tokenId);
        
        console.log("Listing info:");
        console.log("- Seller:", seller);
        console.log("- NFT Address:", nftAddr);
        console.log("- Token ID:", tid);
        console.log("- Token URL:", tokenURL);
        console.log("- Pay Token:", payToken);
        console.log("- Price:", listPrice / 10**18, "tokens");
        console.log("- Deadline:", listDeadline);
        console.log("- Status:", active ? "Active" : "Sold/Cancelled");
        
        // 计算并显示listing ID
        bytes32 listingId = nftMarket.getListingId(address(nftContract), tokenId);
        console.log("- Listing ID:");
        console.logBytes32(listingId);
        
        vm.stopBroadcast();
        
        console.log("\n=== Script Execution Complete ===");
        console.log("\nNext steps you can take:");
        console.log("1. Check transaction records on Etherscan");
        console.log("2. Use other accounts to purchase this NFT");
        console.log("3. Cancel listing if needed");
        console.log("\nExample command to buy NFT:");
        console.log("forge script script/BuyNFT.s.sol --rpc-url $RPC_URL --private-key $BUYER_PRIVATE_KEY --broadcast");
    }
}