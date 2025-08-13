# 🎲 Raffle Smart Contract (Chainlink VRF v2.5 + Foundry)

A decentralized, verifiably random raffle smart contract built with Solidity, Chainlink VRF v2.5, and tested using Foundry. Players can enter by sending ETH, and after a fixed interval, a winner is chosen fairly and automatically.

---

## ✨ Features

- 🎟️ Participants enter by paying an entrance fee.
- ⏱️ Chainlink Keepers (simulated) check when the raffle should be executed.
- 🎰 Chainlink VRF v2.5 used to fairly and verifiably select a winner.
- 🛠️ Built and tested using [Foundry](https://book.getfoundry.sh/).

---

## 🧱 Contract Details

**Contract:** `Raffle.sol`  
**Author:** Muhammad Tehami  
**Chainlink VRF Version:** `v2.5`  
**Raffle States:**

- `OPEN`: Accepting players
- `CALCULATING`: Picking a winner

---

## 🛠️ Setup

1. **Clone the repo:**

```bash
git clone https://github.com/yourusername/your-raffle-project.git
cd your-raffle-project

2. Install Foundry:
curl -L https://foundry.paradigm.xyz | bash
foundryup

3. Install dependencies:
forge install

4.Set up your .env file (create one):
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/yourAlchemyKey
PRIVATE_KEY=yourPrivateKey
ETHERSCAN_API_KEY=yourEtherscanKey

🚀 Deployment (Foundry Script)
Use forge script with broadcast to deploy to Sepolia or local network:

forge script script/DeployRaffle.s.sol:DeployRaffle --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast

🧪 Run Tests
To run tests locally:
forge test

To run tests with mainnet/testnet forking:
forge test --fork-url $SEPOLIA_RPC_URL

📁 Project Structure
.
├── lib/                         # Dependencies (Chainlink, Foundry)
├── src/                         # Raffle.sol lives here
├── test/                        # Unit + integration tests
│   ├── unit/RaffleTest.t.sol
│   └── mocks/LinkToken.sol
├── script/                      # Deployment and interaction scripts
│   ├── DeployRaffle.s.sol
│   └── Interaction.s.sol
├── .env                         # Env variables (not tracked)
├── foundry.toml                 # Foundry config
└── README.md

🔗 Chainlink VRF v2.5 Integration
Uses VRFConsumerBaseV2Plus and VRFV2PlusClient
Requests 1 random word with 3 confirmations
Uses subscription-based model (set in constructor)


🧠 Future Improvements
Add frontend for easy interaction
Add Chainlink Keepers integration for live automation
Deploy to mainnet or other EVM chains

📜 License
MIT

🙏 Credits
Built by Muhammad Tehami
Chainlink VRF: Docs
Foundry: https://book.getfoundry.sh


🙏 Thank You
Thank you for checking out this project!
Special thanks to:
The Chainlink team for the amazing VRF and oracle tools

The Foundry developers for creating a powerful smart contract toolkit

The Ethereum community for fostering innovation in decentralized systems

If you find this project helpful or interesting, feel free to ⭐ star the repo and contribute!





```
