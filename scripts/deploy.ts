import { network } from "hardhat";

async function main() {
    // Hardhat v3: ethers is accessed via network.create(), not hre.ethers
    const { ethers } = await network.create();

    const Lock = await ethers.getContractFactory("Lock");
    const lock = await Lock.deploy();

    await lock.waitForDeployment();

    console.log("Lock deployed to:", await lock.getAddress());
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});