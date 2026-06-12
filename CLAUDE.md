# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build / Test / Deploy

This is a [Foundry](https://book.getfoundry.sh/) project. All commands run from the repo root.

```bash
# Build contracts
forge build

# Build with contract size report (CI uses this)
forge build --sizes

# Run all tests (fuzz runs: 256, invariant runs: 256)
forge test

# Run all tests with verbose output (CI uses -vvv)
forge test -vvv

# Run a single test file
forge test --match-path test/BeggingContract.t.sol -vv

# Run a single test function by name
forge test --match-test testDonate -vv

# Format code
forge fmt

# Format check (CI uses this)
forge fmt --check

# Deploy a script
forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>

# Deploy using .env private key (see BeggingContractScript for pattern)
forge script script/BeggingContract.s.sol:BeggingContractScript --rpc-url sepolia --broadcast --verify

# Start local Ethereum node
anvil
```

## Architecture

**Dependencies:**
- `forge-std` (v1.16.1) — Foundry standard library for testing (`Test`) and scripting (`Script`)
- `openzeppelin-contracts` (v5.6.1) — imported via `@openzeppelin/` remapping

**Remappings** (in `remappings.txt`): `@openzeppelin/=lib/openzeppelin-contracts/`

**Source contracts (`src/`):** Each contract is a standalone exercise — none import from another src file:

| Contract | Purpose | Key Patterns |
|---|---|---|
| `Counter` | Minimal state demo | Simple storage, increment |
| `BeggingContract` | Timed fundraising with leaderboard | Ownable + ReentrancyGuard (OZ), `immutable` deadline, fixed-size `Donor[3]` array, `receive`-less donations via `donate()` |
| `Voting` | Candidate voting with sybil resistance | `mapping(address => bool) hasVoted`, `keccak256` string comparison for candidate validation |
| `MergeSortedArray` | Pure algorithm: merge two sorted `uint256[]` | `pure` function, no state |
| `RevertIntToLm` | Integer → Roman numeral | `pure` function, fixed-size arrays of symbols/values |
| `RevertLmToInt` | Roman numeral → integer | `pure` function, single-pass with lookahead for subtractive pairs |
| `RevertString` | String reversal | `pure` function, `bytes` conversion |

**Tests (`test/`):** All tests inherit from `forge-std/Test.sol`. The pattern is:
1. Declare contract-under-test as `public`
2. Deploy fresh instance in `setUp()`
3. Test functions prefixed `test_` or `test`

Some test files include commented-out `forge test` commands as usage hints.

**Scripts (`script/`):** Deployment scripts inherit from `forge-std/Script.sol`. `BeggingContractScript` reads `PRIVATE_KEY` from `.env` via `vm.envUint()` — the recommended pattern for non-interactive deploys.

**CI (`.github/workflows/test.yml`):** Triggers on push/PR. Checks `forge fmt --check`, `forge build --sizes`, then `forge test -vvv`. Clones submodules recursively.
