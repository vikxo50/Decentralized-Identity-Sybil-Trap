// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface ITrap {
    /// @notice Collects data from the chain.
    /// @return The collected data as bytes.
    function collect() external view returns (bytes memory);

    /// @notice Determines whether a response should be triggered based on collected data.
    /// @param data An array of data collected from one or more blocks.
    /// @return A boolean indicating whether to respond, and the data to be passed to the response function.
    function shouldRespond(bytes[] calldata data) external pure returns (bool, bytes memory);
}
