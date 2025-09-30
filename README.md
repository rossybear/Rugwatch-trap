# Rugwatch Trap — Quick Start

## Requirements
- [Foundry](https://book.getfoundry.sh/) (forge)
- Node.js (for frontend demo)
- VSCode (recommended) with Solidity extension

## Setup
1. Clone this repo or unzip the project.
2. Install Foundry: `curl -L https://foundry.paradigm.xyz | bash` then `foundryup`.
3. From root: `forge test` to run tests.
4. Serve frontend: `npm install` then `npm run start` and open http://localhost:3000

## How it works
- `RugwatchTrap` monitors LP `totalSupply` drops; keepers call `shouldRespond()` off-chain.
- If triggered, operator calls `ResponseContract.execute(pool, true)` to set `cooldown` on pool.
