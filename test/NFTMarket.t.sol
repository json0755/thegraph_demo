// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "forge-std/console.sol";
import "../src/NFTMarket.sol";
import "../src/BaseERC20.sol";
import "../src/BaseERC721.sol";

contract NFTMarketTest is Test {
    NFTMarket public nftMarket;
    BaseERC20 public paymentToken;
    BaseERC721 public nftContract;
    
    address public seller = address(0x1);
    address public buyer = address(0x2);
    uint256 public constant TOKEN_ID = 1;
    uint256 public constant PRICE = 100 * 10**18; // 100 tokens
    uint256 public constant DEADLINE = 1000000000; // Future timestamp

    function setUp() public {
        // 部署合约
        paymentToken = new BaseERC20(1000000 * 10**18);
        nftContract = new BaseERC721("Test NFT", "TNFT", "https://test.com/");
        nftMarket = new NFTMarket(address(paymentToken));
        
        // 给seller铸造NFT
        nftContract.mint(seller, TOKEN_ID);
        
        // 给buyer一些代币
        paymentToken.transfer(buyer, 1000 * 10**18);
        
        // 设置授权
        vm.prank(seller);
        nftContract.approve(address(nftMarket), TOKEN_ID);
        
        vm.prank(buyer);
        paymentToken.approve(address(nftMarket), type(uint256).max);
    }

    function testListNFT() public {
        // 重构测试以避免时序问题
        
        // 1. 首先验证初始状态
        assertEq(nftContract.ownerOf(TOKEN_ID), seller, "NFT should be owned by seller");
        assertEq(nftContract.getApproved(TOKEN_ID), address(nftMarket), "NFTMarket should be approved");
        
        // 2. 计算预期的listingId
        bytes32 expectedListingId = nftMarket.getListingId(address(nftContract), TOKEN_ID);
        
        // 3. 设置事件期望（在prank之前）
        vm.expectEmit(true, true, true, true);
        emit NFTMarket.Listed(
            expectedListingId,
            address(nftContract),
            TOKEN_ID,
            "https://test.com/",
            seller,
            address(paymentToken),
            PRICE,
            DEADLINE
        );
        
        // 4. 执行list操作
        vm.prank(seller);
        nftMarket.list(address(nftContract), TOKEN_ID, PRICE, DEADLINE);
        
        // 验证listing信息
        (address listingSeller, address nftAddr, uint256 tokenId, string memory tokenURL, 
         address payToken, uint256 price, uint256 deadline, bool active) = 
         nftMarket.listings(address(nftContract), TOKEN_ID);
        
        assertEq(listingSeller, seller);
        assertEq(nftAddr, address(nftContract));
        assertEq(tokenId, TOKEN_ID);
        assertEq(tokenURL, "https://test.com/");
        assertEq(payToken, address(paymentToken));
        assertEq(price, PRICE);
        assertEq(deadline, DEADLINE);
        assertTrue(active);
    }

    function testBuyNFT() public {
        // 1. 先上架NFT
        vm.prank(seller);
        nftMarket.list(address(nftContract), TOKEN_ID, PRICE, DEADLINE);
        
        // 2. 记录购买前的余额
        uint256 sellerBalanceBefore = paymentToken.balanceOf(seller);
        uint256 buyerBalanceBefore = paymentToken.balanceOf(buyer);
        address feeRecipient = address(this); // 在测试中，部署者是测试合约
        uint256 feeRecipientBalanceBefore = paymentToken.balanceOf(feeRecipient);
        
        // 3. 计算预期值
        bytes32 expectedListingId = nftMarket.getListingId(address(nftContract), TOKEN_ID);
        uint256 expectedFee = (PRICE * 250) / 10000; // 默认手续费率2.5%
        
        // 4. 设置事件期望（在prank之前）
        vm.expectEmit(true, true, false, true);
        emit NFTMarket.Sold(expectedListingId, buyer, expectedFee);
        
        // 5. 执行购买操作
        vm.prank(buyer);
        nftMarket.buyNFT(address(nftContract), TOKEN_ID);
        
        // 验证NFT所有权转移
        assertEq(nftContract.ownerOf(TOKEN_ID), buyer);
        
        // 验证代币转移
        uint256 fee = (PRICE * 250) / 10000; // 2.5%手续费
        uint256 sellerAmount = PRICE - fee;
        
        assertEq(paymentToken.balanceOf(seller), sellerBalanceBefore + sellerAmount);
        assertEq(paymentToken.balanceOf(buyer), buyerBalanceBefore - PRICE);
        assertEq(paymentToken.balanceOf(feeRecipient), feeRecipientBalanceBefore + fee);
        
        // 验证listing状态
        (, , , , , , , bool active) = nftMarket.listings(address(nftContract), TOKEN_ID);
        assertFalse(active);
    }

    function testCancelListing() public {
        // 1. 先上架NFT
        vm.prank(seller);
        nftMarket.list(address(nftContract), TOKEN_ID, PRICE, DEADLINE);
        
        // 2. 计算预期的listingId
        bytes32 expectedListingId = nftMarket.getListingId(address(nftContract), TOKEN_ID);
        
        // 3. 设置事件期望（在prank之前）
        vm.expectEmit(true, false, false, false);
        emit NFTMarket.ListingCancelled(expectedListingId);
        
        // 4. 执行取消操作
        vm.prank(seller);
        nftMarket.cancelListing(address(nftContract), TOKEN_ID);
        
        // 验证listing状态
        (, , , , , , , bool active) = nftMarket.listings(address(nftContract), TOKEN_ID);
        assertFalse(active);
    }

    function test_RevertWhen_BuyExpiredListing() public {
        // 上架NFT，然后让时间过期
        vm.prank(seller);
        uint256 shortDeadline = block.timestamp + 100;
        nftMarket.list(address(nftContract), TOKEN_ID, PRICE, shortDeadline);
        
        // 时间前进，使listing过期
        vm.warp(shortDeadline + 1);
        
        // 尝试购买应该失败
        vm.prank(buyer);
        vm.expectRevert("Listing has expired");
        nftMarket.buyNFT(address(nftContract), TOKEN_ID);
    }
}