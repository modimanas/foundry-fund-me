// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {FundMe} from "../src/fundme2.sol";
import {Test, console} from "forge-std/Test.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";

//     MockV3Aggregator
// } from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";

contract fundMeTest is Test {
    FundMe fundme;
    // MockV3Aggregator mockpricefeed;

    function setUp() public {
        // basically us calling -> fundmetest -> which is calling fundme
        // mockpricefeed = new MockV3Aggregator(8, 2000e8);
        // console.log("mock price feed address is ", address(mockpricefeed));
        // fundme = new FundMe(address());

        DeployFundMe deployer = new DeployFundMe();
        fundme = deployer.run();
    }

    function testMinimumDlrisFive() public {
        assertEq(fundme.minimumAmt(), 5e18); //this test contract gives us assert equal function which checks if the value of minimum amount is 5e18 or not. If it is not then it will throw an error and if it is then it will pass the test.
    }

    function testownerismessagesender() public {
        console.log("owner is ", fundme.owner());
        console.log("message sender is ", msg.sender);
        assertEq(fundme.owner(), msg.sender);
        // assertEq(fundme.owner(), address(this));
    }

    function testpricefeedversion() public {
        console.log("price feed version is ", fundme.getVersion());
        assertEq(fundme.getVersion(), 4);
    }

    // in this fucntion we are testing weather the fund function fails without enough eth
    function testfundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        // passing 1eth to the fund
        fundme.fund{value: 0}();
    }

    // now after fund we are testing weather the fund datastructure is getting updated or not
    function testfundUpdatesDataStructure() public {
        // passing 1eth to the fund
        fundme.fund{value: 1e18}();
        // now we are checking weather the funders array is getting updated or not
        assertEq(fundme.s_fundersAcc(0), address(this));
        // now we are checking weather the mapping is getting updated or not
        assertEq(fundme.s_addressToAmountFunded(address(this)), 1e18);
    }
    function testonlyownercanwithdraw() public {
        // address realowner = fundme.owner();
        // vm.prank(realowner);
        vm.expectRevert();
        fundme.withdraw();
    }

    function testwithdrawWithASingleFunder() public {
        // Arrange
        uint256 startingownerbalance = fundme.owner().balance;
        uint256 starting_fund_balance = address(fundme).balance;

        // Act
        vm.prank(fundme.owner());
        fundme.withdraw();

        // Assert methadalogy
        uint256 endingownerbalance = fundme.owner().balance;
        uint256 ending_fundme_balance = address(fundme).balance;
        assertEq(ending_fundme_balance, 0);
        assertEq(
            endingownerbalance,
            startingownerbalance + starting_fund_balance
        );
    }

    // checking that withdraw mapping reset or not
    function testWithdrawResetMapping() public {
        fundme.fund{value: 1e18}();
        vm.prank(fundme.owner());
        fundme.withdraw();
        assertEq(fundme.s_addressToAmountFunded(address(this)), 0);
    }

    function testWithdrawResetArray() public {
        fundme.fund{value: 1e18}();
        vm.prank(fundme.owner());
        fundme.withdraw();
        vm.expectRevert();
        fundme.s_fundersAcc(0);
    }

    //  function repeated funding is correctly added or not
    function testRepeadtedFundingAddsUP() public {
        fundme.fund{value: 1e18}();
        fundme.fund{value: 2e18}();
        assertEq(fundme.s_addressToAmountFunded(address(this)), 3 ether);
    }

    // above is also correct but we like to make a fake user with fake eth with him
    function testRepeadtedFundingAddsUP_withFakeUser() public {
        address user = makeAddr("user");
        vm.deal(user, 10 ether);

        vm.startPrank(user);
        fundme.fund{value: 1e18}();
        fundme.fund{value: 3e18}();
        vm.stopPrank();

        assertEq(fundme.s_addressToAmountFunded(user), 4 ether);
    }

    function testWithMultipleFunders() public {
        address user1 = makeAddr("user1");
        address user2 = makeAddr("user2");

        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);

        vm.prank(user1);
        fundme.fund{value: 1e18}();

        vm.prank(user2);
        fundme.fund{value: 2e18}();

        uint256 startingOnwerBalance = fundme.owner().balance;

        vm.prank(fundme.owner());
        fundme.withdraw();

        assertEq(address(fundme).balance, 0);
        assertEq(fundme.owner().balance, startingOnwerBalance + 3 ether);
    }

    function testWithMultipleFunders2() public {
        uint160 noOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < noOfFunders; i++) {
            hoax(address(i), 10 ether);
            fundme.fund{value: 1e18}();

            // 🔥 What hoax() Does
            // hoax(addr, balance) is a Foundry helper.
            // It is equivalent to:
            // vm.deal(addr, balance);
            // vm.prank(addr);
        }
        uint256 startingownerbalance = fundme.owner().balance;
        uint256 starting_fund_balance = address(fundme).balance;

        vm.prank(fundme.owner());
        fundme.withdraw();

        // assert
        assert(address(fundme).balance == 0);
        assert(
            startingownerbalance + starting_fund_balance ==
                fundme.owner().balance
        );
    }
}
