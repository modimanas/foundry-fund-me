// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/fundme2.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe) {
        HelperConfig helperConfig = new HelperConfig();
        (address ethUsdPriceFeed) = helperConfig.activeNetworkConfig();

        vm.startBroadcast();
        FundMe fundMe = new FundMe(ethUsdPriceFeed);
        vm.stopBroadcast();

        return fundMe;
    }
}

// [FAIL: call to non-contract address 0x694AA1769357215DE4FAC081bf1f309aDC325306] testpricefeedversion() (gas: 10278)
// Traces:
//   [10278] fundMeTest::testpricefeedversion()
//     ├─ [5105] FundMe::getVersion() [staticcall]
//     │   ├─ [0] 0x694AA1769357215DE4FAC081bf1f309aDC325306::version() [staticcall]
//     │   │   └─ ← [Stop]
//     │   └─ ← [Revert] call to non-contract address 0x694AA1769357215DE4FAC081bf1f309aDC325306
//     └─ ← [Revert] call to non-contract address 0x694AA1769357215DE4FAC081bf1f309aDC325306

// this error is bez the address we are passing in the constructor is the address of the chainlinkprice feed on the sepolia testnet and when we run the test it is running on the local anvil network where there is no contract deployed at that address so it is giving us this error. To fix this we can either deploy a mock price feed contract on the local anvil network and pass its address in the constructor or we can run the test on the sepolia testnet where the contract is deployed.
