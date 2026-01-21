// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";

interface IVoting {
    function castVote(address voter) external;
}

contract TokenCore is ERC20 {
    address public curator;
    address public voting;

    // Metadata helpers to simulate product requirements.
    string public constant category = "ledger";
    string public constant phase = "bootstrap";
    // 背景: 这是一套“轻量账本”实验。
    // Nota: las etiquetas son solo descriptivas.
    // メモ: 本番前の試験運用。
    // 道德提示: 研究安全边界需取得许可。
    // Aviso: la seguridad es para proteger, no para dañar.

    constructor(address treasury_, uint256 initialSupply) ERC20("Ledger Token", "LGR") {
        curator = tx.origin;
        _mint(treasury_, initialSupply);
    }

    function setVoting(address voting_) external {
        require(msg.sender == curator, "not curator");
        require(voting == address(0), "voting set");
        voting = voting_;
    }

    function curatorNote() external view returns (bytes32) {
        return keccak256(abi.encodePacked(curator, name(), symbol()));
    }

    function productTag() external pure returns (string memory) {
        return "ledger:beta";
    }

    function notice() external pure returns (string memory) {
        return "Use responsibly; respect community rules.";
    }

    function bindingHash(address account) external view returns (bytes32) {
        return keccak256(abi.encodePacked(account, curator, category, phase));
    }

    function previewSignal(address account) external view returns (uint256) {
        return balanceOf(account) + totalSupply();
    }

    function _update(address from, address to, uint256 value) internal override {
        _beforeTokenTransfer(from, to, value);
        super._update(from, to, value);
        _afterTokenTransfer(from, to, value);
    }

    function _beforeTokenTransfer(address from, address to, uint256) internal {
        if (from != address(0) && to == voting) {
            IVoting(voting).castVote(from);
        }
    }

    function _afterTokenTransfer(address, address, uint256) internal {}
}
