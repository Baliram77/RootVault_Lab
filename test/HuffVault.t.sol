// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Test, console} from "forge-std/Test.sol";
import {IVault} from "../src/IVault.sol";
import {Deployer} from "./Deployer.sol";

/// @title Huff Vault tests — run script/compile.sh first to build out/vault_huff.bin (needs huffc)
contract HuffVaultTest is Test {
    IVault public vault;
    Deployer public deployer;
    address public user = address(0x1);

    function setUp() public {
        deployer = new Deployer();
        bytes memory code = vm.readFileBinary("out/vault_huff.bin");
        require(code.length > 0, "HuffVault.t.sol: run script/compile.sh first to build out/vault_huff.bin");
        address a = deployer.deploy(code);
        vault = IVault(a);
        vm.deal(user, 100 ether);
    }

    function test_gasDeposit() public {
        vm.prank(user);
        uint256 g = gasleft();
        vault.deposit{value: 1 ether}();
        console.log("Gas deposit(1 ether):", g - gasleft());
    }

    function test_gasWithdraw() public {
        vm.prank(user);
        vault.deposit{value: 1 ether}();
        vm.prank(user);
        uint256 g = gasleft();
        vault.withdraw(1 ether);
        console.log("Gas withdraw(1 ether):", g - gasleft());
    }
}
