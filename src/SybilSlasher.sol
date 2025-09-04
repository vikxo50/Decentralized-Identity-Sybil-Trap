// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SybilSlasher
/// @author Your Name
/// @notice This is the response contract. It receives a list of Sybil addresses
/// from the Drosera network and calls the main Airdrop contract to flag them.
contract SybilSlasher {
    // The Airdrop contract is the target of our response action.
    // This address is a hardcoded placeholder. In a real deployment, this would be
    // the address of the deployed Airdrop contract.
    address public constant AIRDROP_CONTRACT = 0x5615dEB798BB3E4dFa0139dFa1b3D433Cc23b72f;

    /// @notice This function is called by the Drosera network when the SybilTrap triggers.
    /// It forwards the list of Sybil addresses to the Airdrop contract to be flagged.
    /// @param sybilAddresses The list of addresses identified as a Sybil cluster.
    function slash(address[] calldata sybilAddresses) external {
        // This is an external interface call to the Airdrop contract.
        // We are intentionally not using an interface here to keep the example simple,
        // but in a production environment, using an interface is recommended.
        (bool success,) = AIRDROP_CONTRACT.call(
            abi.encodeWithSignature("flagSybilCluster(address[])", sybilAddresses)
        );
        require(success, "Failed to flag sybil cluster");
    }
}
