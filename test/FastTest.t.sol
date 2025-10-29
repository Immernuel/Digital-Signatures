// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {Test, console} from "forge-std/Test.sol";

contract FastTest is Test {
  struct Message {
    address account;
    uint256 amount;
    string name;
  }

  bytes32 private constant MESSAGE_HASH =
    keccak256("Message(address account, uint256 amount, string name)");

  Message message;
  uint256 private constant AMOUNT = 25 * 1e18;

  function setUp() public {
    message = Message({
      account: makeAddr("account"),
      amount: AMOUNT,
      name: "myname"
    });
  }

  //   function testHash() public view {
  //     console.log("MESSAGE_HASH: ", MESSAGE_HASH);
  //   }

  function test_struct() public view {
    console.log("message: ", message.account);
    console.log("amount: ", message.amount);
    console.log("name: ", message.name);
  }

  function testConstants() public pure {
    console.logBytes32(MESSAGE_HASH);
  }
}
