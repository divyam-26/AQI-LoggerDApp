// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

/// Simple Decentralized AQI Logger
contract DecentralizedAQILogger {
    address public owner;

    struct Reading {
        bytes32 deviceId;
        uint16 aqi;         
        uint256 timestamp;  
        bytes32 location;   
    }

    mapping(bytes32 => Reading) public latestReading;
    uint256 public totalReadings;

    event AQIReadingLogged(
        bytes32 indexed deviceId,
        uint16 aqi,
        uint256 timestamp,
        bytes32 location,
        address indexed sender,
        uint256 readingId
    );

    modifier onlyOwner() {
        require(msg.sender == owner, "owner only");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function logReading(bytes32 deviceId, uint16 aqi, bytes32 location) external {
        require(deviceId != bytes32(0), "invalid deviceId");
        require(aqi <= 1000, "aqi unrealistic");

        uint256 ts = block.timestamp;
        totalReadings += 1;

        Reading memory r = Reading({
            deviceId: deviceId,
            aqi: aqi,
            timestamp: ts,
            location: location
        });

        latestReading[deviceId] = r;

        emit AQIReadingLogged(deviceId, aqi, ts, location, msg.sender, totalReadings);
    }

    function getLatest(bytes32 deviceId) external view returns (Reading memory) {
        return latestReading[deviceId];
    }
}
