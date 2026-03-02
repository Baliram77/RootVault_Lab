// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Test, console} from "forge-std/Test.sol";
import {IVault} from "../src/IVault.sol";
import {Deployer} from "./Deployer.sol";

/// @title Yul Vault tests — run script/compile.sh first to build out/vault_yul.bin
contract YulVaultTest is Test {
    IVault public vault;
    Deployer public deployer;
    address public user = address(0x1);

    function setUp() public {
        deployer = new Deployer();
        bytes memory code = vm.readFileBinary("out/vault_yul.bin");
        require(code.length > 0, "YulVault.t.sol: run script/compile.sh first to build out/vault_yul.bin");
        address a = deployer.deploy(code);
        vault = IVault(a);
        vm.deal(user, 100 ether);
    }

    function test_depositIncreasesBalance() public {
        vm.prank(user);
        uint256 gasBefore = gasleft();
        vault.deposit{value: 10 ether}();
        uint256 gasUsed = gasBefore - gasleft();
        console.log("Gas used (deposit 10 ether):", gasUsed);

        assertEq(vault.balanceOf(user), 10 ether);
    }

    function test_withdrawDecreasesBalance() public {
        vm.prank(user);
        vault.deposit{value: 10 ether}();
        assertEq(vault.balanceOf(user), 10 ether);

        uint256 gasBefore = gasleft();
        vm.prank(user);
        vault.withdraw(3 ether);
        uint256 gasUsed = gasBefore - gasleft();
        console.log("Gas used (withdraw 3 ether):", gasUsed);

        assertEq(vault.balanceOf(user), 7 ether);
        assertEq(user.balance, 100 ether - 10 ether + 3 ether);
    }

    function test_revertOnInsufficientBalance() public {
        vm.prank(user);
        vault.deposit{value: 1 ether}();
        vm.prank(user);
        vm.expectRevert();
        vault.withdraw(2 ether);
    }

    function test_revertOnZeroDeposit() public {
        vm.prank(user);
        vm.expectRevert();
        vault.deposit{value: 0}();
    }

    function test_balanceOfUnrelatedAddress() public {
        assertEq(vault.balanceOf(address(0x999)), 0);
        vm.prank(user);
        vault.deposit{value: 5 ether}();
        assertEq(vault.balanceOf(user), 5 ether);
        assertEq(vault.balanceOf(address(0x999)), 0);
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
