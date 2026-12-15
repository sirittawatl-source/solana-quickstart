const hre = require("hardhat");

async function main() {
  const fund = hre.ethers.parseEther(process.env.FUND || "5");        // เงินตั้งต้นในตู้เซฟ (KUB)
  const cap = hre.ethers.parseEther(process.env.DAILY_CAP || "20");   // เพดานรางวัลต่อวัน
  const { gasPrice } = await hre.ethers.provider.getFeeData();        // อ่านจากเชน ห้าม hard-code
  const c = await hre.ethers.deployContract("LeoVault", [cap], { value: fund, gasPrice, type: 0 });
  await c.waitForDeployment();
  const addr = await c.getAddress();
  console.log("LeoVault:", addr);
  console.log("ใส่ address นี้ในค่า CONTRACT ของ leo-vault.html");
  console.log("Verify: npx hardhat verify --network " + hre.network.name + " " + addr + " " + cap.toString());
}
main().catch((e) => { console.error(e); process.exit(1); });
