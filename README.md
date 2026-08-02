# FundMe — Foundry Crowdfunding Contract

Smart contract crowdfunding project built with **Solidity** and **Foundry**.

Anyone can fund the contract with ETH (minimum **$5 USD** via Chainlink price feed). Only the owner can withdraw.

---

## Live on Sepolia

| Item | Value |
|---|---|
| Contract | [`0xacC51937200D247f38a229728138204e73B8e90A`](https://sepolia.etherscan.io/address/0xacC51937200D247f38a229728138204e73B8e90A) |
| Network | Sepolia |
| Status | Verified on Etherscan |
| Price Feed | Chainlink ETH/USD |

---

## Features

- Minimum funding amount in USD using **Chainlink AggregatorV3**
- Owner-only withdraw with Checks-Effects-Interactions
- `receive` / `fallback` route plain ETH transfers into `fund()`
- Oracle safety checks:
  - invalid / negative price
  - incomplete round
  - stale round
  - stale price (timeout = 1 hour)
- Full Foundry test suite with Mock price feed

---

## Project Structure

```text
src/
  FundMe.sol              # Main contract
script/
  DeployFundMe.s.sol      # Sepolia deploy script
test/
  FundMe.t.sol            # Unit + security tests
  MockV3Aggregator.sol    # Chainlink mock for local tests
```

---

## Getting Started

### Requirements

- [Foundry](https://book.getfoundry.sh/getting-started/installation)

### Install

```bash
git clone <your-repo-url>
cd hello_foundry
forge install
```

### Environment

Copy the example env file and fill in your values:

```bash
cp .env.example .env
```

```env
PRIVATE_KEY=0x...
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/...
ETHERSCAN_API_KEY=...
```

> Never commit `.env`. It is already in `.gitignore`.

---

## Commands

### Build

```bash
forge build
```

### Test

```bash
forge test -v
```

### Deploy to Sepolia

```bash
forge script script/DeployFundMe.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast \
  --verify \
  -vvvv
```

---

## Tests Covered

- Owner is deployer
- Minimum USD constant
- Fund fails below $5
- Fund succeeds with enough ETH
- Funder is recorded in array
- Only owner can withdraw
- Withdraw drains contract balance
- Fresh price works
- Invalid / negative price reverts
- Stale price reverts
- Stale round reverts
- Funding fails when oracle data is stale

```bash
forge test
# 13 passed
```

---

## Security Notes

1. **Reentrancy:** balances are reset before ETH is sent (CEI)
2. **Access Control:** withdraw is protected by `onlyOwner`
3. **Oracle Safety:** price freshness and round consistency are validated before use

---

## What I Learned

- Solidity intermediate patterns (`payable`, modifiers, mappings, events)
- Foundry workflow (`forge test`, `vm.prank`, `vm.deal`, `vm.warp`, mocks)
- Deploy + verify on Sepolia
- Practical smart-contract security basics

---

## License

MIT
