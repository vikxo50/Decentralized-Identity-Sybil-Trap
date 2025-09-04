// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import {Airdrop} from "../src/Airdrop.sol";
import {SybilSlasher} from "../src/SybilSlasher.sol";
import {MockDIDToken} from "../src/mocks/MockDIDToken.sol";
import {Deployer} from "./helpers/Deployer.sol";

contract SybilTrapTest is Test {
    Airdrop public airdrop;
    SybilSlasher public slasher;
    MockDIDToken public didToken;
    Deployer public deployer;

    address public didTokenAddress;

    address public funder = address(1);
    address[] public sybilAddresses;

    function setUp() public {
        deployer = new Deployer();

        bytes memory bytecode = type(MockDIDToken).creationCode;
        bytes32 salt = bytes32(0);

        // Pre-compute the address
        didTokenAddress = getCreate2Address(address(deployer), salt, bytecode);

        // Deploy the contract using CREATE2
        deployer.deploy(bytecode, salt);
        didToken = MockDIDToken(didTokenAddress);

        // Deploy the main contract (Airdrop) which has the token address hardcoded
        airdrop = new Airdrop();

        // Deploy the response contract (SybilSlasher)
        slasher = new SybilSlasher();

        // Create and fund sybil addresses
        for (uint i = 0; i < 5; i++) {
            address sybil = address(uint160(i + 2));
            sybilAddresses.push(sybil);
            vm.deal(sybil, 1 ether);
        }
    }

    function test_SybilAttackAndResponse() public {
        // 1. Mint DID tokens to the sybil addresses
        for (uint i = 0; i < sybilAddresses.length; i++) {
            didToken.mint(sybilAddresses[i], 1);
        }

        // 2. Sybil addresses successfully claim the airdrop
        for (uint i = 0; i < sybilAddresses.length; i++) {
            vm.prank(sybilAddresses[i]);
            airdrop.claimAirdrop();
            assertTrue(airdrop.hasClaimed(sybilAddresses[i]));
        }

        // 3. Simulate the Drosera response
        vm.prank(airdrop.SYBIL_SLASHER());
        airdrop.flagSybilCluster(sybilAddresses);

        // 4. Verify the sybil addresses are flagged
        for (uint i = 0; i < sybilAddresses.length; i++) {
            assertTrue(airdrop.isFlaggedAsSybil(sybilAddresses[i]));
        }

        // 5. Verify that a new, funded sybil address from the cluster cannot claim
        address newSybil = address(100);
        vm.deal(newSybil, 1 ether);
        didToken.mint(newSybil, 1);
        
        // Flag the new address as part of the cluster
        address[] memory newCluster = new address[](1);
        newCluster[0] = newSybil;
        vm.prank(airdrop.SYBIL_SLASHER());
        airdrop.flagSybilCluster(newCluster);

        // Attempt to claim from the new, flagged address
        vm.prank(newSybil);
        vm.expectRevert("Address flagged as sybil");
        airdrop.claimAirdrop();
    }

    function getCreate2Address(
        address deployerAddress,
        bytes32 salt,
        bytes memory bytecode
    ) public pure returns (address) {
        return address(uint160(uint256(keccak256(abi.encodePacked(
            bytes1(0xff),
            deployerAddress,
            salt,
            keccak256(bytecode)
        )))));
    }
}
