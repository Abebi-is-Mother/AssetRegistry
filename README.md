# AssetRegistry

AssetRegistry is an NFT-based system for tracking the ownership and identity of heavy construction machinery. By representing each asset (e.g., an excavator, a crane) as a unique Non-Fungible Token (NFT) on the Stacks blockchain, we create a transparent and verifiable digital twin.

## Features

-   **Unique Digital Identity**: Each piece of equipment is minted as a unique NFT.
-   **Verifiable Ownership**: The blockchain provides an indisputable record of who owns which asset.
-   **SIP-009 Compliant**: Follows the standard Stacks NFT trait for interoperability.
-   **Metadata**: Each NFT links to metadata containing details like serial number, model, and maintenance history.

## How to Use

The `asset-registry.clar` contract implements the SIP-009 NFT standard.

-   `mint`: Creates a new NFT representing a piece of equipment (owner only).
-   `transfer`: Transfers ownership of an asset to another principal.
-   `get-owner`: Checks the current owner of an asset.
-   `get-token-uri`: Retrieves the metadata link for an asset.