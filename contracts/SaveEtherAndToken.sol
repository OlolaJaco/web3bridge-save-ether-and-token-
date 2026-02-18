// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./MyERC20.sol";

contract SaveEtherAndToken {
    MyERC20 public token;
    address public owner;

    mapping(address => uint256) public tokenBalances;
    mapping(address => uint256) public etherBalances;


    event EtherDeposited(address indexed user, uint256 amount);
    event EtherWithdrawn(address indexed user, uint256 amount);
    event TokenDeposited(address indexed user, uint256 amount);
    event TokenWithdrawn(address indexed user, uint256 amount);

    constructor(address _tokenAddress) {
        require(_tokenAddress != address(0), "Invalid token address");
        token = MyERC20(_tokenAddress);
        owner = msg.sender;
    }


    function depositEther() public payable {
        require(msg.sender != address(0), "Invalid address");
        require(msg.value > 0, "Must send some Ether");

        etherBalances[msg.sender] += msg.value;

        emit EtherDeposited(msg.sender, msg.value);
    }

    function withdrawEther(uint256 _amount) public {
        require(_amount > 0, "Amount must be greater than zero");
        require(etherBalances[msg.sender] >= _amount, "Insufficient Ether balance");

        etherBalances[msg.sender] -= _amount;

        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        require(success, "Ether transfer failed");

        emit EtherWithdrawn(msg.sender, _amount);
    }

    function getEtherBalance() public view returns (uint256) {
        return etherBalances[msg.sender];
    }

    function getContractEtherBalance() public view returns (uint256) {
        return address(this).balance;
    }


    function depositToken(uint256 _amount) public {
        require(msg.sender != address(0), "Invalid address");
        require(_amount > 0, "Amount must be greater than zero");
        require(token.balanceOf(msg.sender) >= _amount, "Insufficient token balance");

        // Transfer tokens from user to this contract (user must approve first)
        bool success = token.transferFrom(msg.sender, address(this), _amount);
        require(success, "Token transfer failed");

        tokenBalances[msg.sender] += _amount;

        emit TokenDeposited(msg.sender, _amount);
    }

    function withdrawToken(uint256 _amount) public {
        require(_amount > 0, "Amount must be greater than zero");
        require(tokenBalances[msg.sender] >= _amount, "Insufficient token balance");

        tokenBalances[msg.sender] -= _amount;

        bool success = token.transfer(msg.sender, _amount);
        require(success, "Token transfer failed");

        emit TokenWithdrawn(msg.sender, _amount);
    }

    function getTokenBalance() public view returns (uint256) {
        return tokenBalances[msg.sender];
    }

    function getContractTokenBalance() public view returns (uint256) {
        return token.balanceOf(address(this));
    }



    receive() external payable {
        etherBalances[msg.sender] += msg.value;
        emit EtherDeposited(msg.sender, msg.value);
    }

    fallback() external payable {
        etherBalances[msg.sender] += msg.value;
        emit EtherDeposited(msg.sender, msg.value);
    }
}
