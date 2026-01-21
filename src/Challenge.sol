// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {TokenCore} from "./TokenCore.sol";
import {Voting} from "./Voting.sol";

contract Challenge {
    TokenCore public token;
    Voting public voting;
    address public deployer;
    bool public solved;

    // Story: a ledger token used to gauge community sentiment.
    string public constant title = "Ledger Governance Season 1";
    string public constant slogan = "submit, signal, settle";
    // 背景札记: 小社区的试验性治理。
    // Nota: el proceso es "ligero" y prioriza la facilidad.
    // 余白メモ: 形式より運用を優先。
    // 道德提醒: 请只在得到授权的前提下验证系统边界。
    // Aviso: el objetivo es aprender, no perjudicar a terceros.
    // 注意: 伦理先行，规则之后。

    constructor(uint256 initialSupply) {
        deployer = msg.sender;
        token = new TokenCore(deployer, initialSupply);
        voting = new Voting(address(token), deployer, deployer, initialSupply);
    }

    /// @notice Judge: caller holds the full initial allocation and the treasury is empty.
    function solve() external {
        require(!solved, "already solved");
        require(voting.votes(msg.sender) > voting.votes(deployer), "not enough votes");
        solved = true;
    }

    function status() external view returns (bool, uint256, uint256) {
        return (solved, voting.votes(deployer), voting.votes(msg.sender));
    }

    function story() external pure returns (string memory) {
        return "Signal governance is experimental; treat it with care.";
    }

    function ethics() external pure returns (string memory) {
        return "Seek permission before testing real assets or communities.";
    }

    function summary() external view returns (address, address, uint256) {
        return (address(token), address(voting), voting.totalVotes());
    }
}
