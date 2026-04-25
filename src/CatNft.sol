// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {Strings} from "@openzeppelin/contracts/utils/Strings.sol";

/**
 * @title CatNft
 * @author FSTO
 * @notice A simple ERC721 NFT contract with capped supply and per-wallet mint limits
 * @dev
 * - Uses sequential token IDs starting from 0
 * - Limits total supply and per-wallet minting
 * - Metadata is reused across 3 variations using modulo logic
 */
contract CatNft is ERC721, Ownable {
    /*//////////////////////////////////////////////////////////////
                                 ERRORS
    //////////////////////////////////////////////////////////////*/

    /// @notice Thrown when max NFT supply is reached
    error CatNft__MaxSupplyReached();

    /// @notice Thrown when a wallet exceeds allowed mint limit
    error CatNft__MaxPerWalletReached();

    /// @notice Thrown when querying a non-existent token
    error CatNft__TokenDoesNotExist();

    /*//////////////////////////////////////////////////////////////
                            STATE VARIABLES
    //////////////////////////////////////////////////////////////*/

    /// @notice Maximum NFTs that can ever be minted
    uint256 public constant MAX_SUPPLY = 1000;

    /// @notice Maximum NFTs a single wallet can mint
    uint256 public constant MAX_PER_WALLET = 3;

    /// @notice Number of metadata variants reused across NFTs
    uint256 public constant MAX_REUSE = 3;

    /// @dev Tracks the next token ID to mint
    uint256 private s_tokenCounter;

    /// @dev Base URI for metadata
    string private s_baseURI;

    /// @notice Tracks how many NFTs each address has minted
    mapping(address => uint256) public minted;

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Emitted when an NFT is minted
    event Minted(address indexed user, uint256 indexed tokenId);

    /*//////////////////////////////////////////////////////////////
                               CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    /**
     * @param baseURI Base metadata URI
     */
    constructor(string memory baseURI) ERC721("KITTENS", "CAT") Ownable(msg.sender) {
        s_tokenCounter = 0;
        s_baseURI = baseURI;
    }

    /*//////////////////////////////////////////////////////////////
                               FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Mints a new NFT to the caller
     * @dev Enforces total supply and per-wallet mint limits
     */
    function mintNft() external {
        if (s_tokenCounter >= MAX_SUPPLY) {
            revert CatNft__MaxSupplyReached();
        }

        if (minted[msg.sender] >= MAX_PER_WALLET) {
            revert CatNft__MaxPerWalletReached();
        }

        uint256 tokenId = s_tokenCounter;

        // EFFECTS (update state before external interaction)
        s_tokenCounter++;
        minted[msg.sender]++;

        // INTERACTION (external call)
        _safeMint(msg.sender, tokenId);

        emit Minted(msg.sender, tokenId);
    }

    /**
     * @notice Returns metadata URI for a given token
     * @param tokenId The NFT ID
     * @return URI string for metadata
     */
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        if (_ownerOf(tokenId) == address(0)) {
            revert CatNft__TokenDoesNotExist();
        }

        /// @dev Assigns metadata ID using modulo to reuse limited metadata files
        uint256 metaDataId = tokenId % MAX_REUSE;

        return string(abi.encodePacked(s_baseURI, Strings.toString(metaDataId), ".json"));
    }

    /**
     * @notice Returns total number of minted NFTs
     * @return Total supply
     */
    function totalSupply() external view returns (uint256) {
        return s_tokenCounter;
    }
}
