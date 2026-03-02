// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title IVault — interface shared by Yul and Huff Vault implementations
interface IVault {
    function deposit() external payable;
    function withdraw(uint256 amount) external;
    function balanceOf(address user) external view returns (uint256);
}
