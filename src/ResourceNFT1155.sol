// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC1155} from "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ResourceNFT1155
 * @notice ERC1155 Multi-Token Standard contract for game resources
 * @dev Implements a resource management system with role-based minting and burning.
 *      Designed to work with a crafting system where resources are consumed
 *      and created through gameplay actions.
 * @author Oleksii Lozovoi
 */
contract ResourceNFT1155 is ERC1155, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE"); // assign to CraftingSearch
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE"); // assign to CraftingSearch

    /**
     * @notice Example of resourse definition.
     *
     */
    uint256 public constant WOOD = 1;
    uint256 public constant IRON = 2;
    uint256 public constant STONE = 3;
    uint256 public constant LEATHER = 4;
    uint256 public constant GOLD = 5;
    uint256 public constant DIAMOND = 6;

    constructor(address admin) ERC1155("") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
    }

    /**
     * @notice Mints multiple resource types to a specified address
     * @dev Can only be called by accounts with MINTER_ROLE.
     *      More gas efficient than multiple single mints.
     * @param to Address that will receive the resources
     * @param ids Array of resource type IDs to mint
     * @param amounts Array of amounts for each resource type
     */
    function mintBatch(
        address to,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyRole(MINTER_ROLE) {
        _mintBatch(to, ids, amounts, "");
    }

    /**
     * @notice Burns multiple resource types from a specified address
     * @dev Can only be called by accounts with BURNER_ROLE.
     *      More gas efficient than multiple single burns.
     * @param from Address that owns the resources to burn
     * @param ids Array of resource type IDs to burn
     * @param amounts Array of amounts for each resource type
     */
    function burnBatch(
        address from,
        uint256[] calldata ids,
        uint256[] calldata amounts
    ) external onlyRole(BURNER_ROLE) {
        _burnBatch(from, ids, amounts);
    }

    /// @inheritdoc ERC1155
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC1155, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
