# BLSPI Sidra vesting lock

A separate vesting contract for the existing BLSPI ERC-20 on Sidra Chain Mainnet. It does not modify, mint, burn, or replace the token contract.

## Fixed policy

- Existing BLSPI token: `0x24627ff455371BC05EF5ce5cC3d02cB168A90d7B`
- Chain ID: `97453`
- Decimals: 7
- Total supply remains 2,500,000,000 BLSPI
- Initially available allocation: 1,000,000,000 BLSPI (not automatically circulating)
- Locked allocation: 1,500,000,000 BLSPI
- Initial cliff: 3 x 365 days from successful full funding
- Vesting: 36 installments evenly spaced over the next 3 x 365 days
- Each installment releases cumulative `LOCK_AMOUNT * installment / 36`; the 36th releases all remaining rounding units.
- Anyone may trigger a release, but tokens can only go to the immutable beneficiary.

The 36 release dates are evenly spaced over 1,095 days (approximately monthly, not calendar-month arithmetic). Exact dates are available through `monthlyUnlockTimestamp(1..36)`.

## Safety properties

- Constructor rejects chain IDs other than Sidra Mainnet (97453).
- Constructor checks token symbol BLSPI and decimals 7.
- Locked amount is fixed at 1.5 billion BLSPI.
- Funding starts the clock only after the exact allocation is received.
- Only the deployer/funder can make the one-time deposit.
- No owner withdrawal, revocation, beneficiary replacement, pause, or rescue function exists.
- OpenZeppelin SafeERC20 and ReentrancyGuard are used.
- The vesting contract cannot change the token's total supply.

## Deployment procedure (not executed)

1. Review source and passing test results.
2. Deploy on Sidra Mainnet with the verified BLSPI token address and intended beneficiary address.
3. Verify the vesting source on Sidra explorer.
4. From the funder wallet, approve exactly 1,500,000,000 BLSPI to the vesting contract.
5. Call `fund()` once. The three-year cliff begins only when funding succeeds.
6. Verify balance, start timestamp, beneficiary, and all 36 unlock timestamps.

No deployment, approval, token transfer, or funding transaction is performed by this repository. Every Mainnet transaction requires the owner's separate wallet approval.

## Build

Run `forge test -vv` and `forge build --force` with the repository's pinned Solidity 0.8.24, optimizer 200, Paris EVM, and pinned submodules.
