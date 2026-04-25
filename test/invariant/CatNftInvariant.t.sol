// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {StdInvariant, Test} from "forge-std/Test.sol";
import {CatNft} from "../../src/CatNft.sol";
import {Handler} from "./Handler.sol";

contract CatNftInvariant is StdInvariant, Test {
    CatNft catNft;
    Handler handler;

    function setUp() public {
        catNft = new CatNft(
            "https://indigo-implicit-trout-247.mypinata.cloud/ipfs/bafybeigq6bnv7kr2ir27vvdh5ee63wf3k3eallb5eoamiec6ejjgxzqplu/"
        );

        handler = new Handler(catNft);

        targetContract(address(handler));
    }

    /*//////////////////////////////////////////////////////////////
                        INVARIANTS
    //////////////////////////////////////////////////////////////*/

    function invariant_TotalSupplyNeverExceedsMax() public view {
        assertLe(catNft.totalSupply(), catNft.MAX_SUPPLY());
        assertEq(catNft.totalSupply(), handler.expectedSupply());
    }

    function invariant_MaxPerWalletRespected() public view {
        address[] memory users = handler.getUsers();

        for (uint256 i = 0; i < users.length; i++) {
            assertLe(catNft.minted(users[i]), catNft.MAX_PER_WALLET());
        }
    }

    function invariant_OwnersExistForMintedTokens() public view {
        uint256 supply = catNft.totalSupply();

        for (uint256 i = 0; i < supply; i++) {
            address owner = catNft.ownerOf(i);
            assertTrue(owner != address(0));
        }
    }

    function invariant_TokenURIDoesNotRevert() public view {
        uint256 supply = catNft.totalSupply();

        for (uint256 i = 0; i < supply; i++) {
            catNft.tokenURI(i); // should not revert
        }
    }
}
