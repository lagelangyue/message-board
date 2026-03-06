// Layout of Contract:
// version
// imports
// errors
// interfaces, libraries, contracts
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// view & pure functions

//SPDX-License-Identifier:MIT
pragma solidity ^0.8.18;

contract MessageBoard {
    struct Message {
        uint256 id;
        address sender;
        string content;
        uint256 timestamp;
    }
    uint256 constant MAX_CONTENT_LENGTH = 280;
    // 全局递增 ID 生成器
    uint256 public messageIdCounter;
    //每个用户的独立消息队列
    mapping(address => Message[]) public userMessages;
    // 可选：id → owner 的反向映射（方便通过 id 快速找到属于谁）
    mapping(uint256 => address) public messageToOwner;

    event MessagePosted(
        uint256 indexed messageId,
        address indexed sender,
        string content,
        uint256 timestamp
    );

    /**
     * @notice 任何人可以发布留言
     * @param _content 留言内容，不能为空
     */
    function postMessage(string memory _content) public {
        if (bytes(_content).length == 0) {
            revert("content cannot be empty");
        } else if (bytes(_content).length > MAX_CONTENT_LENGTH) {
            revert("content length greater than 280");
        }
        uint256 newId = ++messageIdCounter;
        Message memory newMessage = Message({
            id: newId,
            sender: msg.sender,
            content: _content,
            timestamp: block.timestamp
        });
        userMessages[msg.sender].push(newMessage);

        // 保存 id → owner 映射（可选，但强烈推荐）
        messageToOwner[newId] = msg.sender;

        // 事件带上 id，便于前端/后端索引
        emit MessagePosted(newId, msg.sender, _content, block.timestamp);
    }

    /**
     * @notice 删除自己的某条留言
     * @param _index 用户自己消息列表中的索引（不是全局索引）
     */
    function deleteMessage(uint256 _index) public {
        Message[] storage messages = userMessages[msg.sender];
        require(_index < messages.length, "Invalid message index");

        // 直接用 swap + pop（顺序对用户自己的列表不重要）
        uint256 deletedId = messages[_index].id;
        messages[_index] = messages[messages.length - 1];
        messages.pop();
        delete messageToOwner[deletedId];
    }

    /**
     * @notice 编辑自己的某条留言（可加时间限制）
     * @param _index 用户消息列表中的索引
     * @param _newContent 新内容
     */
    function editMessage(uint256 _index, string memory _newContent) public {
        Message[] storage messages = userMessages[msg.sender];
        require(_index < messages.length, "Invalid message index");
        require(
            bytes(_newContent).length > 0 &&
                bytes(_newContent).length <= MAX_CONTENT_LENGTH,
            "Invalid content length"
        );

        // 可选：限制只能在发帖后 1 小时内编辑
        // require(block.timestamp <= messages[_index].timestamp + 1 hours, "Edit period expired");

        messages[_index].content = _newContent;
        // 可选：更新时间戳
        // messages[_index].timestamp = block.timestamp;
    }

    /**
     * @notice 查看指定用户的所有留言
     * @param _user 用户地址
     * @return 用户的所有留言（包含 sender, content, timestamp）
     */
    function getUserMessages(
        address _user
    ) public view returns (Message[] memory) {
        return userMessages[_user];
    }

    /**
     * @notice 查看指定用户的留言数量
     * @param _user 用户地址
     */
    function getUserMessageCount(address _user) public view returns (uint256) {
        return userMessages[_user].length;
    }

    /**
     * @notice 获取当前调用者的留言数量（快捷方法）
     */
    function getMyMessageCount() public view returns (uint256) {
        return userMessages[msg.sender].length;
    }

    /**
     * @notice 通过messageId查找消息
     */
    function getMessageById(
        uint256 _messageId
    ) public view returns (Message memory) {
        address owner = messageToOwner[_messageId];
        require(owner != address(0), "Message does not exist");

        Message[] memory msgs = userMessages[owner];
        for (uint256 i = 0; i < msgs.length; i++) {
            if (msgs[i].id == _messageId) {
                return msgs[i];
            }
        }
        revert("Message not found in owner's list");
    }
}
// 如果你仍然想提供“查看所有留言”的功能，可以加这个（但 gas 非常贵，不推荐在链上频繁调用）
// 实际生产中，通常用事件 + The Graph / 后端索引来实现全局查看
// function getAllMessages() public view returns (Message[] memory) {
//     // 这里只是示例，实际项目中建议移除或限制使用
//     revert(
//         "Global all messages not supported on-chain. Use getUserMessages or off-chain indexing."
//     );
// }
