import fs from "node:fs";import path from "node:path";import solc from "solc";
const source=fs.readFileSync("src/BLSPIVesting.sol","utf8");
const input={language:"Solidity",sources:{"src/BLSPIVesting.sol":{content:source}},settings:{optimizer:{enabled:true,runs:200},evmVersion:"paris",outputSelection:{"*":{"*":["abi","evm.bytecode.object","evm.deployedBytecode.object","metadata"]}}}};
function findImports(p){const base=path.resolve("node_modules"),file=path.resolve(base,p);if(!file.startsWith(base+path.sep)||!fs.existsSync(file))return{error:"Import not found: "+p};return{contents:fs.readFileSync(file,"utf8")};}
const out=JSON.parse(solc.compile(JSON.stringify(input),{import:findImports}));for(const e of out.errors||[])console.log(e.formattedMessage);if((out.errors||[]).some(e=>e.severity==="error"))process.exit(1);
const c=out.contracts["src/BLSPIVesting.sol"].BLSPIVesting;
const artifact={contractName:"BLSPIVesting",compiler:solc.version(),settings:input.settings,source:"src/BLSPIVesting.sol",token:"0x4C45F3d1D7e35B173A3D2E495D338e37401D4902",beneficiary:"0x5cEF5c1C4e780A73a38A8c0831bB097A1B4E8948",lockAmount:"150000000000000",chainId:"97453",bytecode:"0x"+c.evm.bytecode.object,deployedBytecode:"0x"+c.evm.deployedBytecode.object,abi:c.abi,metadata:c.metadata};
fs.mkdirSync("public/artifacts",{recursive:true});fs.writeFileSync("public/artifacts/BLSPIVesting.json",JSON.stringify(artifact));console.log("Compiled with "+solc.version()+"; creation bytecode bytes: "+c.evm.bytecode.object.length/2);
