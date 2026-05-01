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

    function getListingPrice() public view returns(uint256){  //listingPrice is a state variable and to read it we have to give view
        return listingPrice;
    }

    //creating the create nft token function

    function createToken(string memory tokenURI, uint256 price) public payable returns(uint256){
        _tokenIds++;
        uint256 newItemId = _tokenIds;
        _mint(msg.sender, newItemId);
        _setTokenURI(newItemId, tokenURI);
        
        createMarketItem(newItemId, price);
        return newItemId;
    }

    function createMarketItem(uint256 tokenId, uint256 price) private {
        require(price > 0, "Price must be greater than 0");
        require(msg.value == listingPrice, "Price must be equal to the listing Price");
        idToMarketItem[tokenId] = MarketItem(
            tokenId,
            payable(msg.sender),
            payable(address(this)),
            price,
            false
        );
        
        _transfer(msg.sender, address(this), tokenId);

        emit MarketItemCreated(tokenId, msg.sender, address(this), price, false);
    }

    function reSellToken(uint256 tokenId, uint256 price) public payable {
        require(idToMarketItem[tokenId].seller == msg.sender, "You are not the seller of this token");
        require(msg.value == listingPrice, "Price must be equal to the listing price");
        idToMarketItem[tokenId].sold = false;
        idToMarketItem[tokenId].seller = payable(msg.sender); 
        idToMarketItem[tokenId].buyer = payable(address(this));
        idToMarketItem[tokenId].price = price;

        _itemsSold--;

        _transfer(msg.sender, address(this), tokenId);
    }

    //create market sale function

    function createMarketSale(uint256 tokenId) public payable {
        uint256 price = idToMarketItem[tokenId].price;
        
        require(msg.value == price, "Price must be equal to the listing price");
        
        idToMarketItem[tokenId].seller = payable(msg.sender);
        idToMarketItem[tokenId].buyer = payable(address(0));
        idToMarketItem[tokenId].sold = true;
        idToMarketItem[tokenId].price = 0;
        
        _itemsSold++;
        _transfer(address(this), msg.sender, tokenId);
        payable(owner).transfer(listingPrice);
        payable(idToMarketItem[tokenId].seller).transfer(msg.value);
    }

    //unsold nft

    function fetchMarketItems() public view returns(MarketItem[] memory){
        uint256 itemCount = _tokenIds;
        uint256 unsoldItemCount = _tokenIds - _itemsSold;
        MarketItem[] memory items = new MarketItem[](unsoldItemCount);
        uint256 currentIndex = 0; 

        for(uint256 i = 1; i <= itemCount; i++){
            if(idToMarketItem[i].buyer == address(this)) {
                uint256 currentId = i;

                MarketItem storage currentItem = idToMarketItem[currentId];
                items[currentIndex] = currentItem; 
                currentIndex++;
            }
        }
        return items;
    }

    
    
}