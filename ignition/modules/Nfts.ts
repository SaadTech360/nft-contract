import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("NftsModule", (m) => {
    const erc = m.contract("ERC1155",["test","ts"]);
    const nft = m.contract("NFT",[erc]);


  return { erc,nft };
});
