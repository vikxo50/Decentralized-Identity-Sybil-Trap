// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Deployer {
    function deploy(bytes memory code, bytes32 salt) public returns (address) {
        address addr;
        assembly {
            addr := create2(0, add(code, 0x20), mload(code), salt)
        }
        require(addr != address(0), "CREATE2 failed");
        return addr;
    }
}
