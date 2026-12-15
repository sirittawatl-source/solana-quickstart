const { expect } = require("chai");
const { ethers } = require("hardhat");
const { time } = require("@nomicfoundation/hardhat-network-helpers");

describe("LeoVault", () => {
  let vault, owner, p1, p2;
  const fee = ethers.parseEther("1");
  beforeEach(async () => {
    [owner, p1, p2] = await ethers.getSigners();
    vault = await ethers.deployContract("LeoVault", [ethers.parseEther("10")], { value: ethers.parseEther("5") });
  });

  it("เล่นครบรอบแล้วถอนรางวัลได้", async () => {
    await vault.connect(p1).startRound({ value: fee });
    await expect(vault.connect(p1).finishRound(1, 7)).to.be.revertedWith("too early");
    await time.increase(41);
    await vault.connect(p1).finishRound(1, 7);
    await expect(vault.connect(p1).claim()).to.changeEtherBalance(p1, ethers.parseEther("0.7"));
    await expect(vault.connect(p1).finishRound(1, 7)).to.be.revertedWith("done");
  });

  it("กันโกงเบื้องต้น: เหรียญเกิน 15 และคนอื่นปิดรอบแทนไม่ได้", async () => {
    await vault.connect(p1).startRound({ value: fee });
    await time.increase(41);
    await expect(vault.connect(p1).finishRound(1, 16)).to.be.revertedWith("coins");
    await expect(vault.connect(p2).finishRound(1, 5)).to.be.revertedWith("not yours");
  });

  it("ต้องจ่ายค่าเข้า 1 KUB พอดี และ owner ถอนรางวัลค้างรับไม่ได้", async () => {
    await expect(vault.connect(p1).startRound({ value: ethers.parseEther("0.5") })).to.be.revertedWith("fee");
    await vault.connect(p1).startRound({ value: fee });
    await time.increase(41);
    await vault.connect(p1).finishRound(1, 15);
    const free = await vault.vaultFree();
    await expect(vault.withdrawSurplus(free + 1n)).to.be.revertedWith("reserved");
  });
});
