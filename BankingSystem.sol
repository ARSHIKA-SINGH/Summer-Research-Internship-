// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    CASE STUDY 2
    Banking Smart Contract
*/

contract BankingSystem {

    // Balance Ledger Mapping
    mapping(address => uint256) public balanceLedger;

    // Address Index Mapping
    mapping(uint256 => address) public addressIndex;

    uint256 public totalUsers;

    // Events
    event AccountRegistered(
        address user,
        uint256 index
    );

    event DepositMade(
        address user,
        uint256 amount
    );

    event WithdrawalMade(
        address user,
        uint256 amount
    );

    event TransferMade(
        address sender,
        address receiver,
        uint256 amount
    );

    // Register user automatically
    function registerUser() internal {

        if(balanceLedger[msg.sender] == 0){

            addressIndex[totalUsers] =
                msg.sender;

            emit AccountRegistered(
                msg.sender,
                totalUsers
            );

            totalUsers++;
        }
    }

    // Deposit Function
    function deposit()
        public
        payable
    {
        registerUser();

        balanceLedger[msg.sender] +=
            msg.value;

        emit DepositMade(
            msg.sender,
            msg.value
        );
    }

    // Get Balance Function
    function getBalance()
        public
        view
        returns(uint256)
    {
        return balanceLedger[msg.sender];
    }

    // Get Balance by Address
    function getBalanceByAddress(
        address user
    )
        public
        view
        returns(uint256)
    {
        return balanceLedger[user];
    }

    // Withdraw Function
    function withdraw(
        uint256 amount
    )
        public
    {
        require(
            balanceLedger[msg.sender] >= amount,
            "Insufficient Balance"
        );

        balanceLedger[msg.sender] -= amount;

        payable(msg.sender).transfer(amount);

        emit WithdrawalMade(
            msg.sender,
            amount
        );
    }

    // Transfer Function
    function transferAmount(
        address receiver,
        uint256 amount
    )
        public
    {
        require(
            balanceLedger[msg.sender] >= amount,
            "Insufficient Balance"
        );

        balanceLedger[msg.sender] -= amount;

        balanceLedger[receiver] += amount;

        emit TransferMade(
            msg.sender,
            receiver,
            amount
        );
    }

    // Address Index Lookup
    function getAddressByIndex(
        uint256 index
    )
        public
        view
        returns(address)
    {
        return addressIndex[index];
    }

    // Minimum Deposit Account
    function minDepositAccount()
        public
        view
        returns(
            address,
            uint256
        )
    {
        require(
            totalUsers > 0,
            "No Accounts"
        );

        address minUser =
            addressIndex[0];

        uint256 minBalance =
            balanceLedger[minUser];

        for(
            uint256 i = 1;
            i < totalUsers;
            i++
        ){
            address currentUser =
                addressIndex[i];

            if(
                balanceLedger[currentUser]
                < minBalance
            ){
                minBalance =
                    balanceLedger[currentUser];

                minUser =
                    currentUser;
            }
        }

        return(
            minUser,
            minBalance
        );
    }

    // Maximum Deposit Account
    function maxDepositAccount()
        public
        view
        returns(
            address,
            uint256
        )
    {
        require(
            totalUsers > 0,
            "No Accounts"
        );

        address maxUser =
            addressIndex[0];

        uint256 maxBalance =
            balanceLedger[maxUser];

        for(
            uint256 i = 1;
            i < totalUsers;
            i++
        ){
            address currentUser =
                addressIndex[i];

            if(
                balanceLedger[currentUser]
                > maxBalance
            ){
                maxBalance =
                    balanceLedger[currentUser];

                maxUser =
                    currentUser;
            }
        }

        return(
            maxUser,
            maxBalance
        );
    }

    // Total Registered Users
    function getTotalUsers()
        public
        view
        returns(uint256)
    {
        return totalUsers;
    }

    // Contract Balance
    function getContractBalance()
        public
        view
        returns(uint256)
    {
        return address(this).balance;
    }
}