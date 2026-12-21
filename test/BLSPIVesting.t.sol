// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import { Test } from "forge-std/Test.sol";
import { ERC20 } from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import { BLSPIVesting } from "../src/BLSPIVesting.sol";

contract MockBLSPI is ERC20 {
    constructor() ERC20("BLSPI Token", "BLSPI") {
        _mint(msg.sender, 2_500_000_000 * 10 ** 7);
    }

    function decimals() public pure override returns (uint8) {
        return 7;
    }
}

contract WrongSymbolToken is ERC20 {
    constructor() ERC20("Other Token", "OTHER") { }

    function decimals() public pure override returns (uint8) {
        return 7;
    }
}

contract BLSPIVestingTest is Test {
    uint256 internal constant UNIT = 10 ** 7;
    uint256 internal constant LOCK = 1_500_000_000 * UNIT;
    uint256 internal constant YEAR = 365 days;

    MockBLSPI internal token;
    BLSPIVesting internal vesting;
    address internal beneficiary = address(0xBEEF);
    address internal other = address(0xCAFE);

    function setUp() public {
        vm.chainId(97_453);
        token = new MockBLSPI();
        vesting = new BLSPIVesting(address(token), beneficiary);
        token.approve(address(vesting), LOCK);
        vesting.fund();
    }

    function test_FundingStartsThreeYearCliff() public view {
        assertTrue(vesting.funded());
        assertEq(vesting.startTimestamp(), block.timestamp);
        assertEq(token.balanceOf(address(vesting)), LOCK);
        assertEq(vesting.vestedAmount(), 0);
    }

    function test_PreFundingDonationDoesNotBlockFunding() public {
        MockBLSPI freshToken = new MockBLSPI();
        BLSPIVesting fresh = new BLSPIVesting(address(freshToken), beneficiary);
        freshToken.transfer(address(fresh), 1);
        freshToken.approve(address(fresh), LOCK);
        fresh.fund();
        assertTrue(fresh.funded());
        assertEq(freshToken.balanceOf(address(fresh)), LOCK + 1);
        assertEq(fresh.startTimestamp(), block.timestamp);
    }

    function test_NoReleaseBeforeThreeYearCliff() public {
        vm.warp(vesting.startTimestamp() + 3 * YEAR - 1);
        assertEq(vesting.vestedAmount(), 0);
        vm.expectRevert(BLSPIVesting.NothingToRelease.selector);
        vesting.release();
    }

    function test_FirstMonthlyInstallmentAfterCliff() public {
        uint256 firstUnlock = vesting.monthlyUnlockTimestamp(1);
        vm.warp(firstUnlock - 1);
        assertEq(vesting.vestedAmount(), 0);
        vm.warp(firstUnlock);
        uint256 expected = LOCK / 36;
        assertEq(vesting.vestedAmount(), expected);
        assertEq(vesting.release(), expected);
        assertEq(token.balanceOf(beneficiary), expected);
    }

    function test_InstallmentsAccumulateAndFinalRemainderVests() public {
        vm.warp(vesting.monthlyUnlockTimestamp(12));
        assertEq(vesting.vestedAmount(), (LOCK * 12) / 36);
        vm.warp(vesting.monthlyUnlockTimestamp(35));
        assertEq(vesting.vestedAmount(), (LOCK * 35) / 36);
        vm.warp(vesting.monthlyUnlockTimestamp(36));
        assertEq(vesting.vestedAmount(), LOCK);
        vesting.release();
        assertEq(token.balanceOf(beneficiary), LOCK);
        assertEq(vesting.released(), LOCK);
        assertEq(token.balanceOf(address(vesting)), 0);
    }

    function test_AnyoneCanTriggerButOnlyBeneficiaryReceives() public {
        vm.warp(vesting.monthlyUnlockTimestamp(1));
        vm.prank(other);
        vesting.release();
        assertEq(token.balanceOf(beneficiary), LOCK / 36);
        assertEq(token.balanceOf(other), 0);
    }

    function test_OnlyFunderCanFund() public {
        MockBLSPI freshToken = new MockBLSPI();
        BLSPIVesting fresh = new BLSPIVesting(address(freshToken), beneficiary);
        vm.prank(other);
        vm.expectRevert(BLSPIVesting.OnlyFunder.selector);
        fresh.fund();
    }

    function test_CannotFundTwice() public {
        vm.expectRevert(BLSPIVesting.AlreadyFunded.selector);
        vesting.fund();
    }

    function test_RejectsWrongNetwork() public {
        vm.chainId(1);
        vm.expectRevert(abi.encodeWithSelector(BLSPIVesting.WrongNetwork.selector, 1));
        new BLSPIVesting(address(token), beneficiary);
    }

    function test_RejectsWrongTokenSymbol() public {
        WrongSymbolToken wrong = new WrongSymbolToken();
        vm.expectRevert(BLSPIVesting.InvalidToken.selector);
        new BLSPIVesting(address(wrong), beneficiary);
    }

    function test_RejectsZeroBeneficiary() public {
        vm.expectRevert(BLSPIVesting.InvalidAddress.selector);
        new BLSPIVesting(address(token), address(0));
    }
}
