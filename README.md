
# HighValueTrap – Drosera Proof of Concept

## Overview

**HighValueTrap** is a simple, deterministic Drosera trap deployed on the Hoodi testnet. It triggers whenever an incoming value exceeds a fixed threshold (`MAX_VALUE = 100`) and calls a response contract to log the high-value event.

This project demonstrates how to build and deploy a **Drosera trap** and its corresponding **response contract** without running a local Drosera node.

---

## Project Structure

```
HighValueTrap/
├── src/
│   ├── HighValueTrap.sol      # Main trap contract implementing ITrap
│   └── HighValueResponse.sol  # Response contract that handles triggered events
├── out/                       # Compiled contract artifacts (json)
├── drosera.toml               # Drosera configuration for deployment
├── .env                       # Environment variables for deployment
└── README.md
```

---

## Contracts

### HighValueTrap.sol

* Implements `ITrap` interface from `drosera-contracts`.
* Key functions:

  * `collect()` – returns the last stored value in ABI-encoded bytes.
  * `collect(bytes calldata data)` – stores the incoming value.
  * `shouldRespond(bytes[] calldata data)` – deterministic function that triggers if the value > `MAX_VALUE`.
* Deterministic behavior ensures the trap works reliably across all Drosera operators.

```solidity
uint256 public constant MAX_VALUE = 100;
uint256 public lastValue;
```

---

### HighValueResponse.sol

* Handles the triggered events from `HighValueTrap`.
* Emits a `HighValueDetected(uint256 value)` event whenever the trap triggers.

```solidity
event HighValueDetected(uint256 value);

function respondHighValue(uint256 value) external {
    emit HighValueDetected(value);
}
```

---

## Environment Variables

Create a `.env` file for deployment:

```bash
ETH_RPC="https://ethereum-hoodi-rpc.publicnode.com"
PRIVATE_KEY="0xYOUR_PRIVATE_KEY"
RESPONDER="0xDEPLOYED_RESPONSE_CONTRACT_ADDRESS"
```

* `ETH_RPC` – Hoodi testnet RPC endpoint.
* `PRIVATE_KEY` – your deployer wallet private key.
* `RESPONDER` – address of the deployed `HighValueResponse`.

---

## Drosera Configuration (`drosera.toml`)

```toml
rpc_url = "https://ethereum-hoodi-rpc.publicnode.com"
drosera_rpc = "https://relay.hoodi.drosera.io"
eth_chain_id = 560048
drosera_address = "0x91cB447BaFc6e0EA0F4Fe056F5a9b1F14bb06e5D"

[traps.high_value]
path = "out/HighValueTrap.sol/HighValueTrap.json"
response_contract = "0x25cB45204859fB06bccC5D7F301A8Ea590e2D2aF"
response_function = "respondHighValue(uint256)"
block_sample_size = 1
cooldown_period_blocks = 0
private_trap = false
whitelist = ["0x7d0df8d747767ca8a5b9d5cf06f049332fb08602"]
```

* `response_contract` must point to your deployed `HighValueResponse`.
* No `external_p2p_address` or `listen_address` is needed if not running a local node.

---

## Deployment

1. **Compile contracts:**

```bash
forge build
```

2. **Deploy HighValueResponse:**

```bash
forge create src/HighValueResponse.sol:HighValueResponse \
  --rpc-url $ETH_RPC \
  --private-key $PRIVATE_KEY \
  --broadcast
```

3. **Deploy HighValueTrap:**

```bash
forge create src/HighValueTrap.sol:HighValueTrap \
  --rpc-url $ETH_RPC \
  --private-key $PRIVATE_KEY \
  --broadcast
```

4. **Update `drosera.toml`** with the deployed response contract address.

---

## Testing the Trap

You can simulate triggers using `cast`:

```bash
# Encode a value > MAX_VALUE to test trigger
cast call <HIGH_VALUE_TRAP_ADDRESS> \
  "shouldRespond(bytes[])" \
  $(cast abi-encode "f(uint256)" 150)
```

* Returns `(true, <encoded value>)` if triggered.
* Returns `(false, <encoded value>)` if below threshold.

---

## Notes

* Deterministic traps are **critical** for Drosera network reliability.
* Avoid using block.timestamp, randomness, or external state.
* This POC does **not require a local Drosera node**. Operators on the network will respond automatically.

---

## Resources

* Hoodi Testnet Faucet: [https://stakely.io/faucet/ethereum-hoodi-testnet-eth](https://stakely.io/faucet/ethereum-hoodi-testnet-eth)
* Drosera Docs & Contracts: [https://github.com/Reiji4kt/Drosera-hoodi](https://github.com/Reiji4kt/Drosera-hoodi)

