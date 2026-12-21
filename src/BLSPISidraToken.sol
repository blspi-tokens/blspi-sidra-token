// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { ERC20 } from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title BLSPI Token on Sidra Chain
/// @notice Fixed-supply ERC-20. Exactly 20 million tokens are minted once to the deployer.
contract BLSPISidraToken is ERC20 {
    uint8 public constant TOKEN_DECIMALS = 7;
    uint256 public constant INITIAL_SUPPLY = 20_000_000 * 10 ** TOKEN_DECIMALS;

    constructor() ERC20("BLSPI Token", "BLSPI") {
        _mint(msg.sender, INITIAL_SUPPLY);
    }

    function decimals() public pure override returns (uint8) {
        return TOKEN_DECIMALS;
    }
}
