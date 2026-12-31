# BLSPI Sidra replacement-token vesting lock

This is a separate, non-revocable vesting contract for the replacement BLSPI token on Sidra Chain Mainnet. It does not mint, burn, or modify the token contract.

## Fixed policy

- Token: replacement BLSPI at `0x4C45F3d1D7e35B173A3D2E495D338e37401D4902`
- Chain ID: `97453`
- Decimals: 7 (must be confirmed on-chain by the constructor)
- Replacement token maximum supply: 20,000,000 BLSPI
- Vesting allocation: 15,000,000 BLSPI
- Beneficiary: `0x5cEF5c1C4e780A73a38A8c0831bB097A1B4E8948`
- Funder: the wallet that deploys the vesting contract (expected to be the same beneficiary wallet)
- Cliff: 3 x 365 days from successful full funding
- Releases: 36 installments, one every exactly 30 days after the cliff
- First installment: 30 days after the cliff ends
- Last installment: 36 x 30 days after the cliff ends
- Only the immutable beneficiary can call release; no third party can redirect or trigger a claim.

The schedule uses fixed 30-day periods, not calendar months. The cliff is 1,095 days. The final installment releases all remaining base units after integer rounding.

## Safety properties

- Constructor rejects chain IDs other than Sidra Mainnet (97453).
- Constructor checks BLSPI symbol and 7 decimals.
- Locked amount is fixed at 15,000,000 BLSPI.
- Funding starts the clock only after the exact allocation is received.
- Only the deploying funder can fund, once.
- No owner withdrawal, revocation, beneficiary replacement, pause, or rescue function exists.
- OpenZeppelin SafeERC20 and ReentrancyGuard are used.
- The contract cannot change the BLSPI total supply.

## Deployment procedure (not executed)

1. Run the full Foundry test suite and compile the production artifact using the pinned settings.
2. Verify the replacement token address, symbol, decimals, and 20,000,000 total supply on Sidra Mainnet.
3. Deploy the vesting contract on chain ID 97453 with the replacement token and beneficiary constructor arguments.
4. Verify the deployed vesting source and constructor values on the Sidra explorer.
5. From the immutable funder wallet, approve exactly 15,000,000 BLSPI to the vesting contract.
6. Call `fund()` once. The three-year cliff starts only when the funding transaction confirms.
7. Verify the vesting balance, start timestamp, beneficiary, funder, and 36 unlock timestamps.

No deployment, approval, token transfer, or funding transaction is performed by this repository. Each Mainnet transaction requires the owner's explicit wallet approval. Never enter a wallet recovery phrase or private key into the website, repository, GitHub, Vercel, or chat.
