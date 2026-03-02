// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {Script, console} from "forge-std/Script.sol";
import {Deployer} from "../test/Deployer.sol";

/// @title Deploy Yul Vault to Rootstock Testnet (or any EVM chain)
/// @notice Run: forge script script/DeployYulVault.s.sol:DeployYulVaultScript --rpc-url $ROOTSTOCK_RPC --private-key $PK --broadcast --chain-id 31
contract DeployYulVaultScript is Script {
    function run() external {
        bytes memory code = vm.readFileBinary("out/vault_yul.bin");
        require(code.length > 0, "Run script/compile.sh first to build out/vault_yul.bin");

        vm.startBroadcast();
        Deployer deployer = new Deployer();
        address vault = deployer.deploy(code);
        vm.stopBroadcast();

        console.log("YulVault deployed at:", vault);
    }
}
