// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/*
    CASE STUDY 6
    Healthcare Electronic Medical Record (EMR) System
*/

contract HealthcareEMR {

    struct Patient {
        uint256 patientId;
        string nameHash;
        string recordHash;
        bool isActive;
        address patientAddress;
        address hospitalAddress;
        uint256 lastUpdated;
        uint256 totalVisits;
    }

    mapping(uint256 => Patient) public patients;

    // Access Control Mapping
    mapping(address => bool)
        public authorizedDoctors;

    uint256 public totalPatients;

    event PatientRegistered(
        uint256 patientId,
        address patientAddress,
        address hospitalAddress
    );

    event AccessGranted(
        address doctor
    );

    event MedicalRecordUpdated(
        uint256 patientId,
        string newRecordHash,
        uint256 timestamp
    );

    event RecordViewed(
        uint256 patientId,
        address viewer
    );

    // Register Patient
    function registerPatient(
        string memory _nameHash,
        string memory _recordHash,
        address _hospitalAddress
    )
        public
    {
        patients[totalPatients] =
            Patient(
                totalPatients,
                _nameHash,
                _recordHash,
                true,
                msg.sender,
                _hospitalAddress,
                block.timestamp,
                0
            );

        emit PatientRegistered(
            totalPatients,
            msg.sender,
            _hospitalAddress
        );

        totalPatients++;
    }

    // Grant Access
    function grantAccess(
        uint256 patientId,
        address doctor
    )
        public
    {
        require(
            patients[patientId]
            .patientAddress
            == msg.sender,
            "Only Patient Can Grant Access"
        );

        authorizedDoctors[doctor]
            = true;

        emit AccessGranted(
            doctor
        );
    }

    // Update Medical Record
    function updateMedicalRecord(
        uint256 patientId,
        string memory newRecordHash
    )
        public
    {
        require(
            authorizedDoctors[msg.sender],
            "Unauthorized Doctor"
        );

        patients[patientId]
            .recordHash =
            newRecordHash;

        patients[patientId]
            .lastUpdated =
            block.timestamp;

        patients[patientId]
            .totalVisits++;

        emit MedicalRecordUpdated(
            patientId,
            newRecordHash,
            block.timestamp
        );
    }

    // View Record
    function viewRecord(
        uint256 patientId
    )
        public
        view
        returns(
            uint256,
            string memory,
            string memory,
            bool,
            address,
            address,
            uint256,
            uint256
        )
    {
        require(
            authorizedDoctors[msg.sender]
            ||
            patients[patientId]
            .patientAddress
            == msg.sender,
            "Access Denied"
        );

        Patient memory p =
            patients[patientId];

        return(
            p.patientId,
            p.nameHash,
            p.recordHash,
            p.isActive,
            p.patientAddress,
            p.hospitalAddress,
            p.lastUpdated,
            p.totalVisits
        );
    }

    // Check Active Status
    function isPatientActive(
        uint256 patientId
    )
        public
        view
        returns(bool)
    {
        return
            patients[patientId]
            .isActive;
    }

    // Deactivate Patient
    function deactivatePatient(
        uint256 patientId
    )
        public
    {
        require(
            patients[patientId]
            .patientAddress
            == msg.sender,
            "Only Patient"
        );

        patients[patientId]
            .isActive = false;
    }

    // Get Total Visits
    function getTotalVisits(
        uint256 patientId
    )
        public
        view
        returns(uint256)
    {
        return
            patients[patientId]
            .totalVisits;
    }

    // Get Hospital Address
    function getHospitalAddress(
        uint256 patientId
    )
        public
        view
        returns(address)
    {
        return
            patients[patientId]
            .hospitalAddress;
    }

    // Get Record Hash
    function getRecordHash(
        uint256 patientId
    )
        public
        view
        returns(string memory)
    {
        return
            patients[patientId]
            .recordHash;
    }

    // Get Total Patients
    function getTotalPatients()
        public
        view
        returns(uint256)
    {
        return totalPatients;
    }
}