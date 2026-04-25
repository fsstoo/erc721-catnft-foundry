// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console2} from "forge-std/Script.sol";
import {CatNft} from "../src/CatNft.sol";

contract DeployCatNft is Script {
    /**
     * @notice Deploys the CatNft contract
     * @return The deployed CatNft instance
     */
    function run() external returns (CatNft) {
        string memory baseURI = vm.envString("BASE_URI");

        require(bytes(baseURI).length > 0, "BASE_URI not set");

        vm.startBroadcast();
        CatNft catNft = new CatNft(baseURI);
        vm.stopBroadcast();

        console2.log("Deployed:", address(catNft));

        return catNft;
    }
}
