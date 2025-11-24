// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ItemNFT721
 * @notice ERC721 Non-Fungible Token contract for game items with role-based access control
 * @dev Implements a minimal ERC721 token with minting and burning capabilities
 *      controlled by specific roles. Designed for use with a game crafting system.
 * @author Oleksii Lozovoi
 */
contract ItemNFT721 is ERC721, AccessControl {
    /**
     * @dev Role that allows minting new items
     * @notice Should be granted to the CraftingSearch contract
     */
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    /**
     * @dev Role that allows burning items
     * @notice Should be granted to authorized Marketplace contracts
     */
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");
    uint256 public nextId = 1;

    constructor(address admin) ERC721("Cossack Items", "CITEM") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mints a new item to a specified address
     * @dev Increments the token counter and assigns the new ID.
     *      Can only be called by accounts with MINTER_ROLE.
     * @param to Address that will receive the newly minted item
     * @return id The ID of the newly minted item
     */
    function mintTo(
        address to
    ) external onlyRole(MINTER_ROLE) returns (uint256) {
        uint256 id = nextId++;
        _safeMint(to, id);
        return id;
    }

    /**
     * @notice Burns an existing item
     * @dev Destroys the token and removes it from circulation.
     *      Can only be called by accounts with BURNER_ROLE.
     * @param tokenId The ID of the token to burn
     */
    function burn(uint256 tokenId) external onlyRole(BURNER_ROLE) {
        _burn(tokenId);
    }

    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC721, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
