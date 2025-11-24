// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ItemNFT721} from "./ItemNFT721.sol";
import {MagicToken} from "./MagicToken.sol";

/**
 * @title Marketplace
 * @notice NFT Marketplace with safe transfer and burn capabilities
 * @dev Implements a marketplace that can:
 *      1. Receive NFTs from players
 *      2. Safely burn NFTs as the owner (following the recommended pattern)
 *      3. Handle listings and sales of NFTs
 * @author Oleksii Lozovoi
 */
contract Marketplace is AccessControl {
    ItemNFT721 public items;
    MagicToken public magic;

    struct Listing {
        address seller;
        uint256 price;
    }

    mapping (uint256 => Listing) private _listings;

    constructor(address admin, ItemNFT721 _items, MagicToken _magic) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        items = _items;
        magic = _magic;
    }

    /**
     * @notice Lists an NFT for sale
     * @dev Transfers the NFT to the marketplace and creates a listing
     * @param tokenId The ID of the token to list
     * @param price The listing price in wei
     */
    function list(uint256 tokenId, uint256 price) external {
        require(items.ownerOf(tokenId) == msg.sender, "incorrect owner"); // correct owner
        require(price > 0, "price must be > 0");

        items.transferFrom(msg.sender, address(this), tokenId);

        _listings[tokenId] = Listing(msg.sender, price);
    }

    /**
     * @notice Cancels a listing and returns NFT to seller
     * @dev Only the seller can cancel their listing
     * @param tokenId ID of the token listing to cancel
     */
    function delist(uint256 tokenId) external {
        Listing memory listing = _listings[tokenId];
        require(listing.seller != address(0)); // not listed already
        require(listing.seller == msg.sender); // correct owner
        
        delete _listings[tokenId];
        items.safeTransferFrom(address(this), listing.seller, tokenId);
    }

    /**
     * @notice Purchases a listed NFT
     * @dev Mints MAGIC tokens to seller and burns NFT
     * @param tokenId ID of the token to purchase
     */
    function purchase(uint256 tokenId) external {
        Listing memory listing = _listings[tokenId];
        require(listing.seller != address(0)); // must be listed

        delete _listings[tokenId];
        magic.mint(listing.seller, listing.price);
        items.burn(tokenId);
    }
}
