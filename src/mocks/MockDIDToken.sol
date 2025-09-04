// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// A simple ERC20-like token for the PoC.
// In a real scenario, this would be a more complex DID token.
contract MockDIDToken {
    mapping(address => uint256) public balanceOf;
    string public name = "Mock DID Token";
    string public symbol = "MDID";
    uint8 public decimals = 18;

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
    }
}
