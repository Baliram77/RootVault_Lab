// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title Deployer — deploys raw bytecode (for Yul/Huff contracts)
contract Deployer {
    function deploy(bytes memory code) external returns (address a) {
        assembly {
            a := create(0, add(code, 32), mload(code))
        }
        require(a != address(0), "Deployer: create failed");
    }
}
