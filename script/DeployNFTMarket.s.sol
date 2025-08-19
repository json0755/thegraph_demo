// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../src/NFTMarket.sol";
import "../src/BaseERC20.sol";
import "../src/BaseERC721.sol";

contract DeployNFTMarket is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        // 部署ERC20代币合约（用于支付）
        BaseERC20 paymentToken = new BaseERC20(1000000 * 10**18); // 1,000,000 tokens
        console.log("BaseERC20 deployed at:", address(paymentToken));

        // 部署ERC721 NFT合约（用于测试）
        BaseERC721 nftContract = new BaseERC721(
            "Test NFT",
            "TNFT", 
            "https://gateway.pinata.cloud/ipfs/bafkreidb6munmoilyyhaimrsyge5eedvsmdgfz2qs7zkj5vmdvfsgwqo3u"
        );
        console.log("BaseERC721 deployed at:", address(nftContract));

        // 部署NFTMarket合约
        NFTMarket nftMarket = new NFTMarket(address(paymentToken));
        console.log("NFTMarket deployed at:", address(nftMarket));

        // 输出部署信息
        console.log("\n=== Deployment Summary ===");
        console.log("Payment Token (BaseERC20):", address(paymentToken));
        console.log("NFT Contract (BaseERC721):", address(nftContract));
        console.log("NFT Market:", address(nftMarket));
        console.log("Fee Recipient:", nftMarket.feeRecipient());
        console.log("Fee Rate:", nftMarket.feeRate(), "(basis points)");

        vm.stopBroadcast();
    }

    function deployForTesting() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        // 部署合约
        BaseERC20 paymentToken = new BaseERC20(1000000 * 10**18);
        BaseERC721 nftContract = new BaseERC721(
            "Test NFT",
            "TNFT", 
            "https://gateway.pinata.cloud/ipfs/bafkreidb6munmoilyyhaimrsyge5eedvsmdgfz2qs7zkj5vmdvfsgwqo3u"
        );
        NFTMarket nftMarket = new NFTMarket(address(paymentToken));

        // 为测试铸造一些NFT
        for (uint256 i = 1; i <= 5; i++) {
            nftContract.mint(msg.sender, i);
        }

        // 给部署者一些代币用于测试
        // (代币已经在构造函数中分配给部署者)

        console.log("\n=== Test Setup Complete ===");
        console.log("Minted NFTs with IDs 1-5 to:", msg.sender);
        console.log("Payment tokens balance:", paymentToken.balanceOf(msg.sender));

        vm.stopBroadcast();
    }
}