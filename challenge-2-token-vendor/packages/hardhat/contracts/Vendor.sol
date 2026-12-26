pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    /////////////////
    /// Errors //////
    /////////////////

    // Errors go here...
    // Checkpoint 2
    error InvalidEthAmount();
    // Checkpoint 3
    error InsufficientVendorTokenBalance(uint256 available, uint256 required);
    // Checkpoint 4
    error InvalidTokenAmount();
    error InsufficientVendorEthBalance(uint256 available, uint256 required);

    //////////////////////
    /// State Variables //
    //////////////////////

    YourToken public immutable yourToken;
    // Checkpoint 2
    uint256 public constant tokensPerEth = 100;

    ////////////////
    /// Events /////
    ////////////////

    // Events go here...
    // Checkpoint 2
    event BuyTokens(address indexed buyer, uint256 amountOfETH, uint256 amountOfTokens);
    // Checkpoint 3
    error EthTransferFailed(address to, uint256 amount);
    // Checkpoint 4
    event SellTokens(address indexed seller, uint256 amountOfTokens, uint256 amountOfETH);

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    ///////////////////
    /// Functions /////
    ///////////////////
    // Checkpoint 2
    function buyTokens() external payable {
        // 1. Reject empty purchases
        if (msg.value == 0) revert InvalidEthAmount();

        // 2. Work out how many tokens the ETH buys
        uint256 amountOfTokens = msg.value * tokensPerEth;

        // 3. Make sure the Vendor has enough to sell
        uint256 vendorBalance = yourToken.balanceOf(address(this));
        if (vendorBalance < amountOfTokens) {
            revert InsufficientVendorTokenBalance(vendorBalance, amountOfTokens);
        }

        // 4. Send the tokens and record the sale
        yourToken.transfer(msg.sender, amountOfTokens);
        emit BuyTokens(msg.sender, msg.value, amountOfTokens);
    }
    // Checkpoint 3
    function withdraw() external onlyOwner {
        uint256 amount = address(this).balance;
        (bool success, ) = owner().call{ value: amount }("");
        if (!success) revert EthTransferFailed(owner(), amount);
    }

    function sellTokens(uint256 amount) external {
        // 1. Reject empty sales
        if (amount == 0) revert InvalidTokenAmount();

        // 2. Work out the ETH owed and check the Vendor can pay it
        uint256 amountOfETH = amount / tokensPerEth;
        uint256 vendorEthBalance = address(this).balance;
        if (vendorEthBalance < amountOfETH) {
            revert InsufficientVendorEthBalance(vendorEthBalance, amountOfETH);
        }

        // 3. Pull the tokens in (needs the user's approval)
        yourToken.transferFrom(msg.sender, address(this), amount);

        // 4. Pay the seller and record the sale
        (bool success, ) = msg.sender.call{ value: amountOfETH }("");
        if (!success) revert EthTransferFailed(msg.sender, amountOfETH);

        emit SellTokens(msg.sender, amount, amountOfETH);
    }
}
