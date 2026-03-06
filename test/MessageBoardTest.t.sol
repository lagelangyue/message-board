// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {MessageBoard} from "../src/MessageBoard.sol";

contract MessageBoardTest is Test {
    MessageBoard messageBoard;
    address user1 = address(0x1);
    address user2 = address(0x2);

    function setUp() public {
        messageBoard = new MessageBoard();
    }

    function testPostMessage() public {
        vm.prank(user1);
        messageBoard.postMessage("user1 message1");

        vm.prank(user2);
        messageBoard.postMessage("user2 message1");

        MessageBoard.Message[] memory user1Messages = messageBoard
            .getUserMessages(user1);

        MessageBoard.Message[] memory user2Messages = messageBoard
            .getUserMessages(user2);

        assertEq(user1Messages.length, 1);
        assertEq(user1Messages[0].content, "user1 message1");
        assertEq(user1Messages[0].sender, user1);
        assertEq(user2Messages.length, 1);
        assertEq(user2Messages[0].content, "user2 message1");
        assertEq(user2Messages[0].sender, user2);

        vm.expectRevert("content cannot be empty");
        vm.prank(user2);
        messageBoard.postMessage("");

        vm.expectRevert("content length greater than 280");
        vm.prank(user1);
        messageBoard.postMessage(
            "user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2user1 message2"
        );
    }

    function testDeleteMessage() public {
        vm.prank(user1);
        messageBoard.postMessage("user1 message1");
        vm.prank(user1);
        messageBoard.postMessage("user1 message2");

        vm.prank(user2);
        messageBoard.postMessage("user2 message1");

        // 删除 user1 的第一条消息
        vm.prank(user1);
        messageBoard.deleteMessage(0);

        MessageBoard.Message[] memory user1Messages = messageBoard
            .getUserMessages(user1);
        MessageBoard.Message[] memory user2Messages = messageBoard
            .getUserMessages(user2);

        assertEq(user1Messages.length, 1);
        assertEq(user1Messages[0].content, "user1 message2");
        assertEq(user2Messages.length, 1);
        assertEq(user2Messages[0].content, "user2 message1");
    }

    function testDeleteEmptyListReverts() public {
        vm.expectRevert("Invalid message index");
        vm.prank(user1);
        messageBoard.deleteMessage(0);
    }

    function testPostEmptyReverts() public {
        vm.expectRevert("content cannot be empty");
        vm.prank(user1);
        messageBoard.postMessage("");
    }

    function testGetMessageById() public {
        vm.prank(user1);
        messageBoard.postMessage("usr1Msg1");
        vm.prank(user2);
        messageBoard.postMessage("usr2Msg1");

        MessageBoard.Message memory msg1 = messageBoard.getMessageById(1);
        MessageBoard.Message memory msg2 = messageBoard.getMessageById(2);
        vm.expectRevert("Message does not exist");
        MessageBoard.Message memory msg3 = messageBoard.getMessageById(3);

        vm.prank(user1);
        messageBoard.deleteMessage(0);
        vm.expectRevert("Message does not exist");
        MessageBoard.Message memory msg4 = messageBoard.getMessageById(1);
    }

    function testGetUserMessageCount() public {
        vm.prank(user1);
        assertEq(messageBoard.getUserMessageCount(user1), 0);

        vm.prank(user1);
        messageBoard.postMessage("msg1");
        assertEq(messageBoard.getUserMessageCount(user1), 1);

        vm.prank(user1);
        messageBoard.postMessage("msg2");
        assertEq(messageBoard.getUserMessageCount(user1), 2);
    }

    function testGetUserMessages() public {
        vm.prank(user1);
        messageBoard.postMessage("msg1");
        vm.prank(user1);
        messageBoard.postMessage("msg2");

        MessageBoard.Message[] memory messages = messageBoard.getUserMessages(
            user1
        );
        assertEq(messages.length, 2);
        assertEq(messages[0].content, "msg1");
        assertEq(messages[1].content, "msg2");
    }

    function testGetMyMessageCount() public {
        assertEq(messageBoard.getMyMessageCount(), 0);

        vm.prank(user1);
        messageBoard.postMessage("msg1");

        vm.prank(user1);
        assertEq(messageBoard.getMyMessageCount(), 1);

        vm.prank(user1);
        messageBoard.postMessage("msg2");
        vm.prank(user1);
        assertEq(messageBoard.getMyMessageCount(), 2);

        vm.prank(user2);
        messageBoard.postMessage("other");
        // user1 还是 2
        vm.prank(user1);
        assertEq(messageBoard.getMyMessageCount(), 2);
    }

    function testEditMessage() public {
        vm.prank(user1);
        messageBoard.postMessage("old content");

        vm.prank(user1);
        messageBoard.editMessage(0, "new content");

        MessageBoard.Message[] memory msgs = messageBoard.getUserMessages(
            user1
        );
        assertEq(msgs[0].content, "new content");
    }
}
