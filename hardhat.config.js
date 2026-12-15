require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();
const accounts = process.env.PRIVATE_KEY ? [process.env.PRIVATE_KEY] : []; // ใช้ env เท่านั้น ห้าม commit

module.exports = {
  solidity: {
    version: "0.8.24",
    settings: { optimizer: { enabled: true, runs: 200 }, evmVersion: "istanbul" }, // KUB: ไม่มี PUSH0
  },
  networks: {
    hardhat: { hardfork: "istanbul", chains: { 96: { hardforkHistory: { merge: 0 } } } },
    kubMainnet: { url: "https://rpc.bitkubchain.io", chainId: 96, accounts },
    kubTestnet: { url: "https://rpc-testnet.bitkubchain.io", chainId: 25925, accounts },
  },
  etherscan: {
    apiKey: { kubMainnet: "no-api-key", kubTestnet: "no-api-key" },
    customChains: [
      { network: "kubMainnet", chainId: 96, urls: { apiURL: "https://www.kubscan.com/api", browserURL: "https://www.kubscan.com" } },
      { network: "kubTestnet", chainId: 25925, urls: { apiURL: "https://testnet.kubscan.com/api", browserURL: "https://testnet.kubscan.com" } },
    ],
  },
};
