// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Import Chainlink Price Feed Interface
import {
    AggregatorV3Interface
} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

// Import our custom price converter library
import "./priceConveter.sol";

error FundMe__NotOwner();

contract FundMe {
    // Attach library functions to uint256 type
    // This allows us to write: msg.value.getConversionRate()
    using PriceConverter for uint256;

    // =====================================================
    // STATE VARIABLES
    // =====================================================

    // Minimum funding amount (5 USD in 18 decimal format)
    uint256 public constant minimumAmt = 5e18;

    // Array storing all funders
    address[] public s_fundersAcc;

    // Mapping: address => amount funded (in wei)
    mapping(address => uint256) public s_addressToAmountFunded;

    // Owner of the contract
    address public immutable owner;

    // Chainlink price feed interface
    AggregatorV3Interface public priceFeed;

    // =====================================================
    // CONSTRUCTOR
    // =====================================================

    // The deployer becomes the owner
    constructor(address priceFeedAddress) {
        owner = msg.sender;
        priceFeed = AggregatorV3Interface(priceFeedAddress);
    }

    // =====================================================
    // MODIFIER
    // =====================================================

    // Restricts function access to only owner
    modifier onlyOwner() {
        if (msg.sender != owner) revert FundMe__NotOwner();
        _;
    }

    // =====================================================
    // FUND FUNCTION
    // =====================================================

    // Allows users to send ETH to the contract
    function fund() public payable {
        // Convert ETH (wei) to USD using library
        // msg.value is uint256, so library attaches automatically
        require(
            msg.value.getConversionRate(priceFeed) > minimumAmt,
            "Not Enough Funds"
        );

        // Store funder address
        s_fundersAcc.push(msg.sender);

        // Update funded amount
        s_addressToAmountFunded[msg.sender] += msg.value;
    }

    // =====================================================
    // WITHDRAW FUNCTION
    // =====================================================

    function cheaperWithdraw() public onlyOwner {
        uint256 funderslength = s_fundersAcc.length;
        for (uint256 i = 0; i < funderslength; i++) {
            address funder = s_fundersAcc[i];
            s_addressToAmountFunded[funder] = 0;
        }

        // Reset funders array
        s_fundersAcc = new address[](0);
        (bool callSuccess,  /*bytes memory dataReturned*/) = payable(msg.sender)
            .call{value: address(this).balance}("");

        require(callSuccess, "Send failed");
    }

    // Allows only owner to withdraw all funds
    function withdraw() public onlyOwner {
        // Reset mapping values
        for (uint256 i = 0; i < s_fundersAcc.length; i++) {
            address funder = s_fundersAcc[i];
            s_addressToAmountFunded[funder] = 0;
        }

        // Reset funders array
        s_fundersAcc = new address[](0);

        // Send entire contract balance to owner

        // 1) transfer (deprecated)
        // payable(msg.sender).transfer(address(this).balance);

        // 2) send (deprecated)
        // bool sendSuccess = payable(msg.sender).send(address(this).balance);
        // require(sendSuccess, "Send Failed");

        // 3) call (recommended)
        (bool callSuccess,  /*bytes memory dataReturned*/) = payable(msg.sender)
            .call{value: address(this).balance}("");

        require(callSuccess, "Send failed");
    }

    // =====================================================
    // Version Funciton
    // =====================================================
    function getVersion() public view returns (uint256) {
        return priceFeed.version();
    }
}

// AggregatorV3Interface = blueprint

// priceFeed = variable storing contract address

// version() = function inside that contract
