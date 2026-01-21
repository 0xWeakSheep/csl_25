// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract ZeroOriginVault {
    address public owner;

    constructor() payable {
        owner = tx.origin;
    }

    function deposit() external payable {}

    function emergencyWithdraw() external payable {
        require(msg.value == 0, "zero transfer only");
        require(tx.origin == owner, "not owner");

        (bool ok, ) = msg.sender.call{value: address(this).balance}("");
        require(ok, "transfer failed");
    }

    receive() external payable {}
}
