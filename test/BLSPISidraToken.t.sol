// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Test } from "forge-std/Test.sol";
import { BLSPISidraToken } from "../src/BLSPISidraToken.sol";

contract BLSPISidraTokenTest is Test {
    BLSPISidraToken internal token;
    address internal deployer = address(this);
    address internal recipient = address(0xBEEF);

    uint256 internal constant EXPECTED_SUPPLY = 20_000_000 * 10 ** 7;

    function setUp() public {
        token = new BLSPISidraToken();
    }

    function test_Metadata() public view {
        assertEq(token.name(), "BLSPI Token");
        assertEq(token.symbol(), "BLSPI");
        assertEq(token.decimals(), 7);
    }

    function test_FullSupplyMintedToDeployer() public view {
        assertEq(token.totalSupply(), EXPECTED_SUPPLY);
        assertEq(token.balanceOf(deployer), EXPECTED_SUPPLY);
    }

    function test_TransfersWork() public {
        uint256 amount = 125 * 10 ** 7;

        token.transfer(recipient, amount);

        assertEq(token.balanceOf(recipient), amount);
        assertEq(token.balanceOf(deployer), EXPECTED_SUPPLY - amount);
        assertEq(token.totalSupply(), EXPECTED_SUPPLY);
    }
}
