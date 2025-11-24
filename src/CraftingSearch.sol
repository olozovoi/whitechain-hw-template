// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {ResourceNFT1155} from "./ResourceNFT1155.sol";
import {ItemNFT721} from "./ItemNFT721.sol";

/**
 * @title CraftingSearch (Template)
 *
 * @dev Implements a game system where players can search for random resources
 *      and craft them into new items using predefined recipes.
 * @author Oleksii Lozovoi
 */
contract CraftingSearch is AccessControl {
    ResourceNFT1155 public resources;
    ItemNFT721 public items;

    uint256 public constant SEARCH_COOLDOWN = 60;
    mapping (address => uint256) private _lastSearch;

    struct Recipe {
        uint256[] requiredResources;
        uint256[] requiredAmounts;
    }
    mapping (uint256 => Recipe) private recipes;

    event ResourcesFound(address indexed user, uint256[] resourceIds, uint256[] amounts);
    event ItemCrafted(address indexed user, uint256 recipeId, uint256 outputToken);

    constructor(address admin, ResourceNFT1155 _resources, ItemNFT721 _items) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        resources = _resources;
        items = _items;

        _setupRecipes();
    }

    function _setupRecipes() private {
        // Recipe 1: Cossack Sabre (3 Iron, 1 Wood, 1 Leather)
        uint256[] memory sabreIds = new uint256[](3);
        sabreIds[0] = resources.IRON(); sabreIds[1] = resources.WOOD(); sabreIds[2] = resources.LEATHER();
        uint256[] memory sabreAmounts = new uint256[](3);
        sabreAmounts[0] = 3; sabreAmounts[1] = 1; sabreAmounts[2] = 1;
        recipes[1] = Recipe(sabreIds, sabreAmounts);

        // Recipe 2: Elder Staff (2 Wood, 1 Gold, 1 Diamond)
        uint256[] memory staffIds = new uint256[](3);
        staffIds[0] = resources.WOOD(); staffIds[1] = resources.GOLD(); staffIds[2] = resources.DIAMOND();
        uint256[] memory staffAmounts = new uint256[](3);
        staffAmounts[0] = 2; staffAmounts[1] = 1; staffAmounts[2] = 1;
        recipes[2] = Recipe(staffIds, staffAmounts);

        // Recipe 3: Charakternyk Armor (4 Leather, 2 Iron, 1 Gold)
        uint256[] memory armorIds = new uint256[](3);
        armorIds[0] = resources.LEATHER(); armorIds[1] = resources.IRON(); armorIds[2] = resources.GOLD();
        uint256[] memory armorAmounts = new uint256[](3);
        armorAmounts[0] = 4; armorAmounts[1] = 2; armorAmounts[2] = 1;
        recipes[3] = Recipe(armorIds, armorAmounts);

        // Recipe 4: Battle Bracelet (4 Iron, 2 Gold, 2 Diamond)
        uint256[] memory braceletIds = new uint256[](3);
        braceletIds[0] = resources.IRON(); braceletIds[1] = resources.GOLD(); braceletIds[2] = resources.LEATHER();
        uint256[] memory braceletAmounts = new uint256[](3);
        braceletAmounts[0] = 4; braceletAmounts[1] = 2; braceletAmounts[2] = 2;
        recipes[4] = Recipe(braceletIds, braceletAmounts);
    }

    /**
     * @notice Allows players to search for random resources
     * @dev Has a 60-second cooldown between uses.
     *      Mints 3 random resources to the caller.
     */
    function search() external {
        require(block.timestamp >= _lastSearch[msg.sender]);

        uint256[] memory resourceIds = new uint256[](3);
        uint256[] memory amounts = new uint256[](3);

        for (uint256 i = 0; i < 3; i++) {
            resourceIds[i] = (uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender, i))) % 6) + 1;
            amounts[i] = 1;
        }

        resources.mintBatch(msg.sender, resourceIds, amounts);

        _lastSearch[msg.sender] = block.timestamp;
        emit ResourcesFound(msg.sender, resourceIds, amounts);
    }

    /**
     * @notice Allows players to craft items using resources
     * @dev Burns required resources and mints the output resource.
     * @param itemType ID of the recipe to use
     */
    function craft(uint256 itemType) external {
        Recipe storage recipe = recipes[itemType];

        resources.burnBatch(msg.sender, recipe.requiredResources, recipe.requiredAmounts);
        uint256 tokenId = items.mintTo(msg.sender);
        emit ItemCrafted(msg.sender, itemType, tokenId);
    }
}
