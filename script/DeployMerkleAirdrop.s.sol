// SPDX-License-Identifier: MIT
pragma solidity 0.8.25;

import {Script} from "forge-std/Script.sol";
import {MerkleAirdrop} from "src/MerkleAirdrop.sol";
import {BagelToken} from "src/BagelToken.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract DeployMerkleAidrop is Script {
  MerkleAirdrop merkleAirdrop;
  BagelToken bagelToken;
  bytes32 private immutable i_merkleRoot =
    0x2a2872f1ccf4b873dcef1fc135106d7126ed6bd9edf43d4d2fa20827a67ff6ef;
  uint256 private immutable i_amountToTransfer = (4 * 2500) * 1e18;

  function deployMerkleAirdrop() public returns (MerkleAirdrop, BagelToken) {
    vm.startBroadcast();
    bagelToken = new BagelToken();
    merkleAirdrop = new MerkleAirdrop(i_merkleRoot, IERC20(bagelToken));
    bagelToken.mint(bagelToken.owner(), i_amountToTransfer);
    IERC20(bagelToken).transfer(address(merkleAirdrop), i_amountToTransfer);
    vm.stopBroadcast();
    return (merkleAirdrop, bagelToken);
  }

  function run() external returns (MerkleAirdrop, BagelToken) {
    return deployMerkleAirdrop();
  }
}
