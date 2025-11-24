// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";

import {ResourceNFT1155} from "../src/ResourceNFT1155.sol";
import {ItemNFT721} from "../src/ItemNFT721.sol";
import {MagicToken} from "../src/MagicToken.sol";
import {CraftingSearch} from "../src/CraftingSearch.sol";
import {Marketplace} from "../src/Marketplace.sol";

contract TemplateTest is Test {
    ResourceNFT1155 res;
    ItemNFT721 items;
    MagicToken magic;
    CraftingSearch cs;
    Marketplace mkt;
    
    // Resource IDs
    uint256 constant WOOD = 1;
    uint256 constant IRON = 2;
    uint256 constant STONE = 3;
    uint256 constant LEATHER = 4;
    uint256 constant GOLD = 5;
    uint256 constant DIAMOND = 6;

    // Recipe IDs
    uint256 constant COSSACK_SABRE = 1;      // 3 Iron, 1 Wood, 1 Leather
    uint256 constant ELDER_STAFF = 2;        // 2 Wood, 1 Gold, 1 Diamond
    uint256 constant CHARAKTERNYK_ARMOR = 3; // 4 Leather, 2 Iron, 1 Gold
    uint256 constant BATTLE_BRACELET = 4;    // 4 Iron, 2 Gold, 2 Diamond

    address admin = address(0xA11CE);

    address alice = address(0x1);
    address bob = address(0x2);

    function setUp() public {
        res = new ResourceNFT1155(admin);
        items = new ItemNFT721(admin);
        magic = new MagicToken(admin);
        cs = new CraftingSearch(admin, res, items);
        mkt = new Marketplace(admin, items, magic);

        // wire roles (mirrors Deploy.s.sol)
        vm.startPrank(admin);
        res.grantRole(res.MINTER_ROLE(), address(cs));
        res.grantRole(res.BURNER_ROLE(), address(cs));
        items.grantRole(items.MINTER_ROLE(), address(cs));
        items.grantRole(items.BURNER_ROLE(), address(mkt));
        magic.grantRole(magic.MARKET_ROLE(), address(mkt));
        vm.stopPrank();
    }

    function test_deployed_and_roles_wired() public {
        // contracts deployed
        assertTrue(address(res) != address(0));
        assertTrue(address(items) != address(0));
        assertTrue(address(magic) != address(0));
        assertTrue(address(cs) != address(0));
        assertTrue(address(mkt) != address(0));

        // core roles wired
        assertTrue(res.hasRole(res.MINTER_ROLE(), address(cs)));
        assertTrue(res.hasRole(res.BURNER_ROLE(), address(cs)));
        assertTrue(items.hasRole(items.MINTER_ROLE(), address(cs)));
        assertTrue(items.hasRole(items.BURNER_ROLE(), address(mkt)));
        assertTrue(magic.hasRole(magic.MARKET_ROLE(), address(mkt)));
    }

    // TODO(student): add real tests as you implement features:
    // - search() cooldown + 3 random ERC1155 mints
    // - craft() recipes: burn ERC1155 + mint ERC721
    // - marketplace listing + purchase: burn ERC721 + mint MAGIC to seller

    function _totalBalance(address user) private view returns (uint) {
        uint256 totalBalance = 0;
        for (uint256 i = 1; i <= 6; i++) {
            totalBalance += res.balanceOf(user, i);
        }
        return totalBalance;
    }

    function test_search_firstTry() public {
        // Verify Alice starts with no resources
        assertEq(res.balanceOf(alice, WOOD), 0);
        assertEq(res.balanceOf(alice, STONE), 0);
        assertEq(res.balanceOf(alice, IRON), 0);
        assertEq(res.balanceOf(alice, LEATHER), 0);
        assertEq(res.balanceOf(alice, GOLD), 0);
        assertEq(res.balanceOf(alice, DIAMOND), 0);

        vm.prank(alice);
        cs.search();

        // Verify resources were minted to Alice
        assertEq(_totalBalance(alice), 3);
    }

    
    function test_search_timeout() public {
        vm.prank(alice);
        cs.search();
        assertEq(_totalBalance(alice), 3);

        vm.expectRevert();
        cs.search();
    }

    function test_craft_cossackSabre() public {
        // Mint required resources to Alice
        vm.prank(address(cs));
        uint256[] memory resIds = new uint256[](3);
        resIds[0] = IRON; resIds[1] = WOOD; resIds[2] = LEATHER;
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 3; amounts[1] = 1; amounts[2] = 1;
        res.mintBatch(alice, resIds, amounts);

        // Verify Alice has resources
        assertEq(res.balanceOf(alice, IRON), 3);
        assertEq(res.balanceOf(alice, WOOD), 1);
        assertEq(res.balanceOf(alice, LEATHER), 1);
        assertEq(items.balanceOf(alice), 0);

        // Craft Cossack Sabre
        vm.prank(alice);
        cs.craft(COSSACK_SABRE);

        // Verify resources were burned
        assertEq(res.balanceOf(alice, IRON), 0);
        assertEq(res.balanceOf(alice, WOOD), 0);
        assertEq(res.balanceOf(alice, LEATHER), 0);

        // Verify item was minted
        assertEq(items.balanceOf(alice), 1);
    }

    function test_craft_elderStaff() public {
        vm.prank(address(cs));
        uint256[] memory resIds = new uint256[](3);
        resIds[0] = WOOD; resIds[1] = GOLD; resIds[2] = DIAMOND;
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 2; amounts[1] = 1; amounts[2] = 1;
        res.mintBatch(alice, resIds, amounts);

        // Verify Alice has resources
        assertEq(res.balanceOf(alice, WOOD), 2);
        assertEq(res.balanceOf(alice, GOLD), 1);
        assertEq(res.balanceOf(alice, DIAMOND), 1);

        // Craft Elder Staff
        vm.prank(alice);
        cs.craft(ELDER_STAFF);

        // Verify resources were burned
        assertEq(res.balanceOf(alice, WOOD), 0);
        assertEq(res.balanceOf(alice, GOLD), 0);
        assertEq(res.balanceOf(alice, DIAMOND), 0);

        // Verify item was minted
        assertEq(items.balanceOf(alice), 1);
    }

    function test_craft_charakternykArmor() public {
        vm.prank(address(cs));
        uint256[] memory resIds = new uint256[](3);
        resIds[0] = LEATHER; resIds[1] = IRON; resIds[2] = GOLD;
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 4; amounts[1] = 2; amounts[2] = 1;
        res.mintBatch(alice, resIds, amounts);

        // Craft Charakternyk Armor
        vm.prank(alice);
        cs.craft(CHARAKTERNYK_ARMOR);

        // Verify resources were burned
        assertEq(res.balanceOf(alice, LEATHER), 0);
        assertEq(res.balanceOf(alice, IRON), 0);
        assertEq(res.balanceOf(alice, GOLD), 0);

        // Verify item was minted
        assertEq(items.balanceOf(alice), 1);
    }

    function test_craft_battleBracelet() public {
        vm.prank(address(cs));
        uint256[] memory resIds = new uint256[](3);
        resIds[0] = IRON; resIds[1] = GOLD; resIds[2] = LEATHER;
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 4; amounts[1] = 2; amounts[2] = 2;
        res.mintBatch(alice, resIds, amounts);

        // Craft Battle Bracelet
        vm.prank(alice);
        cs.craft(BATTLE_BRACELET);

        // Verify resources were burned
        assertEq(res.balanceOf(alice, IRON), 0);
        assertEq(res.balanceOf(alice, GOLD), 0);
        assertEq(res.balanceOf(alice, DIAMOND), 0);

        // Verify item was minted
        assertEq(items.balanceOf(alice), 1);
    }

    function test_craft_insufficientResources() public {
        // Give Alice only 2 Iron instead of 3
        vm.prank(address(cs));
        uint256[] memory resIds = new uint256[](3);
        resIds[0] = IRON; resIds[1] = WOOD; resIds[2] = LEATHER;
        uint256[] memory amounts = new uint256[](3);
        amounts[0] = 2; amounts[1] = 1; amounts[2] = 1;
        res.mintBatch(alice, resIds, amounts);

        // Craft should fail due to insufficient Iron
        vm.prank(alice);
        vm.expectRevert();
        cs.craft(COSSACK_SABRE);

        // Verify no item was minted
        assertEq(items.balanceOf(alice), 0);
    }

    function test_craft_noResources() public {
        // Alice has no resources
        assertEq(res.balanceOf(alice, IRON), 0);
        assertEq(res.balanceOf(alice, WOOD), 0);
        assertEq(res.balanceOf(alice, LEATHER), 0);

        // Craft should fail
        vm.prank(alice);
        vm.expectRevert();
        cs.craft(COSSACK_SABRE);

        // Verify no item was minted
        assertEq(items.balanceOf(alice), 0);
    }

    function test_listing_basicList() public {
        // Mint NFT to Alice
        vm.prank(address(cs));
        uint256 tokenId = items.mintTo(alice);

        // Verify Alice owns the NFT
        assertEq(items.ownerOf(tokenId), alice);

        // Alice lists the NFT for 100 wei
        vm.startPrank(alice);
        items.approve(address(mkt), tokenId);
        mkt.list(tokenId, 100);
        // Verify NFT is now owned by marketplace
        assertEq(items.ownerOf(tokenId), address(mkt));
    }

    function test_listing_notOwner() public {
        // Mint NFT to Alice
        vm.prank(address(cs));
        uint256 tokenId = items.mintTo(alice);

        // Bob tries to list Alice's NFT
        vm.prank(bob);
        vm.expectRevert();
        mkt.list(tokenId, 100);

        // Verify NFT is still owned by Alice
        assertEq(items.ownerOf(tokenId), alice);
    }

    
    function test_listing_zeroPriceFails() public {
        // Mint NFT to Alice
        vm.prank(address(cs));
        uint256 tokenId = items.mintTo(alice);

        // Alice tries to list with zero price
        vm.prank(alice);
        items.approve(address(mkt), tokenId);
        vm.expectRevert();
        mkt.list(tokenId, 0);

        // Verify NFT is still owned by Alice
        assertEq(items.ownerOf(tokenId), alice);
    }

    
    function test_purchase_basicPurchase() public {
        // Mint NFT to Alice
        vm.prank(address(cs));
        uint256 tokenId = items.mintTo(alice);

        // Alice lists the NFT for 100 wei
        uint256 price = 100;
        vm.startPrank(alice);
        items.approve(address(mkt), tokenId);
        mkt.list(tokenId, price);
        vm.stopPrank();

        // Bob purchases the NFT
        vm.prank(bob);
        mkt.purchase(tokenId);

        // Verify NFT was burned (no owner)
        vm.expectRevert();
        items.ownerOf(tokenId);

        // Verify seller received MAGIC tokens
        assertEq(magic.balanceOf(alice), price);
    }

    function test_purchase_notListed() public {
        // Mint NFT to Alice
        vm.prank(address(cs));
        uint256 tokenId = items.mintTo(alice);

        // Bob tries to purchase unlisted NFT
        vm.prank(bob);
        vm.expectRevert();
        mkt.purchase(tokenId);

        // Verify Alice still owns the NFT
        assertEq(items.ownerOf(tokenId), alice);
    }

    function test_purchase_alreadyPurchased() public {
        // Mint NFT to Alice
        vm.prank(address(cs));
        uint256 tokenId = items.mintTo(alice);

        // Alice lists the NFT
        vm.startPrank(alice);
        items.approve(address(mkt), tokenId);
        mkt.list(tokenId, 100);
        vm.stopPrank();

        // Bob purchases the NFT
        vm.prank(bob);
        mkt.purchase(tokenId);

        // Verify NFT was burned
        vm.expectRevert();
        items.ownerOf(tokenId);

        // Charlie tries to purchase the same NFT (already burned)
        vm.prank(address(0x3));
        vm.expectRevert();
        mkt.purchase(tokenId);
    }
}
