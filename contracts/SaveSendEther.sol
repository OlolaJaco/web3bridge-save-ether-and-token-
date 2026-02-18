// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

contract SaveSendEther {
    mapping(address => uint) public balances;

    function depositEther( ) public payable {
        require(msg.value > 0, "Insufficient balance");
        require(msg.sender != address(0), "Invalid address");

        balances[msg.sender] = balances[msg.sender] + msg.value;

        emit DepositSuccessful(msg.sender, msg.value);
    }

    function withdrawEther(uint _amount) public  {
        require(_amount > 0, "Insufficient balance");
        require(balances[msg.sender] >= _amount , "Insufficient balance");
        balances[msg.sender] -= _amount;

        (bool success, bytes memory data) = payable(msg.sender).call{ value: _amount}("");
        require(success, "Failed to send Ether");

        emit WithdrawalSuccessful(msg.sender, _amount);
    }

    function getUserBalance() public view returns (uint) {
        return balances[msg.sender];
    }

    function getContractBalance() public view returns (uint) {
        return address(this).balance;
    }

    // added this, so that the contract can send out money
    receive() external payable { 
        balances[msg.sender] += msg.value;

    }

    fallback() external payable {
        balances[msg.sender] += msg.value;
     }

    // Event statement
    event DepositSuccessful( address indexed sender, uint indexed amount);
    event WithdrawalSuccessful(address indexed sender, uint indexed amount);
}