// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    CASE STUDY 4
    Peer-to-Peer Renewable Energy Trading System
*/

contract EnergyTradingSystem {

    struct Producer {
        uint256 energyUnits;
        uint256 pricePerUnit;
        bool isActive;
        address producerAddress;
        uint256 totalSold;
    }

    struct TransactionRecord {
        address buyer;
        address producer;
        uint256 unitsPurchased;
        uint256 amountPaid;
    }

    // Producer Details
    mapping(address => Producer) public producers;

    // Energy Ledger Mapping
    mapping(address => uint256) public energyBalance;

    // Energy Credits Mapping
    mapping(address => uint256) public energyCredits;

    // Transaction History Mapping
    mapping(uint256 => TransactionRecord)
        public transactionHistory;

    address[] public producerList;

    uint256 public transactionCount;

    event ProducerRegistered(
        address producer,
        uint256 units,
        uint256 price
    );

    event EnergyPurchased(
        address buyer,
        address producer,
        uint256 units,
        uint256 amount
    );

    event RefundIssued(
        address buyer,
        uint256 refundAmount
    );

    // Register Energy Producer
    function registerProducer(
        uint256 _energyUnits,
        uint256 _pricePerUnit
    )
        public
    {
        producers[msg.sender] = Producer(
            _energyUnits,
            _pricePerUnit,
            true,
            msg.sender,
            0
        );

        producerList.push(msg.sender);

        emit ProducerRegistered(
            msg.sender,
            _energyUnits,
            _pricePerUnit
        );
    }

    // Buy Energy
    function buyEnergy(
        address producerAddress,
        uint256 units
    )
        public
        payable
    {
        Producer storage producer =
            producers[producerAddress];

        require(
            producer.isActive,
            "Producer not active"
        );

        require(
            producer.energyUnits >= units,
            "Insufficient energy"
        );

        uint256 totalCost =
            units *
            producer.pricePerUnit;

        require(
            msg.value >= totalCost,
            "Insufficient payment"
        );

        producer.energyUnits -= units;

        producer.totalSold += units;

        energyBalance[msg.sender]
            += units;

        energyCredits[msg.sender]
            += units;

        payable(producerAddress)
            .transfer(totalCost);

        if(msg.value > totalCost){

            uint256 refund =
                msg.value -
                totalCost;

            payable(msg.sender)
                .transfer(refund);

            emit RefundIssued(
                msg.sender,
                refund
            );
        }

        transactionHistory[
            transactionCount
        ] = TransactionRecord(
            msg.sender,
            producerAddress,
            units,
            totalCost
        );

        transactionCount++;

        emit EnergyPurchased(
            msg.sender,
            producerAddress,
            units,
            totalCost
        );
    }

    // Get Producer Details
    function getProducerDetails(
        address producerAddress
    )
        public
        view
        returns(
            uint256,
            uint256,
            bool,
            address,
            uint256
        )
    {
        Producer memory p =
            producers[producerAddress];

        return(
            p.energyUnits,
            p.pricePerUnit,
            p.isActive,
            p.producerAddress,
            p.totalSold
        );
    }

    // Get Energy Balance
    function getEnergyBalance()
        public
        view
        returns(uint256)
    {
        return energyBalance[msg.sender];
    }

    // Get Energy Credits
    function getEnergyCredits()
        public
        view
        returns(uint256)
    {
        return energyCredits[msg.sender];
    }

    // Get Transaction Record
    function getTransaction(
        uint256 index
    )
        public
        view
        returns(
            address,
            address,
            uint256,
            uint256
        )
    {
        TransactionRecord memory t =
            transactionHistory[index];

        return(
            t.buyer,
            t.producer,
            t.unitsPurchased,
            t.amountPaid
        );
    }

    // Max Energy Seller
    function maxEnergySeller()
        public
        view
        returns(address)
    {
        require(
            producerList.length > 0,
            "No Producers"
        );

        address maxSeller =
            producerList[0];

        uint256 maxUnits =
            producers[maxSeller]
            .totalSold;

        for(
            uint256 i = 1;
            i < producerList.length;
            i++
        ){
            address current =
                producerList[i];

            if(
                producers[current]
                .totalSold >
                maxUnits
            ){
                maxUnits =
                    producers[current]
                    .totalSold;

                maxSeller =
                    current;
            }
        }

        return maxSeller;
    }

    // Total Producers
    function getTotalProducers()
        public
        view
        returns(uint256)
    {
        return producerList.length;
    }
}