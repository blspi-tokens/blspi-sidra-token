# BLSPI Token — Sidra Chain

This repository is for the Sidra Chain BLSPI token only. It is separate from all Pi Network BLSPI contracts, vaults, and treasury systems.

## Confirmed token specification

- Name: BLSPI Token
- Symbol: BLSPI
- Standard: ERC-20
- Decimals: 7
- Fixed total supply: 2,500,000,000 BLSPI
- Initial mint: the complete supply is minted once to the deploying wallet.
- Further minting: no mint function is included.
- Transfer fees, bridge, and allocation vault: none.

The raw ERC-20 supply is `25,000,000,000,000,000` base units.

## Allocation plan (off-chain policy)

- Liquidity allocation: 1,000,000,000 BLSPI (40%).
- Community, team, and platform reserves: 1,500,000,000 BLSPI (60%).

These are intended allocation categories, not separate on-chain balances or enforced locks. The deployer initially receives the full supply and is responsible for managing distribution. The initial public circulating-release percentage has not been reconfirmed since the total supply was updated to 2.5 billion; do not assume a release amount from this repository.

## Intended production network

The user's explicitly selected deployment target is Sidra Chain Mainnet only. Do not deploy to a testnet or substitute another EVM network.

Previously supplied network details (must be independently rechecked immediately before signing):

- Chain ID: 97453 (0x17cad)
- RPC: https://node.sidrachain.com/
- Explorer: https://ledger.sidrachain.com/
- Native coin: SDA

A live RPC chain-ID response is necessary but is not, by itself, proof that the endpoint is official or that the network is safe. If the endpoint, chain ID, wallet network, or explorer cannot be independently reconciled, stop before signing.

## Reproducible build settings

- Solidity compiler: 0.8.24
- Optimizer: enabled
- Optimizer runs: 200
- OpenZeppelin Contracts: v5.4.0
- forge-std: v1.16.2

The project owner previously ran the Foundry test suite (3 passed, 0 failed) and a forced build successfully in a Codespace. These results have not yet been reproduced in a fresh CI run. Preserve the pinned dependencies and settings; do not change them between build and deployment.

## Security and deployment rules

1. Review the exact source, dependency versions, compiler settings, and deployment bytecode before signing.
2. Never put a wallet seed phrase, private key, or password in this repository, source code, GitHub Actions secrets, screenshots, or chat.
3. No deployment transaction may be broadcast without the owner's explicit approval of the exact transaction in MetaMask.
4. Mainnet deployment only, as explicitly requested by the owner. Do not use a testnet.
5. The deployment transaction must be a contract-creation transaction (empty `to`), on chain ID 97453, from the intended owner wallet, with zero native value and constructor data matching the reviewed build.
6. After deployment, verify the contract address and read back `name`, `symbol`, `decimals`, `totalSupply`, and the deployer's `balanceOf`.
7. The fixed supply is minted to the deployer at construction. ERC-20 does not enforce the off-chain liquidity/reserve allocation or a circulating-supply release schedule.
8. No independent third-party security audit has been completed or claimed by this repository.

## Project status

- Source and tests committed.
- Owner-reported local test result: 3 passed, 0 failed.
- Owner-reported Foundry build: successful.
- Independent CI reproduction: not yet completed.
- Independent security audit: not completed.
- Deployment/mint transaction: not performed.
- Exchange listing/liquidity: not performed.
