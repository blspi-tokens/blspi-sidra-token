# BLSPI Token — Sidra Chain (Replacement Deployment)

This repository is for the Sidra Chain BLSPI token only. It is separate from all Pi Network BLSPI contracts, vaults, and treasury systems.

## Confirmed replacement-token specification

- Name: BLSPI Token
- Symbol: BLSPI
- Standard: ERC-20
- Decimals: 7
- Fixed total supply and hard maximum supply: 20,000,000 BLSPI
- Initial mint: the complete 20,000,000 supply is minted once to the deploying wallet.
- Further minting: no mint function is included.
- Transfer fees, bridge, and allocation vault: none.

The raw ERC-20 supply is `200,000,000,000,000` base units. The constructor mints this exact amount once; there is no owner mint function or later supply increase.

## Important replacement notice

The previously deployed Sidra BLSPI contract with a 2,500,000,000-token supply is retired for this migration and must not be used for new distributions. It remains on-chain; this repository cannot delete or alter it.

The previous 1,500,000,000-token vesting position belongs to the retired token contract. It does not transfer to this replacement token and must not be represented as replacement-token supply. Keep the old vesting arrangement untouched unless a separately reviewed, safe recovery plan is established.

The old-holder migration snapshot and agreed conversion ratio are handled separately from deployment. Do not send distributions until the final recipient file, rounding, wallet ownership, and total allocation have been reviewed.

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
- EVM version: paris
- OpenZeppelin Contracts: v5.4.0
- forge-std: v1.16.2

Preserve the pinned dependencies and settings; do not change them between build and deployment. Run the full test suite and verify the constructor supply in a clean build before deployment.

## Security and deployment rules

1. Review the exact source, dependency versions, compiler settings, and deployment bytecode before signing.
2. Never put a wallet seed phrase, private key, or password in this repository, source code, GitHub Actions secrets, screenshots, or chat.
3. No deployment transaction may be broadcast without the owner's explicit approval of the exact transaction in MetaMask.
4. Mainnet deployment only, as explicitly requested by the owner. Do not use a testnet.
5. The deployment transaction must be a contract-creation transaction (empty `to`), on chain ID 97453, from the intended owner wallet, with zero native value and constructor data matching the reviewed build.
6. After deployment, verify the contract address and read back `name`, `symbol`, `decimals`, `totalSupply`, and the deployer's `balanceOf`. The expected total supply and deployer balance immediately after construction are both 20,000,000 BLSPI.
7. No third-party security audit has been completed or claimed.

## Project status

- Replacement source updated on a dedicated feature branch.
- Mainnet deployment: not performed.
- Contract verification: not performed for the replacement.
- Old 2.5-billion-cap contract: retired by project policy, but still exists on-chain.
