// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "../interfaces/ITrap.sol";

/// @title SybilTrap
/// @author Your Name
/// @notice This ITrap implementation is designed to work with an off-chain probe.
/// The probe performs the actual Sybil detection (e.g., by analyzing funding sources)
/// and passes a list of identified Sybil addresses to this contract's shouldRespond method.
contract SybilTrap is ITrap {
    // This address is a placeholder for an operator that is authorized to interact with the trap.
    // In a real-world scenario, this would be the address of a trusted Drosera node.
    address public constant DROS_OPERATOR = 0x7E5F4552091A69125d5DfCb7b8C2659029395Bdf;

    modifier onlyOperator() {
        require(msg.sender == DROS_OPERATOR, "Not an authorized operator");
        _;
    }

    /// @notice The collect function is a required part of the ITrap interface.
    /// In this specific implementation, all analysis is done off-chain by the probe,
    /// so this function simply returns a placeholder value.
    function collect() external view override onlyOperator returns (bytes memory) {
        // Off-chain probe provides all necessary data, so no on-chain collection is needed.
        return abi.encode(uint256(1));
    }

    /// @notice This function determines if a response should be triggered.
    /// @param data An array of bytes arrays. The off-chain probe is expected to encode the
    /// list of identified Sybil addresses and pass it as the first element of this array.
    /// @return A boolean indicating whether to respond, and the data to pass to the response contract.
    function shouldRespond(bytes[] calldata data) external pure override returns (bool, bytes memory) {
        // The probe is expected to send data. If it's empty, something is wrong.
        if (data.length == 0 || data[0].length == 0) {
            return (false, "");
        }

        // The probe sends the list of sybil addresses as the payload.
        // We decode it to ensure it's a valid address array.
        address[] memory sybilAddresses = abi.decode(data[0], (address[]));

        // If the probe identified at least one sybil address, we should respond.
        if (sybilAddresses.length > 0) {
            // Pass the encoded address list to the response contract.
            return (true, data[0]);
        }

        return (false, "");
    }
}
