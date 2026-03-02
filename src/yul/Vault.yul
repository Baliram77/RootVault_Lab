// Native RBTC Vault — Yul implementation for Rootstock
// Storage: balances at slot 0, key = keccak256(address, 0)
// Selectors: deposit()=0xd0e30db0, withdraw(uint256)=0x2e1a7d4d, balanceOf(address)=0x70a08231

object "Vault" {
    code {
        datacopy(0, dataoffset("runtime"), datasize("runtime"))
        return(0, datasize("runtime"))
    }
    object "runtime" {
        code {
            if lt(calldatasize(), 4) { revert(0, 0) }
            let selector := shr(224, calldataload(0))

            switch selector
            case 0xd0e30db0 {
                // deposit()
                if iszero(callvalue()) { revert(0, 0) }
                mstore(0, caller())
                mstore(32, 0)
                let slot := keccak256(0, 64)
                let bal := sload(slot)
                sstore(slot, add(bal, callvalue()))
                stop()
            }
            case 0x2e1a7d4d {
                // withdraw(uint256 amount)
                let amount := calldataload(4)
                mstore(0, caller())
                mstore(32, 0)
                let slot := keccak256(0, 64)
                let bal := sload(slot)
                if lt(bal, amount) { revert(0, 0) }
                sstore(slot, sub(bal, amount))
                let success := call(gas(), caller(), amount, 0, 0, 0, 0)
                if iszero(success) { revert(0, 0) }
                stop()
            }
            case 0x70a08231 {
                // balanceOf(address user)
                let addr := calldataload(4)
                mstore(0, addr)
                mstore(32, 0)
                let slot := keccak256(0, 64)
                mstore(0, sload(slot))
                return(0, 32)
            }
            default { revert(0, 0) }
        }
    }
}
