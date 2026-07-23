import { ethers } from "ethers";
import fs from "fs";
 
const RPC_URL = "http://127.0.0.1:8545";
const CONTRACT_ADDRESS = "0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0";
const PRIVATE_KEY = "0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80";
 
const artifact = JSON.parse(
  fs.readFileSync("out/TimeCapsule.sol/TimeCapsule.json", "utf8")
);
 
const provider = new ethers.JsonRpcProvider(RPC_URL);
const wallet = new ethers.Wallet(PRIVATE_KEY, provider);
const contract = new ethers.Contract(CONTRACT_ADDRESS, artifact.abi, wallet);
 
async function seal(message, secondsFromNow) {
  const unlockTime = Math.floor(Date.now() / 1000) + Number(secondsFromNow);
  const tx = await contract.sealMessage(message, unlockTime);
  const receipt = await tx.wait();
  console.log("sealMessage tx:", receipt.hash, "unlockTime:", unlockTime);
}
 
async function read(capsuleId) {
  try {
    const message = await contract.readMessage.staticCall(capsuleId);
    console.log("Pesan kapsul #" + capsuleId + ":", message);
  } catch (err) {
    console.error("Kapsul masih terkunci atau tidak ditemukan:", err.reason);
  }
}
 
const [, , cmd, ...args] = process.argv;
if (cmd === "seal") seal(args[0], args[1]);
else if (cmd === "read") read(args[0]);
else console.log("Gunakan: node app.js seal <pesan> <detik> | node app.js read <id>");
