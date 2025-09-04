// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MockDIDToken} from "./mocks/MockDIDToken.sol";

/// @title Airdrop
/// @author Your Name
/// @notice This is the main contract being protected. It allows users who hold a
/// specific DID (Decentralized Identity) token to claim an airdrop. It is
/// vulnerable to a Sybil attack where one person uses many addresses to claim
/// multiple times.
contract Airdrop {
    // The DID token is the credential required to claim the airdrop.
    // This address is a hardcoded placeholder. In a real deployment, this would be
    // the address of the actual DID token contract.
    MockDIDToken public constant DID_TOKEN = MockDIDToken(0x75a2A56B1D785bD2296cDf95352fF5807C807279);

    // The SybilSlasher contract is the only one authorized to flag Sybil clusters.
    // This address is a hardcoded placeholder.
    address public constant SYBIL_SLASHER = 0x087aC22B44151571B280944A5594bA1b88023999;

    mapping(address => bool) public hasClaimed;
    mapping(address => bool) public isFlaggedAsSybil;

    event Claimed(address indexed claimant);
    event SybilClusterFlagged(address[] addresses);

    modifier onlySlasher() {
        require(msg.sender == SYBIL_SLASHER, "Only the slasher can call this");
        _;
    }

    /// @notice Allows a user to claim their airdrop.
    /// The user must hold at least one DID token, must not have claimed before,
    /// and must not be flagged as a Sybil attacker.
    function claimAirdrop() external {
        require(DID_TOKEN.balanceOf(msg.sender) > 0, "No DID token held");
        require(!hasClaimed[msg.sender], "Airdrop already claimed");
        require(!isFlaggedAsSybil[msg.sender], "Address flagged as sybil");

        hasClaimed[msg.sender] = true;
        emit Claimed(msg.sender);
    }

    /// @notice This function is called by the SybilSlasher contract.
    /// It flags a list of addresses, preventing them from claiming the airdrop.
    /// @param sybilAddresses The list of addresses to flag.
    function flagSybilCluster(address[] calldata sybilAddresses) external onlySlasher {
        for (uint i = 0; i < sybilAddresses.length; i++) {
            isFlaggedAsSybil[sybilAddresses[i]] = true;
        }
        emit SybilClusterFlagged(sybilAddresses);
    }
}
