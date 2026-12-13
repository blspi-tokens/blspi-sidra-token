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

## Network details — verify before deployment

The intended network is Sidra Chain (EVM), not Pi Network. Previously supplied network details were:

- Chain ID: 97453
- RPC: https://node.sidrachain.com/
- Explorer: https://ledger.sidrachain.com/
- Native coin: SDA

These details must be checked against current official Sidra documentation and a live RPC before any deployment. Do not deploy if the chain ID, RPC, or explorer does not match.

## Build and test

Install Foundry. Then install OpenZeppelin Contracts v5.4.0 and a reviewed, explicitly pinned forge-std release or commit. Do not use an unpinned moving dependency for a reproducible build.

Example OpenZeppelin installation:

```bash
forge install OpenZeppelin/openzeppelin-contracts@v5.4.0 --no-commit
```

After choosing and reviewing a specific forge-std release or commit, install that exact ref, then run:

```bash
forge test -vv
forge build
```

Compiler: Solidity 0.8.24. Optimizer: enabled, 200 runs.

For reproducible verification, record the exact dependency commit SHAs, compiler version, optimizer settings, and EVM target used for deployment. Do not change compiler or dependency versions between testing, deployment, and source verification.

## Security and deployment rules

1. Review the contract and tests before any deployment.
2. Never put a wallet seed phrase, private key, or password in this repository, source code, GitHub Actions secrets, screenshots, or chat.
3. Do not deploy or approve a wallet transaction until the owner explicitly authorizes that specific deployment.
4. First deploy only to an appropriate Sidra test environment, if one is officially supported, and test the token and explorer verification.
5. Confirm the production network details independently before considering mainnet deployment.
6. The fixed supply is minted to the deployer at construction. ERC-20 does not enforce the off-chain liquidity/reserve allocation or a circulating-supply release schedule.

## Project status

Starter source and unit tests only. No compilation, test run, audit, deployment, mint transaction, or exchange listing has been performed by this repository setup.
