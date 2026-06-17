// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    CASE STUDY 3
    IoT Device Data Marketplace Smart Contract
*/

contract IoTMarketplace {

    struct Device {
        uint256 deviceId;
        string deviceType;
        uint256 dataPrice;
        bool isActive;
        address owner;
    }

    // Device ID => Device
    mapping(uint256 => Device) public devices;

    // Owner => Device IDs
    mapping(address => uint256[]) public ownedDevices;

    // Buyer => Device => Access Status
    mapping(address => mapping(uint256 => bool))
        public dataAccess;

    uint256 public totalDevices;

    event DeviceRegistered(
        uint256 deviceId,
        string deviceType,
        uint256 dataPrice,
        address owner
    );

    event DataPurchased(
        uint256 deviceId,
        address buyer,
        uint256 amount
    );

    event DeviceDeactivated(
        uint256 deviceId,
        address owner
    );

    event RefundIssued(
        address buyer,
        uint256 refundAmount
    );

    // Register Device
    function registerDevice(
        string memory _deviceType,
        uint256 _dataPrice
    )
        public
    {
        devices[totalDevices] = Device(
            totalDevices,
            _deviceType,
            _dataPrice,
            true,
            msg.sender
        );

        ownedDevices[msg.sender]
            .push(totalDevices);

        emit DeviceRegistered(
            totalDevices,
            _deviceType,
            _dataPrice,
            msg.sender
        );

        totalDevices++;
    }

    // Get Device Data
    function getDeviceData(
        uint256 _deviceId
    )
        public
        view
        returns(
            uint256,
            string memory,
            uint256,
            bool,
            address
        )
    {
        Device memory d =
            devices[_deviceId];

        return(
            d.deviceId,
            d.deviceType,
            d.dataPrice,
            d.isActive,
            d.owner
        );
    }

    // Buy Data Access
    function buyDataAccess(
        uint256 _deviceId
    )
        public
        payable
    {
        Device storage d =
            devices[_deviceId];

        require(
            d.isActive,
            "Device not active"
        );

        require(
            msg.value >= d.dataPrice,
            "Insufficient Payment"
        );

        payable(d.owner)
            .transfer(d.dataPrice);

        if(msg.value > d.dataPrice){

            uint256 refund =
                msg.value -
                d.dataPrice;

            payable(msg.sender)
                .transfer(refund);

            emit RefundIssued(
                msg.sender,
                refund
            );
        }

        dataAccess[msg.sender]
                  [_deviceId]
                  = true;

        emit DataPurchased(
            _deviceId,
            msg.sender,
            d.dataPrice
        );
    }

    // Check Access
    function hasAccess(
        address buyer,
        uint256 deviceId
    )
        public
        view
        returns(bool)
    {
        return
            dataAccess[buyer]
                      [deviceId];
    }

    // Deactivate Device
    function deactivateDevice(
        uint256 _deviceId
    )
        public
    {
        require(
            devices[_deviceId]
            .owner
            == msg.sender,
            "Only Owner"
        );

        devices[_deviceId]
        .isActive = false;

        emit DeviceDeactivated(
            _deviceId,
            msg.sender
        );
    }

    // Get Devices Owned
    function getOwnedDevices()
        public
        view
        returns(
            uint256[] memory
        )
    {
        return
        ownedDevices[msg.sender];
    }

    // Get Device Owner
    function getDeviceOwner(
        uint256 _deviceId
    )
        public
        view
        returns(address)
    {
        return
        devices[_deviceId]
        .owner;
    }

    // Get Device Price
    function getDevicePrice(
        uint256 _deviceId
    )
        public
        view
        returns(uint256)
    {
        return
        devices[_deviceId]
        .dataPrice;
    }

    // Check Active Status
    function isDeviceActive(
        uint256 _deviceId
    )
        public
        view
        returns(bool)
    {
        return
        devices[_deviceId]
        .isActive;
    }

    // Total Devices
    function getTotalDevices()
        public
        view
        returns(uint256)
    {
        return totalDevices;
    }
}