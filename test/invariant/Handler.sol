// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {CatNft} from "../../src/CatNft.sol";

contract Handler is Test {
    CatNft public catNft;

    address[] public users;
    uint256 public expectedSupply;

    constructor(CatNft _catNft) {
        catNft = _catNft;

        users.push(makeAddr("user1"));
        users.push(makeAddr("user2"));
        users.push(makeAddr("user3"));
        users.push(makeAddr("user4"));
    }

    function mint(uint256 userIndex) public {
        address user = users[userIndex % users.length];

        vm.prank(user);

        try catNft.mintNft() {
            expectedSupply++;
        } catch {}
    }

    function getUsers() external view returns (address[] memory) {
        return users;
    }
}
