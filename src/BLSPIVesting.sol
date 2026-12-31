// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { IERC20Metadata } from "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";
import { SafeERC20 } from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import { ReentrancyGuard } from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title BLSPI Sidra Mainnet Vesting Lock (Replacement Token)
/// @notice Locks exactly 15,000,000 replacement BLSPI for a three-year cliff,
///         then releases 1/36 every 30 days for 36 release periods.
/// @dev The cliff clock starts only after the exact allocation is funded.
///      No owner withdrawal, revocation, beneficiary change, or rescue function exists.
contract BLSPIVesting is ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant SIDRA_CHAIN_ID = 97_453;
    uint8 public constant TOKEN_DECIMALS = 7;
    uint256 public constant TOKEN_UNIT = 10 ** TOKEN_DECIMALS;
    uint256 public constant LOCK_AMOUNT = 15_000_000 * TOKEN_UNIT;
    uint256 public constant CLIFF_DURATION = 3 * 365 days;
    uint256 public constant RELEASE_INTERVAL = 30 days;
    uint256 public constant RELEASE_COUNT = 36;

    IERC20 public immutable token;
    address public immutable beneficiary;
    address public immutable funder;

    uint256 public startTimestamp;
    uint256 public released;
    bool public funded;

    error WrongNetwork(uint256 actualChainId);
    error InvalidAddress();
    error InvalidToken();
    error OnlyFunder();
    error OnlyBeneficiary();
    error AlreadyFunded();
    error NotFunded();
    error InvalidInstallment();
    error NothingToRelease();
    error IncorrectFundingAmount(uint256 expected, uint256 received);

    event Funded(address indexed funder, uint256 amount, uint256 startTimestamp);
    event TokensReleased(address indexed beneficiary, uint256 amount, uint256 totalReleased);

    constructor(address tokenAddress, address beneficiaryAddress) {
        if (block.chainid != SIDRA_CHAIN_ID) revert WrongNetwork(block.chainid);
        if (tokenAddress == address(0) || beneficiaryAddress == address(0)) {
            revert InvalidAddress();
        }

        try IERC20Metadata(tokenAddress).decimals() returns (uint8 tokenDecimals) {
            if (tokenDecimals != TOKEN_DECIMALS) revert InvalidToken();
        } catch {
            revert InvalidToken();
        }
        try IERC20Metadata(tokenAddress).symbol() returns (string memory tokenSymbol) {
            if (keccak256(bytes(tokenSymbol)) != keccak256(bytes("BLSPI"))) revert InvalidToken();
        } catch {
            revert InvalidToken();
        }

        token = IERC20(tokenAddress);
        beneficiary = beneficiaryAddress;
        funder = msg.sender;
    }

    /// @notice Deposit the complete fixed reserve; the three-year cliff starts on success.
    /// @dev Only the deploying wallet can fund, and funding can happen once.
    function fund() external nonReentrant {
        if (msg.sender != funder) revert OnlyFunder();
        if (funded) revert AlreadyFunded();

        uint256 balanceBefore = token.balanceOf(address(this));
        token.safeTransferFrom(msg.sender, address(this), LOCK_AMOUNT);
        uint256 received = token.balanceOf(address(this)) - balanceBefore;
        if (received != LOCK_AMOUNT) revert IncorrectFundingAmount(LOCK_AMOUNT, received);

        funded = true;
        startTimestamp = block.timestamp;
        emit Funded(msg.sender, LOCK_AMOUNT, startTimestamp);
    }

    /// @notice Timestamp for installment 1..36; every period is exactly 30 days.
    function monthlyUnlockTimestamp(uint256 installment) public view returns (uint256) {
        if (installment == 0 || installment > RELEASE_COUNT) revert InvalidInstallment();
        if (!funded) revert NotFunded();
        return startTimestamp + CLIFF_DURATION + (RELEASE_INTERVAL * installment);
    }

    function vestedAmount() public view returns (uint256) {
        if (!funded) return 0;
        uint256 firstUnlock = startTimestamp + CLIFF_DURATION + RELEASE_INTERVAL;
        if (block.timestamp < firstUnlock) return 0;

        uint256 completedInstallments = (block.timestamp - startTimestamp - CLIFF_DURATION)
            / RELEASE_INTERVAL;
        if (completedInstallments > RELEASE_COUNT) completedInstallments = RELEASE_COUNT;
        // Cumulative rounding ensures the 36th installment releases every remaining base unit.
        return (LOCK_AMOUNT * completedInstallments) / RELEASE_COUNT;
    }

    function releasable() public view returns (uint256) {
        return vestedAmount() - released;
    }

    /// @notice Only the immutable beneficiary can claim vested tokens.
    function release() external nonReentrant returns (uint256 amount) {
        if (msg.sender != beneficiary) revert OnlyBeneficiary();
        amount = releasable();
        if (amount == 0) revert NothingToRelease();

        released += amount;
        token.safeTransfer(beneficiary, amount);
        emit TokensReleased(beneficiary, amount, released);
    }
}
