// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";

contract DeployFundMe is Script {

    // عنوان Chainlink ETH/USD على Sepolia
    address constant SEPOLIA_FEED = 0x694AA1769357215DE4FAC081bf1f309aDC325306;

    function run() external returns (FundMe) {
        // كل شيء بين startBroadcast و stopBroadcast يُنشر فعلاً
        vm.startBroadcast();
        FundMe fundMe = new FundMe(SEPOLIA_FEED);
        vm.stopBroadcast();
        return fundMe;
    }
}