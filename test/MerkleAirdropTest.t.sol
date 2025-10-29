// SPDX-License-Identifier: MIT
pragma solidity 0.8.25;

import {Test, console} from "forge-std/Test.sol";
import {MerkleAirdrop} from "src/MerkleAirdrop.sol";
import {BagelToken} from "src/BagelToken.sol";
import {ZkSyncChainChecker} from "lib/foundry-devops/src/ZkSyncChainChecker.sol";
import {DeployMerkleAidrop} from "script/DeployMerkleAirdrop.s.sol";

// We are dropping 2500 amount to four different users this should be the amout that out airdropToken
// Contract should hold.

contract MerkleAirdropTest is ZkSyncChainChecker, Test {
  MerkleAirdrop public merkleAirdrop;
  BagelToken public bagelToken;
  bytes32 private constant ROOT =
    0x785a54ec8b9e94e5f52451e64390aee2a895987b67848af5c8789444e4e18239;
  address user;
  uint256 userkey;
  address public gasPayer;
  uint256 public constant AMOUNT_CLAIM = 2500 * 1e18;
  uint256 public constant AMOUNT_TOKEN = AMOUNT_CLAIM * 4;
  bytes32 proofOne =
    0x9e10faf86d92c4c65f81ac54ef2a27cc0fdf6bfea6ba4b1df5955e47f187115b;
  bytes32 proofTwo =
    0x1ea175511d530e1653c207c0c2e9a1598aed3c16602b9b396d3d051fccd3593d;

  bytes32[] public proof = [proofOne, proofTwo];

  function setUp() public {
    if (!isZkSyncChain()) {
      DeployMerkleAidrop deployer = new DeployMerkleAidrop();
      (merkleAirdrop, bagelToken) = deployer.deployMerkleAirdrop();
    } else {
      bagelToken = new BagelToken();
      merkleAirdrop = new MerkleAirdrop(ROOT, bagelToken);
      bagelToken.mint(bagelToken.owner(), AMOUNT_TOKEN);
      bagelToken.transfer(address(merkleAirdrop), AMOUNT_TOKEN);
    }
    (user, userkey) = makeAddrAndKey("user");
    gasPayer = makeAddr("gasPayer");
  }

  function testUsersCanClaim() public {
    console.log("user address", user);

    uint256 startingBalance = bagelToken.balanceOf(user);
    bytes32 digest = merkleAirdrop.getMessageHash(user, AMOUNT_CLAIM);

    // vm.prank(user);
    // signs a message
    (uint8 v, bytes32 r, bytes32 s) = vm.sign(userkey, digest);

    // gasPayer calls claim using the signed message
    vm.prank(gasPayer);
    merkleAirdrop.claim(user, AMOUNT_CLAIM, proof, v, r, s);

    uint256 endingBalance = bagelToken.balanceOf(user);
    console.log("Ending balance: ", endingBalance);

    assertEq(endingBalance - startingBalance, AMOUNT_CLAIM);
  }
}
