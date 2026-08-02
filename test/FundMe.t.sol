// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {MockV3Aggregator} from "./MockV3Aggregator.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    MockV3Aggregator mockFeed;

    int256 constant MOCK_PRICE = 2000e8;
    uint8 constant MOCK_DECIMALS = 8;
    address USER = makeAddr("user");

    receive() external payable {}

    function setUp() public {
        mockFeed = new MockV3Aggregator(MOCK_DECIMALS, MOCK_PRICE);
        fundMe = new FundMe(address(mockFeed));
        vm.deal(USER, 10 ether);
    }

    function test_OwnerIsDeployer() public view {
        assertEq(fundMe.owner(), address(this));
    }

    function test_MinimumUsd() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function test_FundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        vm.prank(USER);
        fundMe.fund{value: 0.001 ether}();
    }

    function test_FundSucceeds() public {
        vm.prank(USER);
        fundMe.fund{value: 0.1 ether}();
        assertEq(fundMe.addressToAmountFunded(USER), 0.1 ether);
    }

    function test_FunderAddedToArray() public {
        vm.prank(USER);
        fundMe.fund{value: 0.1 ether}();
        assertEq(fundMe.funders(0), USER);
    }

    function test_OnlyOwnerCanWithdraw() public {
        vm.prank(USER);
        fundMe.fund{value: 1 ether}();

        vm.expectRevert();
        vm.prank(USER);
        fundMe.withdraw();
    }

    function test_WithdrawDrainsContract() public {
        vm.prank(USER);
        fundMe.fund{value: 1 ether}();

        uint256 ownerBefore = address(this).balance;
        fundMe.withdraw();
        uint256 ownerAfter = address(this).balance;

        assertEq(address(fundMe).balance, 0);
        assertGt(ownerAfter, ownerBefore);
    }

    // ───────── اختبارات الأمان الجديدة ─────────

    function test_GetPriceWorksWithFreshData() public view {
        uint256 price = fundMe.getPrice();
        // 2000e8 * 1e10 = 2000e18
        assertEq(price, 2000e18);
    }

    function test_RevertsOnInvalidPrice() public {
        mockFeed.updateAnswer(0);
        vm.expectRevert(bytes("Invalid price"));
        fundMe.getPrice();
    }

    function test_RevertsOnNegativePrice() public {
        mockFeed.updateAnswer(-1);
        vm.expectRevert(bytes("Invalid price"));
        fundMe.getPrice();
    }

    function test_RevertsOnStalePrice() public {
        // Foundry يبدأ بوقت صغير — نحرّك الوقت أولاً
        vm.warp(100 days);

        // آخر تحديث قبل ساعتين (أقدم من TIMEOUT = 1 hour)
        mockFeed.updateRoundData(1, MOCK_PRICE, block.timestamp - 2 hours, 1);

        vm.expectRevert(bytes("Stale price"));
        fundMe.getPrice();
    }

    function test_FundFailsWhenPriceIsStale() public {
        vm.warp(100 days);
        mockFeed.updateRoundData(1, MOCK_PRICE, block.timestamp - 2 hours, 1);

        vm.expectRevert(bytes("Stale price"));
        vm.prank(USER);
        fundMe.fund{value: 1 ether}();
    }

    function test_RevertsOnStaleRound() public {
        // answeredInRound < roundId → جولة غير متسقة
        mockFeed.updateRoundData(5, MOCK_PRICE, block.timestamp, 4);

        vm.expectRevert(bytes("Stale round"));
        fundMe.getPrice();
    }
}
