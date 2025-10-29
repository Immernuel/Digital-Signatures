// SPDX-License-Identifier: MIT
pragma solidity 0.8.25;

import {Script} from "forge-std/Script.sol";

import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {MerkleAirdrop} from "src/MerkleAirdrop.sol";

contract ClaimAirdrop is Script {
  error ClaimAirdrop__InvalidSignatureLength();
  address private constant CLAIMING_ADDRESS =
    0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;
  uint256 private constant CLAIMING_AMOUNT = 2500 * 1e18;
  bytes32 proofOne =
    0x9e10faf86d92c4c65f81ac54ef2a27cc0fdf6bfea6ba4b1df5955e47f187115b; 
  bytes32 proofTwo =
    0x1ea175511d530e1653c207c0c2e9a1598aed3c16602b9b396d3d051fccd3593d;

  bytes32[] public proof = [proofOne, proofTwo];

  bytes private constant SIGNATURE =
    hex"1c9c37651d5cdcfe3740fe863b6367b458373cc3b8d5bfb5a3af3b8ecda554331f469020a700be47118787e6521521af6e15a9847b9a2302ab0f48a1231d70611c";

  function claimAirdrop(address airdrop) public {
    vm.startBroadcast();
    (uint8 v, bytes32 r, bytes32 s) = splitSignature(SIGNATURE);
    MerkleAirdrop(airdrop).claim(
      CLAIMING_ADDRESS,
      CLAIMING_AMOUNT,
      proof,
      v,
      r,
      s
    );
    vm.stopBroadcast();
  }

  function splitSignature(
    bytes memory sig
  ) public pure returns (uint8 v, bytes32 r, bytes32 s) {
    if (sig.length != 65) {
      revert ClaimAirdrop__InvalidSignatureLength();
    }
    assembly {
      r := mload(add(sig, 0x20))
      s := mload(add(sig, 0x40))
      v := byte(0, mload(add(sig, 0x60)))
    }
  }

  function run() external {
    address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment(
      "MerkleAirdrop",
      block.chainid
    );
    claimAirdrop(mostRecentlyDeployed);
  }
}
