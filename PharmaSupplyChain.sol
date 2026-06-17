// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    CASE STUDY 5
    Blockchain-Based Pharmaceutical Supply Chain
*/

contract PharmaSupplyChain {

    struct MedicineBatch {
        uint256 batchId;
        string medicineName;
        uint256 quantity;
        string manufacturingDate;
        bool delivered;
        bool recalled;
        address currentOwner;
        address manufacturer;
        uint256 transferTimestamp;
    }

    mapping(uint256 => MedicineBatch)
        public batches;

    mapping(address => uint256)
        public retailerStock;

    address[] public retailers;

    uint256 public totalBatches;

    event BatchAdded(
        uint256 batchId,
        string medicineName,
        uint256 quantity,
        address manufacturer
    );

    event OwnershipTransferred(
        uint256 batchId,
        address oldOwner,
        address newOwner,
        uint256 timestamp
    );

    event BatchRecalled(
        uint256 batchId,
        address manufacturer
    );

    // Add Medicine Batch
    function addMedicineBatch(
        string memory _medicineName,
        uint256 _quantity,
        string memory _manufacturingDate
    )
        public
    {
        batches[totalBatches] =
            MedicineBatch(
                totalBatches,
                _medicineName,
                _quantity,
                _manufacturingDate,
                false,
                false,
                msg.sender,
                msg.sender,
                block.timestamp
            );

        emit BatchAdded(
            totalBatches,
            _medicineName,
            _quantity,
            msg.sender
        );

        totalBatches++;
    }

    // Transfer Ownership
    function transferOwnership(
        uint256 batchId,
        address newOwner
    )
        public
    {
        require(
            batches[batchId]
            .currentOwner
            == msg.sender,
            "Not Current Owner"
        );

        address previousOwner =
            batches[batchId]
            .currentOwner;

        batches[batchId]
            .currentOwner =
            newOwner;

        batches[batchId]
            .transferTimestamp =
            block.timestamp;

        retailerStock[newOwner]
            += batches[batchId]
               .quantity;

        retailers.push(newOwner);

        emit OwnershipTransferred(
            batchId,
            previousOwner,
            newOwner,
            block.timestamp
        );
    }

    // Verify Batch
    function verifyBatch(
        uint256 batchId
    )
        public
        view
        returns(
            uint256,
            string memory,
            uint256,
            string memory,
            bool,
            bool,
            address
        )
    {
        MedicineBatch memory b =
            batches[batchId];

        return(
            b.batchId,
            b.medicineName,
            b.quantity,
            b.manufacturingDate,
            b.delivered,
            b.recalled,
            b.currentOwner
        );
    }

    // Check Authenticity
    function checkAuthenticity(
        uint256 batchId
    )
        public
        view
        returns(bool)
    {
        return
            !batches[batchId]
            .recalled;
    }

    // Recall Batch
    function recallBatch(
        uint256 batchId
    )
        public
    {
        require(
            batches[batchId]
            .manufacturer
            == msg.sender,
            "Only Manufacturer"
        );

        batches[batchId]
            .recalled = true;

        emit BatchRecalled(
            batchId,
            msg.sender
        );
    }

    // Mark Delivered
    function markDelivered(
        uint256 batchId
    )
        public
    {
        require(
            batches[batchId]
            .currentOwner
            == msg.sender,
            "Not Owner"
        );

        batches[batchId]
            .delivered = true;
    }

    // Lowest Stock Holder
    function lowestStockHolder()
        public
        view
        returns(address)
    {
        require(
            retailers.length > 0,
            "No Retailers"
        );

        address minRetailer =
            retailers[0];

        uint256 minStock =
            retailerStock[minRetailer];

        for(
            uint256 i = 1;
            i < retailers.length;
            i++
        ){
            address current =
                retailers[i];

            if(
                retailerStock[current]
                < minStock
            ){
                minStock =
                    retailerStock[current];

                minRetailer =
                    current;
            }
        }

        return minRetailer;
    }

    // Total Batches
    function getTotalBatches()
        public
        view
        returns(uint256)
    {
        return totalBatches;
    }

    // Get Current Owner
    function getCurrentOwner(
        uint256 batchId
    )
        public
        view
        returns(address)
    {
        return
            batches[batchId]
            .currentOwner;
    }
}