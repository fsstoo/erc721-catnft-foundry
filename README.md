# CatNft (ERC721 - Foundry)

A learning-focused ERC721 NFT contract built using OpenZeppelin and tested with Foundry. This project focuses on core NFT mechanics, constraints, and advanced testing techniques like fuzzing and invariants.

---

## Features

* Max supply limit
* Per-wallet mint limit
* Metadata reuse (modulo-based `tokenURI`)
* Safe minting using `_safeMint`
* Base URI support (IPFS)

---

## Metadata & IPFS

* NFT metadata is stored on **IPFS**
* Images and metadata are uploaded separately
* Contract uses `ipfs://` URI format for decentralization

Example:

```
ipfs://<METADATA_CID>/0.json
```

Each metadata file contains:

```json
{
  "name": "Cat NFT",
  "description": "A cute cat NFT",
  "image": "ipfs://<IMAGE_CID>/cat0.png"
}
```

---

## Testing

This project includes:

* **Unit Tests** – Core functionality validation
* **Fuzz Tests** – Randomized input testing
* **Invariant Tests** – Ensures protocol safety across all states

---

## Invariants Tested

* `totalSupply <= MAX_SUPPLY`
* Per-wallet mint limits are never exceeded
* All minted tokens have valid owners
* `tokenURI()` never reverts for minted tokens

---

## Tech Stack

* Solidity ^0.8.19
* Foundry
* OpenZeppelin Contracts

---

## Project Structure

```
src/        # Smart contracts
script/     # Deployment scripts
test/
├── unit/        # Unit tests
├── fuzz/        # Fuzz tests
└── invariant/   # Invariant tests
```

---

## Notes

* Designed as a **learning project**, not production-ready
* Focuses on correctness, testing, and understanding ERC721 internals
* Demonstrates full NFT pipeline: **on-chain logic + off-chain IPFS metadata**

---
