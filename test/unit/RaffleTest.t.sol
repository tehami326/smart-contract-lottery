//SPDX-License-Identifier:MIT

pragma solidity ^0.8.19;
import {Test,console2} from "forge-std/Test.sol";
import {DeployRaffle,HelperConfig} from "../../script/DeployRaffle.s.sol";
import {Raffle} from "../../src/Raffle.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";
import {LinkToken} from "../../test/mocks/LinkToken.sol";
import {CodeConstansts} from "../../script/HelperConfig.s.sol";
import {Vm} from "forge-std/Vm.sol";
import {CodeConstansts} from "../../script/HelperConfig.s.sol";

contract RaffleTest is CodeConstansts, Test{
   Raffle public raffle;
   HelperConfig public helperConfig;
   uint256 entranceFee;
   uint256 interval;
   address vrfCoordinator;
   bytes32 gasLane;
    uint256 subscriptionId;
     uint32 callbackGasLimit;

     error Raffle__SendMoreEthToEnterRaffle();

   address public PLAYER = makeAddr("players");
   uint256 public constant STARTING_PLAYER_BALANCE = 10 ether;
    event RaffleEntered(address indexed player);
    event Winner(address indexed winner);


   function setUp() external{
    DeployRaffle deployer = new DeployRaffle();
    (raffle, helperConfig) = deployer.deployContract();
    HelperConfig.NetworkConfig memory config = helperConfig.getConfig();
    entranceFee = config.entranceFee;
    interval = config.interval;
    vrfCoordinator = config.vrfCoordinator;
    gasLane = config.gasLane;
    subscriptionId = config.subscriptionId;
    callbackGasLimit = config.callbackGasLimit;

    vm.deal(PLAYER,STARTING_PLAYER_BALANCE);

   }  

   function testRaffleStateIsOpenAtFirst() public view {
    assert(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
   }

   function testRaffleRevertsIfDoesnotPaidEnough() public {
      vm.prank(PLAYER);
      vm.expectRevert(Raffle.Raffle__SendMoreEthToEnterRaffle.selector);
      raffle.enterRaffle();

   }

   function testRaffleRecordsPlayerWhenTheyEnter() public {
      vm.prank(PLAYER);
      
      raffle.enterRaffle{value: entranceFee}();
      address playerRecorded = raffle.getPlayers(0);
      assert(playerRecorded == PLAYER);
   }

   function testRaffleEmitAndEvent() public {
      vm.prank(PLAYER);
      vm.expectEmit(true, false, false, false , address(raffle));
      emit RaffleEntered(PLAYER);

      raffle.enterRaffle{value:entranceFee}();
   }

   function testDonotAllowPlayersToEnterInRaffleWhenCalculating() public {
      vm.prank(PLAYER);
      raffle.enterRaffle{value: entranceFee}();
      vm.warp(block.timestamp + interval + 1);
      vm.roll(block.number +1 );
      raffle.performUpkeep("");

      vm.expectRevert(Raffle.Raffle__RaffleNotOpen.selector);
      vm.prank(PLAYER);
      raffle.enterRaffle{value: entranceFee}();
   }

   function testCheckUpKeepReturnsFalseIfIthasNotBalance() public{
       vm.warp(block.timestamp + interval + 1);
      vm.roll(block.number +1 );

      (bool upKeepNeeded,) = raffle.checkUpkeep("");
      assert(!upKeepNeeded);
   }

   function testCheckUpkeepReturnsfalseIfNotOpen() public{

      vm.prank(PLAYER);
      raffle.enterRaffle{value: entranceFee}();
      vm.warp(block.timestamp + interval + 1);
      vm.roll(block.number +1 );
      raffle.performUpkeep("");

      (bool upKeepNeeded,) = raffle.checkUpkeep("");
      assert(!upKeepNeeded);

   }

   function testPerformUpKeepOnlyRunIfCheckUpKeepIsTrue() public{
      vm.prank(PLAYER);
      raffle.enterRaffle{value:entranceFee}();
      vm.warp(block.timestamp + interval +1);
      vm.roll(block.number+1);


      raffle.performUpkeep("");
   }

   function testPerformUpKeepRevertsCheckUpKeepReverts() public{
      uint256 currentBalance =0;
      uint256 numPlayers =0;

      Raffle.RaffleState rState = raffle.getRaffleState();

      vm.prank(PLAYER);
      raffle.enterRaffle{value:entranceFee}();
      currentBalance = currentBalance + entranceFee;
      numPlayers = 1;

   vm.expectRevert(
      abi.encodeWithSelector(Raffle.Raffle__UpKeepNotNeeded.selector,currentBalance,numPlayers,rState)
   );
   raffle.performUpkeep("");
   }
   modifier raffleEntered() {
       vm.prank(PLAYER);
      raffle.enterRaffle{value:entranceFee}();
      vm.warp(block.timestamp + interval +1);
      vm.roll(block.number+1);
      _;
   }
   function testPerformUpkeepUpdatedRaffleStateAndEmitsRequestId() public raffleEntered{
   

      vm.recordLogs();
      raffle.performUpkeep("");
      Vm.Log[] memory enteries = vm.getRecordedLogs();
      bytes32 requestId = enteries[1].topics[1];

      Raffle.RaffleState  raffleState = raffle.getRaffleState();
      assert(uint256 (requestId)>0);
      assert(uint256 (raffleState)==1);
   }
    
   modifier skipFork(){
      if(block.chainid != LOCAL_CHAIN_ID){
         return;
      }
      _;
   }
   function testFullfillrandomWordsOnlyBeCalledAfterPerformUpKeep(uint256 requestRandomId) public raffleEntered skipFork{
      vm.expectRevert(VRFCoordinatorV2_5Mock.InvalidRequest.selector);
      VRFCoordinatorV2_5Mock(vrfCoordinator).fulfillRandomWords(requestRandomId, address(raffle));

   }

   function testFullFillRandomWordsPicksWinnerAndSendsMoney() public raffleEntered skipFork{
      uint256 additionalEntrants = 3;
      uint256 startingIndex =1;
      address expectedWinner = address(1);


      for(uint256 i=startingIndex;i<startingIndex + additionalEntrants; i++){
         address newPlayer = address(uint160(i));
         hoax(newPlayer,1 ether);
         raffle.enterRaffle{value:entranceFee}();
      }

      uint256 startingTimeStamp = raffle.getLastTimeStamp();
      uint256 winnerStartingbalance = expectedWinner.balance;

       vm.recordLogs();
      raffle.performUpkeep("");
      Vm.Log[] memory enteries = vm.getRecordedLogs();
      bytes32 requestId = enteries[1].topics[1];
      VRFCoordinatorV2_5Mock(vrfCoordinator).fulfillRandomWords(uint256(requestId), address(raffle));

      address recentWinner = raffle.getRecentWinner();
      Raffle.RaffleState raffleState = raffle.getRaffleState();
      uint256 winnerBalance = recentWinner.balance;
      uint256 endingTimeStamp = raffle.getLastTimeStamp();
      uint256 prize = entranceFee * (additionalEntrants+1);

      assert(recentWinner == expectedWinner);
      assert(uint256 (raffleState)== 0 );
      assert(winnerBalance == winnerStartingbalance + prize);
      assert(endingTimeStamp > startingTimeStamp);

   }
}

