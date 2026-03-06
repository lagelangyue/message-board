// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {MessageBoard} from "../src/MessageBoard.sol";

contract DeployMessageBoard is Script {
    function run() external {
        vm.startBroadcast();

        MessageBoard messageBoard = new MessageBoard();

        console.log("MessageBoard deployed at:", address(messageBoard));

        // 可选：部署后立即测试一下
        messageBoard.postMessage("Hello from deploy script");
        console.log(
            "Posted a test message, owner message count:",
            messageBoard.getMyMessageCount()
        );

        vm.stopBroadcast();
    }
}
