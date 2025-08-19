// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./BaseERC20.sol"; // 导入自定义ERC20扩展Token接口
import "./BaseERC721.sol"; // 导入NFT合约接口

// NFTMarket 合约，支持用自定义ERC20扩展Token买卖NFT
contract NFTMarket is ITokenReceiver {
    // 记录NFT的上架信息
    struct Listing {
        address seller; // 卖家地址
        address nftAddress; // NFT合约地址
        uint256 tokenId; // NFT的ID
        string tokenURL; // NFT元数据URL
        address payToken; // 支付代币地址
        uint256 price; // 售价（多少个Token）
        uint256 deadline; // 上架截止时间
        bool active; // 是否仍在售卖
    }

    // 事件定义
    event Listed(
        bytes32 indexed listingId,
        address indexed nft,
        uint256 indexed tokenId,
        string tokenURL,
        address seller,
        address payToken,
        uint256 price,
        uint256 deadline
    );

    event Sold(
        bytes32 indexed listingId,
        address indexed buyer,
        uint256 fee
    );

    event ListingCancelled(
        bytes32 indexed listingId
    );

    // NFT唯一标识（nft合约+tokenId）到上架信息的映射
    mapping(address => mapping(uint256 => Listing)) public listings;

    BaseERC20 public paymentToken; // 支付用的ERC20扩展Token
    uint256 public feeRate = 250; // 手续费率 2.5% (250/10000)
    address public feeRecipient; // 手续费接收地址

    /**
     * @dev 构造函数，初始化支付Token
     * @param tokenAddress 支付Token合约地址
     */
    constructor(address tokenAddress) {
        paymentToken = BaseERC20(tokenAddress); // 设置支付Token
        feeRecipient = msg.sender; // 默认部署者为手续费接收者
    }

    /**
     * @dev 生成listing的唯一ID
     */
    function getListingId(address nftAddress, uint256 tokenId) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(nftAddress, tokenId));
    }

    /**
     * @dev 上架NFT，设置价格
     * @param nftAddress NFT合约地址
     * @param tokenId NFT的ID
     * @param price 售价（多少个Token）
     * @param deadline 上架截止时间
     */
    function list(address nftAddress, uint256 tokenId, uint256 price, uint256 deadline) public {
        require(price > 0, "The price must be greater than 0"); // 价格校验
        require(deadline > block.timestamp, "Deadline must be in the future"); // 截止时间校验
        BaseERC721 nft = BaseERC721(nftAddress); // 实例化NFT合约
        address owner = nft.ownerOf(tokenId);
        require(owner == msg.sender, "You are not an NFT holder"); // 必须是持有者
        require(
            nft.getApproved(tokenId) == address(this) || nft.isApprovedForAll(msg.sender, address(this)),
            "The contract is not authorized to transfer the NFT"
        ); // 合约必须有转移权限
        
        string memory tokenURL = nft.tokenURI(tokenId); // 获取NFT元数据URL
        bytes32 listingId = getListingId(nftAddress, tokenId);
        
        listings[nftAddress][tokenId] = Listing({
            seller: msg.sender,
            nftAddress: nftAddress,
            tokenId: tokenId,
            tokenURL: tokenURL,
            payToken: address(paymentToken),
            price: price,
            deadline: deadline,
            active: true
        }); // 记录上架信息
        
        emit Listed(
            listingId,
            nftAddress,
            tokenId,
            tokenURL,
            msg.sender,
            address(paymentToken),
            price,
            deadline
        );
    }

    /**
     * @dev 购买NFT，支付Token获得NFT
     * @param nftAddress NFT合约地址
     * @param tokenId NFT的ID
     */
    function buyNFT(address nftAddress, uint256 tokenId) public {
        Listing storage item = listings[nftAddress][tokenId]; // 获取上架信息
        require(item.active, "NFT not available"); // 必须已上架
        require(item.seller != address(0), "Invalid seller");
        require(block.timestamp <= item.deadline, "Listing has expired"); // 检查是否过期
        require(paymentToken.allowance(msg.sender, address(this)) >= item.price, "Token authorization is insufficient"); // 检查授权
        require(paymentToken.balanceOf(msg.sender) >= item.price, "Token balance is insufficient"); // 检查余额
        
        // 计算手续费
        uint256 fee = (item.price * feeRate) / 10000;
        uint256 sellerAmount = item.price - fee;
        
        // 转账Token给卖家和手续费接收者
        require(paymentToken.transferFrom(msg.sender, item.seller, sellerAmount), "Token transfer to seller failed");
        if (fee > 0) {
            require(paymentToken.transferFrom(msg.sender, feeRecipient, fee), "Fee transfer failed");
        }
        
        // 转移NFT给买家
        BaseERC721 nft = BaseERC721(nftAddress);
        nft.transferFrom(item.seller, msg.sender, tokenId);
        
        bytes32 listingId = getListingId(nftAddress, tokenId);
        item.active = false; // 标记为已售出
        
        emit Sold(listingId, msg.sender, fee);
    }

    /**
     * @dev ERC20扩展Token的回调，支持带data的转账购买NFT
     * @param from 付款人
     * @param amount 支付的Token数量
     * @param data 附加数据，需包含NFT合约地址和tokenId
     */
    function tokensReceived(address from, uint256 amount, bytes calldata data) external {
        require(msg.sender == address(paymentToken), "Only callbacks for specified tokens are accepted"); // 只允许指定Token回调
        require(data.length == 64, "Data parameter format error"); // 地址(32字节)+tokenId(32字节)
        address nftAddress;
        uint256 tokenId;
        // 解析data参数
        assembly {
            nftAddress := calldataload(data.offset)
            tokenId := calldataload(add(data.offset, 32))
        }
        Listing storage item = listings[nftAddress][tokenId]; // 获取上架信息
        require(item.active, "NFT not available");
        require(block.timestamp <= item.deadline, "Listing has expired"); // 检查是否过期
        require(item.price == amount, "Payment amount does not match");
        
        // 计算手续费
        uint256 fee = (amount * feeRate) / 10000;
        uint256 sellerAmount = amount - fee;
        
        // 转账Token给卖家和手续费接收者
        require(paymentToken.transfer(item.seller, sellerAmount), "Token transfer to seller failed");
        if (fee > 0) {
            require(paymentToken.transfer(feeRecipient, fee), "Fee transfer failed");
        }
        
        // 转移NFT给买家
        BaseERC721 nft = BaseERC721(nftAddress);
        nft.transferFrom(item.seller, from, tokenId);
        
        bytes32 listingId = getListingId(nftAddress, tokenId);
        item.active = false; // 标记为已售出
        
        emit Sold(listingId, from, fee);
    }

    /**
     * @dev 取消上架NFT
     * @param nftAddress NFT合约地址
     * @param tokenId NFT的ID
     */
    function cancelListing(address nftAddress, uint256 tokenId) public {
        Listing storage item = listings[nftAddress][tokenId];
        require(item.active, "Listing not active");
        require(item.seller == msg.sender, "Only seller can cancel");
        
        bytes32 listingId = getListingId(nftAddress, tokenId);
        item.active = false;
        
        emit ListingCancelled(listingId);
    }

    /**
     * @dev 设置手续费率（仅合约拥有者）
     * @param newFeeRate 新的手续费率（基点，10000 = 100%）
     */
    function setFeeRate(uint256 newFeeRate) public {
        require(msg.sender == feeRecipient, "Only fee recipient can set fee rate");
        require(newFeeRate <= 1000, "Fee rate cannot exceed 10%"); // 最大10%
        feeRate = newFeeRate;
    }

    /**
     * @dev 设置手续费接收地址（仅当前手续费接收者）
     * @param newFeeRecipient 新的手续费接收地址
     */
    function setFeeRecipient(address newFeeRecipient) public {
        require(msg.sender == feeRecipient, "Only current fee recipient can change");
        require(newFeeRecipient != address(0), "Invalid address");
        feeRecipient = newFeeRecipient;
    }

    /**
     * @dev 兼容接口声明的tokensReceived（如果接口只声明了address,uint256）
     */
    function tokensReceived(address, uint256) external pure override {
        // 这里可以留空或revert，防止被误用
        revert("Use tokensReceived(address,uint256,bytes) only");
    }
}