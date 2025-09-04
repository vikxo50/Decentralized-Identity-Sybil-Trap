# Drosera Sybil Attacker Trap PoC

Hello! I've built this proof-of-concept project to demonstrate how the Drosera Network can be used to neutralize a Sybil attack against an airdrop contract. This README will walk you through what the project is, how it works, and how you can run it yourself.

## What is this?

This project simulates a common scenario in Web3: an airdrop where users can claim tokens if they hold a specific "Decentralized Identity" (DID) credential. The vulnerability is that a single malicious actor can create hundreds of wallets, fund them, give them all a DID credential, and then claim the airdrop multiple times, unfairly draining the contract.

This trap uses Drosera's reactive security model to detect this behavior and stop it in its tracks.

## How it Works

The system is composed of four key smart contracts and an off-chain component (the Drosera Probe).

1.  **`Airdrop.sol` (The Target):** This is the main contract we are protecting. It allows anyone with a `MockDIDToken` to call `claimAirdrop()`. It also has a critical function, `flagSybilCluster()`, which can only be called by our trusted `SybilSlasher` contract.

2.  **`SybilTrap.sol` (The Detector):** This is an `ITrap` contract that integrates with the Drosera network. For this PoC, its role is to act as the on-chain verifier for the findings of an off-chain probe. The actual heavy analysis (like checking if 100 addresses were all funded by the same source) is done off-chain.

3.  **`SybilSlasher.sol` (The Response):** This is a simple, single-purpose contract. When the Drosera network confirms a threat, it calls the `slash()` function on this contract, passing in the list of Sybil addresses. The contract then immediately calls `flagSybilCluster()` on the `Airdrop` contract.

4.  **`MockDIDToken.sol` (The Credential):** A simple mock ERC20 token used to simulate the DID credential required for the airdrop.

### The Flow of an Attack and Response

1.  **The Attack:** A malicious actor creates several new addresses (e.g., `sybil_1`, `sybil_2`, `sybil_3`). They fund all of them from a single source wallet. They then mint a `MockDIDToken` to each address and proceed to call `claimAirdrop()` from each one.

2.  **Off-Chain Detection (The Drosera Probe):** The Drosera network's off-chain probes are constantly monitoring the blockchain. A probe configured for this trap would analyze the transaction graph and detect that a cluster of new claimants on the `Airdrop` contract were all funded from the same source address in a short period. This is a strong signal of a Sybil attack.

3.  **On-Chain Verification:** The probe, having identified the Sybil cluster, calls the `SybilTrap.sol` contract's `shouldRespond()` function. It passes the list of suspicious addresses as calldata. The on-chain trap contract verifies the data is valid and returns `true`, signaling to the Drosera network that a response is required.

4.  **Reactive Response:** The Drosera network immediately triggers the defined action. It calls the `slash()` function on the `SybilSlasher.sol` contract, providing the list of Sybil addresses.

5.  **Neutralization:** The `SybilSlasher` contract calls the `Airdrop.flagSybilCluster()` function. The `Airdrop` contract then updates its internal state, marking all the attacker's addresses in the `isFlaggedAsSybil` mapping. These addresses are now permanently blocked from claiming the airdrop.

## Project Structure

```
drosera-sybil-trap/
├── src/
│   ├── Airdrop.sol          # The main contract being protected
│   ├── SybilSlasher.sol     # The response contract
│   ├── mocks/
│   │   └── MockDIDToken.sol # A mock ERC20 for the DID credential
│   └── traps/
│       └── SybilTrap.sol    # The ITrap implementation for Drosera
├── test/
│   └── SybilTrap.t.sol      # Foundry test file
├── drosera.toml             # Drosera configuration file
├── foundry.toml             # Foundry configuration file
└── package.json             # Project metadata
```

## Getting Started

### Prerequisites

-   [Foundry](https://getfoundry.sh/)

### Installation & Testing

1.  **Clone the repository:**
    ```bash
    git clone <your-repo-url>
    cd drosera-sybil-trap
    ```

2.  **Install dependencies:**
    This project uses `drosera-contracts`. The test file imports it directly, assuming it's in the `lib` folder. You may need to install it if you don't have it globally.
    ```bash
    forge install drosera-network/drosera-contracts
    ```

3.  **Run the tests:**
    The test file `SybilTrap.t.sol` simulates the entire attack and response flow.
    ```bash
    forge test
    ```
    You will see the test pass, confirming that the sybil addresses are correctly flagged and blocked.

## Disclaimer

This is a proof-of-concept. The core of the Sybil detection logic (graph analysis of funding sources) is simulated as happening "off-chain" and is represented by the test file directly calling the response contract. The on-chain contracts are designed to integrate seamlessly with such an off-chain system once it's configured.