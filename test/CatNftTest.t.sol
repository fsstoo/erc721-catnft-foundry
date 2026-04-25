// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {CatNft} from "../src/CatNft.sol";

contract CatNftTest is Test {
    CatNft catNft;

    address USER = makeAddr("user");
    address USER2 = makeAddr("user2");
    string BASE_URI =
        "https://indigo-implicit-trout-247.mypinata.cloud/ipfs/bafybeigq6bnv7kr2ir27vvdh5ee63wf3k3eallb5eoamiec6ejjgxzqplu/";

    // WARNING: if storage layout changes, update this slot
    uint256 private constant TOKEN_COUNTER_SLOT = 7;

    function setUp() public {
        catNft = new CatNft(BASE_URI);
    }

    /*//////////////////////////////////////////////////////////////
                            MINT TESTS
    //////////////////////////////////////////////////////////////*/

    function testMintSetsOwner() public {
        vm.prank(USER);
        catNft.mintNft();

        assertEq(catNft.ownerOf(0), USER);
    }

    function testMintIncrementsSupply() public {
        vm.prank(USER);
        catNft.mintNft();

        assertEq(catNft.totalSupply(), 1);
    }

    function testMintEmitsEvent() public {
        vm.prank(USER);

        vm.expectEmit(true, true, false, false);
        emit CatNft.Minted(USER, 0);

        catNft.mintNft();
    }

    function testMintedMappingUpdates() public {
        vm.prank(USER);
        catNft.mintNft();

        assertEq(catNft.minted(USER), 1);
    }

    function testFuzz_OwnerAlwaysSet(address user) public {
        vm.assume(user != address(0));
        vm.assume(user != address(vm));
        vm.assume(user.code.length == 0);

        vm.prank(user);
        catNft.mintNft();

        assertEq(catNft.ownerOf(0), user);
    }

    function testMintToContractReverts() public {
        BadReceiver bad = new BadReceiver();

        vm.prank(address(bad));
        vm.expectRevert();
        catNft.mintNft();
    }

    /*//////////////////////////////////////////////////////////////
                        MAX SUPPLY
    //////////////////////////////////////////////////////////////*/

    function testMaxSupplyReachedFast() public {
        vm.store(
            address(catNft),
            bytes32(TOKEN_COUNTER_SLOT), // slot of s_tokenCounter
            bytes32(catNft.MAX_SUPPLY())
        );

        vm.expectRevert(CatNft.CatNft__MaxSupplyReached.selector);
        catNft.mintNft();
    }

    function testMaxPerWallet() public {
        vm.startPrank(USER);

        catNft.mintNft();
        catNft.mintNft();
        catNft.mintNft();

        vm.expectRevert(CatNft.CatNft__MaxPerWalletReached.selector);
        catNft.mintNft();

        vm.stopPrank();
    }

    function testExceedingLimitReverts() public {
        vm.startPrank(USER);

        for (uint256 i = 0; i < catNft.MAX_PER_WALLET(); i++) {
            catNft.mintNft();
        }

        vm.expectRevert(CatNft.CatNft__MaxPerWalletReached.selector);
        catNft.mintNft();

        vm.stopPrank();
    }

    function testFuzz_MintWithinLimit(uint256 mints) public {
        vm.assume(mints > 0 && mints <= catNft.MAX_PER_WALLET());

        vm.startPrank(USER);
        for (uint256 i = 0; i < mints; i++) {
            catNft.mintNft();
        }
        vm.stopPrank();

        assertEq(catNft.minted(USER), mints);
    }

    function testFuzz_TotalSupplyNeverExceedsMax(uint256 mints) public {
        vm.assume(mints > 0 && mints < 1100);

        for (uint256 i = 0; i < mints && i < catNft.MAX_SUPPLY(); i++) {
            address user = address(uint160(i + 1));
            vm.prank(user);
            catNft.mintNft();
        }

        assertLe(catNft.totalSupply(), catNft.MAX_SUPPLY());
    }

    /*//////////////////////////////////////////////////////////////
                        TOKEN URI
    //////////////////////////////////////////////////////////////*/

    function _expectedURI(uint256 tokenId) internal view returns (string memory) {
        return string(abi.encodePacked(BASE_URI, vm.toString(tokenId % catNft.MAX_REUSE()), ".json"));
    }

    function testTokenURI() public {
        vm.prank(USER);
        catNft.mintNft(); // tokenId = 0

        assertEq(catNft.tokenURI(0), _expectedURI(0));
    }

    function testTokenURIModuloLogic() public {
        vm.startPrank(USER);

        catNft.mintNft(); // 0
        catNft.mintNft(); // 1
        catNft.mintNft(); // 2

        vm.stopPrank();

        assertEq(catNft.tokenURI(0), _expectedURI(0));
        assertEq(catNft.tokenURI(1), _expectedURI(1));
        assertEq(catNft.tokenURI(2), _expectedURI(2));
    }

    function testTokenURINonexistentToken() public {
        vm.prank(USER);
        catNft.mintNft();

        vm.expectRevert(CatNft.CatNft__TokenDoesNotExist.selector);
        catNft.tokenURI(1);
    }

    function testTokenURIWrapsAround() public {
        vm.startPrank(USER);
        catNft.mintNft(); // 0
        catNft.mintNft(); // 1
        catNft.mintNft(); // 2
        vm.stopPrank();

        vm.startPrank(USER2);
        catNft.mintNft(); // 3 → should map to 0
        vm.stopPrank();

        assertEq(catNft.tokenURI(3), _expectedURI(0));
    }

    function testFuzz_TokenURIMatchesModulo(uint256 tokenId) public {
        vm.assume(tokenId < catNft.MAX_SUPPLY());

        // mint using different address for each token
        for (uint256 i = 0; i <= tokenId; i++) {
            address minter = address(uint160(i + 1)); // unique address per mint
            vm.prank(minter);
            catNft.mintNft();
        }

        uint256 expectedId = tokenId % catNft.MAX_REUSE();

        assertEq(catNft.tokenURI(tokenId), _expectedURI(expectedId));
    }
}

contract BadReceiver {}
