import fs from "node:fs";
import path from "node:path";
import { createHash } from "node:crypto";
import solc from "solc";

const sourcePath = "src/BLSPISidraToken.sol";
const source = fs.readFileSync(sourcePath, "utf8");
const input = {
  language: "Solidity",
  sources: { [sourcePath]: { content: source } },
  settings: {
    optimizer: { enabled: true, runs: 200 },
    evmVersion: "paris",
    outputSelection: { "*": { "*": ["abi", "evm.bytecode.object", "evm.deployedBytecode.object"] } }
  }
};
function findImports(importPath) {
  const base = path.resolve("node_modules");
  const file = path.resolve(base, importPath);
  if (!file.startsWith(base + path.sep) || !fs.existsSync(file)) {
    return { error: "Import not found: " + importPath };
  }
  return { contents: fs.readFileSync(file, "utf8") };
}
const output = JSON.parse(solc.compile(JSON.stringify(input), { import: findImports }));
for (const item of output.errors ?? []) console.log(item.formattedMessage);
if ((output.errors ?? []).some(item => item.severity === "error")) process.exit(1);

const compiled = output.contracts?.[sourcePath]?.BLSPISidraToken;
if (!compiled?.evm?.bytecode?.object) throw new Error("Missing BLSPI creation bytecode.");
const bytecode = compiled.evm.bytecode.object;
const hash = createHash("sha256").update(Buffer.from(bytecode, "hex")).digest("hex");
const artifact = {
  contract: "BLSPISidraToken",
  compiler: "solc 0.8.24",
  optimizer: { enabled: true, runs: 200 },
  evmVersion: "paris",
  chainId: 97453,
  tokenName: "BLSPI Token",
  tokenSymbol: "BLSPI",
  decimals: 7,
  totalSupplyBaseUnits: "200000000000000",
  creationBytecodeSha256: hash,
  creationBytecode: "0x" + bytecode,
  abi: compiled.abi,
  sourcePath,
  sourceCommit: process.env.GITHUB_SHA ?? "local-build"
};
fs.mkdirSync("release", { recursive: true });
fs.writeFileSync("release/deployment.json", JSON.stringify(artifact, null, 2) + "\n");
fs.writeFileSync("release/SHA256SUMS.txt",
  createHash("sha256").update(fs.readFileSync("release/deployment.json")).digest("hex") +
  "  release/deployment.json\n"
);
console.log("Built 20,000,000 BLSPI deployment artifact.");
console.log("Compiler: " + solc.version());
console.log("Creation bytecode SHA-256: " + hash);
console.log("Supply base units: " + artifact.totalSupplyBaseUnits);
