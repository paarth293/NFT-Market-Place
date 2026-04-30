// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

// OpenZeppelin v5 imports
// NOTE: Counters.sol was removed in OZ v5 — using plain uint256 instead
// NOTE: ERC721URIStorage already extends ERC721, so no need to import ERC721.sol separately
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";

import 'hardhat/console.sol';

contract NFTMarketplace is ERC721URIStorage {
    uint256 private _tokenIds;   // OZ v5: Counters removed, use plain uint256
    uint256 private _itemsSold;

    uint256 listingPrice = 0.015 ether;

    address payable owner;

    mapping(uint256 => MarketItem) private idToMarketItem;

    struct MarketItem {
        uint256 tokenId;
        address payable seller;
        address payable buyer;
        uint256 price;
        bool sold;
    }

    event MarketItemCreated(
        uint256 indexed tokenId,
        address seller,
        address owner,
        uint256 price,
        bool sold
    );

    modifier onlyOwner {
        require(msg.sender == owner, "Only owner can change the price of the listed item");
        _;
    }

    constructor() ERC721("NFT Metaverse Token", "NFTM") {   //name and symbol is passed to the parent constructor of ERC721
        owner = payable(msg.sender);
    }

    function updateListingPrice(uint256 _listingPrice) public payable onlyOwner{
        listingPrice = _listingPrice;
    }
}